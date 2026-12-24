-- =============================================================================
-- Moneta Phase 2B: Split Expenses (Bill Splitting — "I Paid Upfront")
-- =============================================================================
-- Scope:
--   - Reuses `transactions.group_id`, `debts.origin_transaction_id`, and
--     `debt_settlements` from Phase 2A — no new tables required.
--   - Provides atomic SECURITY INVOKER RPCs:
--       * `get_split_expense_participants`
--       * `create_split_expense`
--       * `update_split_expense`
--       * `delete_split_expense`
--   - Protects split-bill anchor `expense` rows from direct deletion outside
--     split-bill RPCs or `delete_ledger`.
--   - Blocks editing or deleting a split bill once any linked receivable debt
--     already has recorded rows in `debt_settlements`.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Guard direct deletion of split-bill anchor expense rows
-- -----------------------------------------------------------------------------

create or replace function public.validate_transaction_delete()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if coalesce(current_setting('moneta.allow_debt_transaction_delete', true), '') = 'true' then
    return old;
  end if;

  if old.type in ('lend', 'borrow', 'repay_in', 'repay_out')
     and (
       exists (select 1 from public.debts d where d.origin_transaction_id = old.id)
       or exists (select 1 from public.debt_settlements s where s.transaction_id = old.id)
     ) then
    raise exception 'Cannot directly delete a transaction linked to a debt.'
      using errcode = '22023';
  end if;

  if old.type = 'expense'
     and old.group_id is not null
     and exists (
       select 1
       from public.transactions t
       join public.debts d on d.origin_transaction_id = t.id
       where t.group_id = old.group_id
         and t.type = 'lend'
     ) then
    raise exception 'Cannot directly delete a split bill expense.'
      using errcode = '22023';
  end if;

  return old;
end;
$$;

-- -----------------------------------------------------------------------------
-- 2. Read split-bill participants for an anchor expense transaction
-- -----------------------------------------------------------------------------

create or replace function public.get_split_expense_participants(
  p_transaction_id uuid
)
returns table (
  debt_id uuid,
  contact_id uuid,
  contact_name text,
  transaction_id uuid,
  amount_minor bigint,
  remaining_minor bigint,
  has_settlements boolean
)
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  return query
  select
    d.id as debt_id,
    d.contact_id,
    c.name as contact_name,
    t.id as transaction_id,
    d.principal_minor as amount_minor,
    d.remaining_minor,
    exists (
      select 1
      from public.debt_settlements s
      where s.debt_id = d.id
    ) as has_settlements
  from public.transactions anchor
  join public.ledgers l
    on l.id = anchor.ledger_id
   and l.owner_id = v_user_id
  join public.transactions t
    on t.group_id = anchor.group_id
   and t.type = 'lend'
  join public.debts d
    on d.origin_transaction_id = t.id
   and d.owner_id = v_user_id
  join public.contacts c
    on c.id = d.contact_id
  where anchor.id = p_transaction_id
    and anchor.type = 'expense'
    and anchor.group_id is not null
  order by t.created_at asc, t.id asc;
end;
$$;

-- -----------------------------------------------------------------------------
-- 3. Create a split expense atomically (1 expense + N lend/debt pairs)
-- -----------------------------------------------------------------------------

create or replace function public.create_split_expense(
  p_ledger_id uuid,
  p_wallet_id uuid,
  p_category_id uuid,
  p_transacted_at timestamptz,
  p_incurred_at timestamptz,
  p_my_amount_minor bigint,
  p_currency_code text,
  p_exchange_rate numeric default 1,
  p_base_my_amount_minor bigint default null,
  p_title text default null,
  p_description text default null,
  p_note text default null,
  p_splits jsonb default '[]'::jsonb
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_ledger_base_currency text;
  v_wallet_currency text;
  v_exchange_rate numeric;
  v_base_my_amount bigint;
  v_title text := left(trim(coalesce(p_title, '')), 150);
  v_description text := nullif(trim(coalesce(p_description, '')), '');
  v_note text := nullif(trim(coalesce(p_note, '')), '');
  v_group_id uuid;
  v_expense_tx_id uuid;
  v_lend_tx_id uuid;
  v_item jsonb;
  v_contact_id uuid;
  v_contact_name text;
  v_contact_archived boolean;
  v_share_amount bigint;
  v_share_base_amount bigint;
  v_seen_contact_ids uuid[] := array[]::uuid[];
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  if p_ledger_id is null or p_wallet_id is null or p_category_id is null then
    raise exception 'Ledger, wallet, and category are required.'
      using errcode = '22023';
  end if;

  if p_transacted_at is null then
    raise exception 'Transaction timestamp is required.'
      using errcode = '22023';
  end if;

  if p_my_amount_minor is null or p_my_amount_minor <= 0 then
    raise exception 'Your share amount_minor must be positive.'
      using errcode = '22023';
  end if;

  if p_splits is null or jsonb_typeof(p_splits) <> 'array' or jsonb_array_length(p_splits) = 0 then
    raise exception 'At least one split participant is required.'
      using errcode = '22023';
  end if;

  if char_length(v_title) = 0 then
    raise exception 'Split bill title is required.'
      using errcode = '22023';
  end if;

  select l.base_currency_code
    into v_ledger_base_currency
  from public.ledgers l
  where l.id = p_ledger_id
    and l.owner_id = v_user_id;

  if not found then
    raise exception 'Ledger not found.'
      using errcode = '23503';
  end if;

  select w.currency_code
    into v_wallet_currency
  from public.wallets w
  where w.id = p_wallet_id
    and w.owner_id = v_user_id;

  if not found then
    raise exception 'Source wallet not found.'
      using errcode = '23503';
  end if;

  if upper(trim(coalesce(p_currency_code, ''))) <> v_wallet_currency then
    raise exception 'Transaction currency_code (%) must match source wallet currency_code (%).',
      p_currency_code, v_wallet_currency
      using errcode = '22023';
  end if;

  if v_wallet_currency = v_ledger_base_currency then
    v_exchange_rate := 1;
    v_base_my_amount := p_my_amount_minor;
  else
    v_exchange_rate := p_exchange_rate;
    v_base_my_amount := p_base_my_amount_minor;
    if v_exchange_rate is null or v_exchange_rate <= 0 then
      raise exception 'exchange_rate must be positive.'
        using errcode = '22023';
    end if;
    if v_base_my_amount is null or v_base_my_amount <= 0 then
      raise exception 'base_amount_minor must be positive.'
        using errcode = '22023';
    end if;
  end if;

  -- Pre-validate all split participants before inserting any rows
  for v_item in select value from jsonb_array_elements(p_splits)
  loop
    if jsonb_typeof(v_item) <> 'object' then
      raise exception 'Each split item must be an object.'
        using errcode = '22023';
    end if;

    v_contact_id := nullif(trim(coalesce(v_item ->> 'contact_id', '')), '')::uuid;
    v_share_amount := (v_item ->> 'amount_minor')::bigint;

    if v_contact_id is null then
      raise exception 'Split contact_id is required.'
        using errcode = '22023';
    end if;

    if v_contact_id = any(v_seen_contact_ids) then
      raise exception 'Duplicate contact in split participants.'
        using errcode = '22023';
    end if;
    v_seen_contact_ids := array_append(v_seen_contact_ids, v_contact_id);

    if v_share_amount is null or v_share_amount <= 0 then
      raise exception 'Split share amount_minor must be positive.'
        using errcode = '22023';
    end if;

    select c.is_archived
      into v_contact_archived
    from public.contacts c
    where c.id = v_contact_id
      and c.owner_id = v_user_id;

    if not found then
      raise exception 'Contact not found.'
        using errcode = '23503';
    end if;

    if v_contact_archived then
      raise exception 'Cannot split a bill with an archived contact.'
        using errcode = '22023';
    end if;

    if v_wallet_currency <> v_ledger_base_currency then
      v_share_base_amount := (v_item ->> 'base_amount_minor')::bigint;
      if v_share_base_amount is null or v_share_base_amount <= 0 then
        raise exception 'Split share base_amount_minor must be positive.'
          using errcode = '22023';
      end if;
    end if;
  end loop;

  v_group_id := gen_random_uuid();

  -- 1. Insert anchor expense representing the user's own share
  insert into public.transactions (
    ledger_id,
    type,
    transacted_at,
    incurred_at,
    wallet_id,
    amount_minor,
    currency_code,
    exchange_rate,
    base_amount_minor,
    category_id,
    description,
    note,
    group_id
  )
  values (
    p_ledger_id,
    'expense',
    p_transacted_at,
    coalesce(p_incurred_at, p_transacted_at),
    p_wallet_id,
    p_my_amount_minor,
    v_wallet_currency,
    v_exchange_rate,
    v_base_my_amount,
    p_category_id,
    v_description,
    v_note,
    v_group_id
  )
  returning id into v_expense_tx_id;

  -- 2. Insert lend transaction + receivable debt for each participant
  for v_item in select value from jsonb_array_elements(p_splits)
  loop
    v_contact_id := (v_item ->> 'contact_id')::uuid;
    v_share_amount := (v_item ->> 'amount_minor')::bigint;
    v_share_base_amount := case
      when v_wallet_currency = v_ledger_base_currency then v_share_amount
      else (v_item ->> 'base_amount_minor')::bigint
    end;

    select c.name
      into v_contact_name
    from public.contacts c
    where c.id = v_contact_id
      and c.owner_id = v_user_id;

    insert into public.transactions (
      ledger_id,
      type,
      transacted_at,
      incurred_at,
      wallet_id,
      amount_minor,
      currency_code,
      exchange_rate,
      base_amount_minor,
      description,
      note,
      group_id
    )
    values (
      p_ledger_id,
      'lend',
      p_transacted_at,
      p_transacted_at,
      p_wallet_id,
      v_share_amount,
      v_wallet_currency,
      v_exchange_rate,
      v_share_base_amount,
      left(v_title || ' · ' || v_contact_name, 200),
      v_note,
      v_group_id
    )
    returning id into v_lend_tx_id;

    insert into public.debts (
      owner_id,
      contact_id,
      direction,
      title,
      currency_code,
      principal_minor,
      remaining_minor,
      issued_at,
      origin_transaction_id,
      note
    )
    values (
      v_user_id,
      v_contact_id,
      'receivable',
      v_title,
      v_wallet_currency,
      v_share_amount,
      v_share_amount,
      p_transacted_at,
      v_lend_tx_id,
      v_note
    );
  end loop;

  return v_expense_tx_id;
end;
$$;

-- -----------------------------------------------------------------------------
-- 4. Update a split expense atomically (also converts expense <-> split bill)
-- -----------------------------------------------------------------------------

create or replace function public.update_split_expense(
  p_transaction_id uuid,
  p_wallet_id uuid,
  p_category_id uuid,
  p_transacted_at timestamptz,
  p_incurred_at timestamptz,
  p_my_amount_minor bigint,
  p_currency_code text,
  p_exchange_rate numeric default 1,
  p_base_my_amount_minor bigint default null,
  p_title text default null,
  p_description text default null,
  p_note text default null,
  p_splits jsonb default '[]'::jsonb
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_anchor record;
  v_wallet_currency text;
  v_exchange_rate numeric;
  v_base_my_amount bigint;
  v_split_count integer;
  v_title text := left(trim(coalesce(p_title, '')), 150);
  v_description text := nullif(trim(coalesce(p_description, '')), '');
  v_note text := nullif(trim(coalesce(p_note, '')), '');
  v_old_debt_ids uuid[];
  v_old_lend_tx_ids uuid[];
  v_old_contact_ids uuid[] := array[]::uuid[];
  v_next_group_id uuid;
  v_lend_tx_id uuid;
  v_item jsonb;
  v_contact_id uuid;
  v_contact_name text;
  v_contact_archived boolean;
  v_share_amount bigint;
  v_share_base_amount bigint;
  v_seen_contact_ids uuid[] := array[]::uuid[];
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  if p_transaction_id is null or p_wallet_id is null or p_category_id is null then
    raise exception 'Transaction, wallet, and category are required.'
      using errcode = '22023';
  end if;

  if p_transacted_at is null then
    raise exception 'Transaction timestamp is required.'
      using errcode = '22023';
  end if;

  if p_my_amount_minor is null or p_my_amount_minor <= 0 then
    raise exception 'Your share amount_minor must be positive.'
      using errcode = '22023';
  end if;

  if p_splits is null or jsonb_typeof(p_splits) <> 'array' then
    raise exception 'Splits must be a JSON array.'
      using errcode = '22023';
  end if;

  v_split_count := jsonb_array_length(p_splits);
  if v_split_count > 0 and char_length(v_title) = 0 then
    raise exception 'Split bill title is required.'
      using errcode = '22023';
  end if;

  select anchor.id, anchor.ledger_id, anchor.group_id, l.base_currency_code
    into v_anchor
  from public.transactions anchor
  join public.ledgers l
    on l.id = anchor.ledger_id
   and l.owner_id = v_user_id
  where anchor.id = p_transaction_id
    and anchor.type = 'expense'
  for update of anchor;

  if not found then
    raise exception 'Expense transaction not found.'
      using errcode = 'P0002';
  end if;

  -- Lock existing linked debts & reject edits if any has recorded settlements
  if v_anchor.group_id is not null then
    perform 1
    from public.transactions t
    join public.debts d on d.origin_transaction_id = t.id
    where t.group_id = v_anchor.group_id
      and t.type = 'lend'
      and d.owner_id = v_user_id
    order by d.id
    for update of d;

    select
      array_agg(d.id),
      array_agg(t.id),
      coalesce(array_agg(d.contact_id), array[]::uuid[])
      into v_old_debt_ids, v_old_lend_tx_ids, v_old_contact_ids
    from public.transactions t
    join public.debts d on d.origin_transaction_id = t.id
    where t.group_id = v_anchor.group_id
      and t.type = 'lend'
      and d.owner_id = v_user_id;

    if v_old_debt_ids is not null and exists (
      select 1
      from public.debt_settlements s
      where s.debt_id = any(v_old_debt_ids)
    ) then
      raise exception 'Cannot modify a split bill that already has recorded settlements.'
        using errcode = '22023';
    end if;
  end if;

  select w.currency_code
    into v_wallet_currency
  from public.wallets w
  where w.id = p_wallet_id
    and w.owner_id = v_user_id;

  if not found then
    raise exception 'Source wallet not found.'
      using errcode = '23503';
  end if;

  if upper(trim(coalesce(p_currency_code, ''))) <> v_wallet_currency then
    raise exception 'Transaction currency_code (%) must match source wallet currency_code (%).',
      p_currency_code, v_wallet_currency
      using errcode = '22023';
  end if;

  if v_wallet_currency = v_anchor.base_currency_code then
    v_exchange_rate := 1;
    v_base_my_amount := p_my_amount_minor;
  else
    v_exchange_rate := p_exchange_rate;
    v_base_my_amount := p_base_my_amount_minor;
    if v_exchange_rate is null or v_exchange_rate <= 0 then
      raise exception 'exchange_rate must be positive.'
        using errcode = '22023';
    end if;
    if v_base_my_amount is null or v_base_my_amount <= 0 then
      raise exception 'base_amount_minor must be positive.'
        using errcode = '22023';
    end if;
  end if;

  -- Pre-validate new split participants before mutating data
  if v_split_count > 0 then
    for v_item in select value from jsonb_array_elements(p_splits)
    loop
      if jsonb_typeof(v_item) <> 'object' then
        raise exception 'Each split item must be an object.'
          using errcode = '22023';
      end if;

      v_contact_id := nullif(trim(coalesce(v_item ->> 'contact_id', '')), '')::uuid;
      v_share_amount := (v_item ->> 'amount_minor')::bigint;

      if v_contact_id is null then
        raise exception 'Split contact_id is required.'
          using errcode = '22023';
      end if;

      if v_contact_id = any(v_seen_contact_ids) then
        raise exception 'Duplicate contact in split participants.'
          using errcode = '22023';
      end if;
      v_seen_contact_ids := array_append(v_seen_contact_ids, v_contact_id);

      if v_share_amount is null or v_share_amount <= 0 then
        raise exception 'Split share amount_minor must be positive.'
          using errcode = '22023';
      end if;

      select c.is_archived
        into v_contact_archived
      from public.contacts c
      where c.id = v_contact_id
        and c.owner_id = v_user_id;

      if not found then
        raise exception 'Contact not found.'
          using errcode = '23503';
      end if;

      -- Allow keeping an existing archived participant, but reject adding a new archived one
      if v_contact_archived and not (v_contact_id = any(v_old_contact_ids)) then
        raise exception 'Cannot split a bill with an archived contact.'
          using errcode = '22023';
      end if;

      if v_wallet_currency <> v_anchor.base_currency_code then
        v_share_base_amount := (v_item ->> 'base_amount_minor')::bigint;
        if v_share_base_amount is null or v_share_base_amount <= 0 then
          raise exception 'Split share base_amount_minor must be positive.'
            using errcode = '22023';
        end if;
      end if;
    end loop;
  end if;

  -- Remove old linked debts and lend transactions
  if v_old_debt_ids is not null then
    perform set_config('moneta.allow_debt_transaction_delete', 'true', true);

    delete from public.debts
    where id = any(v_old_debt_ids);

    delete from public.transactions
    where id = any(v_old_lend_tx_ids);
  end if;

  if v_split_count > 0 then
    v_next_group_id := case
      when v_old_debt_ids is not null then v_anchor.group_id
      else coalesce(v_anchor.group_id, gen_random_uuid())
    end;
  else
    -- Only clear group_id if it belonged to the split bill we just dismantled
    v_next_group_id := case
      when v_old_debt_ids is not null then null
      else v_anchor.group_id
    end;
  end if;

  -- Update anchor expense row
  update public.transactions
  set
    wallet_id = p_wallet_id,
    category_id = p_category_id,
    transacted_at = p_transacted_at,
    incurred_at = coalesce(p_incurred_at, p_transacted_at),
    amount_minor = p_my_amount_minor,
    currency_code = v_wallet_currency,
    exchange_rate = v_exchange_rate,
    base_amount_minor = v_base_my_amount,
    description = v_description,
    note = v_note,
    group_id = v_next_group_id
  where id = p_transaction_id;

  -- Recreate lend transactions + receivable debts for new participants
  if v_split_count > 0 then
    for v_item in select value from jsonb_array_elements(p_splits)
    loop
      v_contact_id := (v_item ->> 'contact_id')::uuid;
      v_share_amount := (v_item ->> 'amount_minor')::bigint;
      v_share_base_amount := case
        when v_wallet_currency = v_anchor.base_currency_code then v_share_amount
        else (v_item ->> 'base_amount_minor')::bigint
      end;

      select c.name
        into v_contact_name
      from public.contacts c
      where c.id = v_contact_id
        and c.owner_id = v_user_id;

      insert into public.transactions (
        ledger_id,
        type,
        transacted_at,
        incurred_at,
        wallet_id,
        amount_minor,
        currency_code,
        exchange_rate,
        base_amount_minor,
        description,
        note,
        group_id
      )
      values (
        v_anchor.ledger_id,
        'lend',
        p_transacted_at,
        p_transacted_at,
        p_wallet_id,
        v_share_amount,
        v_wallet_currency,
        v_exchange_rate,
        v_share_base_amount,
        left(v_title || ' · ' || v_contact_name, 200),
        v_note,
        v_next_group_id
      )
      returning id into v_lend_tx_id;

      insert into public.debts (
        owner_id,
        contact_id,
        direction,
        title,
        currency_code,
        principal_minor,
        remaining_minor,
        issued_at,
        origin_transaction_id,
        note
      )
      values (
        v_user_id,
        v_contact_id,
        'receivable',
        v_title,
        v_wallet_currency,
        v_share_amount,
        v_share_amount,
        p_transacted_at,
        v_lend_tx_id,
        v_note
      );
    end loop;
  end if;

  return p_transaction_id;
end;
$$;

-- -----------------------------------------------------------------------------
-- 5. Delete a split expense atomically (anchor expense + all lend/debt pairs)
-- -----------------------------------------------------------------------------

create or replace function public.delete_split_expense(
  p_transaction_id uuid
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_anchor record;
  v_debt_ids uuid[];
  v_lend_tx_ids uuid[];
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  select anchor.id, anchor.group_id
    into v_anchor
  from public.transactions anchor
  join public.ledgers l
    on l.id = anchor.ledger_id
   and l.owner_id = v_user_id
  where anchor.id = p_transaction_id
    and anchor.type = 'expense'
  for update of anchor;

  if not found then
    raise exception 'Expense transaction not found.'
      using errcode = 'P0002';
  end if;

  if v_anchor.group_id is not null then
    perform 1
    from public.transactions t
    join public.debts d on d.origin_transaction_id = t.id
    where t.group_id = v_anchor.group_id
      and t.type = 'lend'
      and d.owner_id = v_user_id
    order by d.id
    for update of d;

    select array_agg(d.id), array_agg(t.id)
      into v_debt_ids, v_lend_tx_ids
    from public.transactions t
    join public.debts d on d.origin_transaction_id = t.id
    where t.group_id = v_anchor.group_id
      and t.type = 'lend'
      and d.owner_id = v_user_id;

    if v_debt_ids is not null and exists (
      select 1
      from public.debt_settlements s
      where s.debt_id = any(v_debt_ids)
    ) then
      raise exception 'Cannot delete a split bill that already has recorded settlements.'
        using errcode = '22023';
    end if;

    perform set_config('moneta.allow_debt_transaction_delete', 'true', true);

    if v_debt_ids is not null then
      delete from public.debts
      where id = any(v_debt_ids);

      delete from public.transactions
      where id = any(v_lend_tx_ids);
    end if;
  end if;

  delete from public.transactions
  where id = p_transaction_id;
end;
$$;

-- -----------------------------------------------------------------------------
-- 6. Function execution privileges
-- -----------------------------------------------------------------------------

revoke execute on function public.validate_transaction_delete() from public, anon;
revoke execute on function public.get_split_expense_participants(uuid) from public, anon;
revoke execute on function public.create_split_expense(
  uuid, uuid, uuid, timestamptz, timestamptz, bigint, text, numeric, bigint, text, text, text, jsonb
) from public, anon;
revoke execute on function public.update_split_expense(
  uuid, uuid, uuid, timestamptz, timestamptz, bigint, text, numeric, bigint, text, text, text, jsonb
) from public, anon;
revoke execute on function public.delete_split_expense(uuid) from public, anon;

grant execute on function public.get_split_expense_participants(uuid) to authenticated;
grant execute on function public.create_split_expense(
  uuid, uuid, uuid, timestamptz, timestamptz, bigint, text, numeric, bigint, text, text, text, jsonb
) to authenticated;
grant execute on function public.update_split_expense(
  uuid, uuid, uuid, timestamptz, timestamptz, bigint, text, numeric, bigint, text, text, text, jsonb
) to authenticated;
grant execute on function public.delete_split_expense(uuid) to authenticated;
