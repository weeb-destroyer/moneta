-- =============================================================================
-- Moneta Phase 2A: Loans & Debts (Approach B — Extended TransactionType)
-- =============================================================================
-- Scope:
--   - Extends `transactions.type` with `lend`, `borrow`, `repay_in`, `repay_out`
--     and adds optional `group_id` for linking principal + interest entries.
--   - Adds owner-scoped `contacts`, `debts`, and `debt_settlements` tables with
--     RLS enforced via `(select auth.jwt() ->> 'sub')`.
--   - Provides atomic SECURITY INVOKER RPCs: `create_debt`,
--     `record_debt_settlement`, `delete_debt_settlement`, and `delete_debt`.
--   - Prevents direct deletion of debt-linked transactions outside debt RPCs or
--     `delete_ledger`.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Extend public.transactions for debt cash-flow types & group_id
-- -----------------------------------------------------------------------------

alter table public.transactions
  add column if not exists group_id uuid;

create index if not exists transactions_group_id_idx
  on public.transactions (group_id)
  where (group_id is not null);

alter table public.transactions
  drop constraint if exists transactions_type_valid;

alter table public.transactions
  add constraint transactions_type_valid
  check (type in ('expense', 'income', 'transfer', 'lend', 'borrow', 'repay_in', 'repay_out'));

alter table public.transactions
  drop constraint if exists transactions_shape_valid;

alter table public.transactions
  add constraint transactions_shape_valid
  check (
    (
      type in ('expense', 'income')
      and category_id is not null
      and destination_wallet_id is null
      and destination_amount_minor is null
      and destination_currency_code is null
    )
    or (
      type = 'transfer'
      and category_id is null
      and destination_wallet_id is not null
      and destination_wallet_id <> wallet_id
      and destination_amount_minor is not null
      and destination_amount_minor > 0
      and destination_currency_code is not null
      and destination_currency_code ~ '^[A-Z]{3}$'
      and incurred_at = transacted_at
    )
    or (
      type in ('lend', 'borrow', 'repay_in', 'repay_out')
      and category_id is null
      and destination_wallet_id is null
      and destination_amount_minor is null
      and destination_currency_code is null
      and incurred_at = transacted_at
    )
  );

-- Update wallet balance sync trigger for the 4 new debt cash-flow types
create or replace function public.sync_wallet_balances_on_transaction()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_wallet_ids uuid[];
begin
  select array_agg(distinct id order by id)
    into v_wallet_ids
  from (
    select id
    from unnest(
      array[
        case when tg_op in ('UPDATE', 'DELETE') then old.wallet_id end,
        case when tg_op in ('UPDATE', 'DELETE') then old.destination_wallet_id end,
        case when tg_op in ('INSERT', 'UPDATE') then new.wallet_id end,
        case when tg_op in ('INSERT', 'UPDATE') then new.destination_wallet_id end
      ]
    ) as t(id)
    where id is not null
  ) as affected;

  if v_wallet_ids is not null then
    perform 1
    from public.wallets w
    where w.id = any(v_wallet_ids)
    order by w.id
    for update;
  end if;

  -- Reverse OLD transaction impact
  if tg_op in ('UPDATE', 'DELETE') then
    if old.type in ('expense', 'lend', 'repay_out') then
      update public.wallets
      set current_balance_minor = current_balance_minor + old.amount_minor
      where id = old.wallet_id;
    elsif old.type in ('income', 'borrow', 'repay_in') then
      update public.wallets
      set current_balance_minor = current_balance_minor - old.amount_minor
      where id = old.wallet_id;
    elsif old.type = 'transfer' then
      update public.wallets
      set current_balance_minor = current_balance_minor + old.amount_minor
      where id = old.wallet_id;

      update public.wallets
      set current_balance_minor = current_balance_minor - old.destination_amount_minor
      where id = old.destination_wallet_id;
    end if;
  end if;

  -- Apply NEW transaction impact
  if tg_op in ('INSERT', 'UPDATE') then
    if new.type in ('expense', 'lend', 'repay_out') then
      update public.wallets
      set current_balance_minor = current_balance_minor - new.amount_minor
      where id = new.wallet_id;
    elsif new.type in ('income', 'borrow', 'repay_in') then
      update public.wallets
      set current_balance_minor = current_balance_minor + new.amount_minor
      where id = new.wallet_id;
    elsif new.type = 'transfer' then
      update public.wallets
      set current_balance_minor = current_balance_minor - new.amount_minor
      where id = new.wallet_id;

      update public.wallets
      set current_balance_minor = current_balance_minor + new.destination_amount_minor
      where id = new.destination_wallet_id;
    end if;
  end if;

  return coalesce(new, old);
end;
$$;

-- -----------------------------------------------------------------------------
-- 2. New tables: contacts, debts, debt_settlements
-- -----------------------------------------------------------------------------

create table public.contacts (
  id uuid primary key default gen_random_uuid(),
  owner_id text not null default (auth.jwt() ->> 'sub'),
  name text not null,
  phone text,
  note text,
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint contacts_owner_id_not_empty check (char_length(trim(owner_id)) > 0),
  constraint contacts_name_length check (char_length(trim(name)) between 1 and 100)
);

create table public.debts (
  id uuid primary key default gen_random_uuid(),
  owner_id text not null default (auth.jwt() ->> 'sub'),
  contact_id uuid not null references public.contacts(id) on delete restrict,
  direction text not null,
  title text not null,
  currency_code text not null default 'VND',
  principal_minor bigint not null,
  remaining_minor bigint not null,
  issued_at timestamptz not null,
  due_at timestamptz,
  status text not null default 'open',
  origin_transaction_id uuid references public.transactions(id) on delete set null,
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint debts_owner_id_not_empty check (char_length(trim(owner_id)) > 0),
  constraint debts_direction_valid check (direction in ('receivable', 'payable')),
  constraint debts_title_length check (char_length(trim(title)) between 1 and 150),
  constraint debts_currency_iso check (currency_code ~ '^[A-Z]{3}$'),
  constraint debts_principal_positive check (principal_minor > 0),
  constraint debts_remaining_bounds check (remaining_minor >= 0 and remaining_minor <= principal_minor),
  constraint debts_status_valid check (status in ('open', 'partial', 'settled'))
);

create table public.debt_settlements (
  id uuid primary key default gen_random_uuid(),
  debt_id uuid not null references public.debts(id) on delete cascade,
  principal_minor bigint not null,
  interest_minor bigint not null default 0,
  settled_at timestamptz not null,
  transaction_id uuid references public.transactions(id) on delete set null,
  interest_transaction_id uuid references public.transactions(id) on delete set null,
  note text,
  created_at timestamptz not null default now(),
  constraint debt_settlements_principal_positive check (principal_minor > 0),
  constraint debt_settlements_interest_non_negative check (interest_minor >= 0)
);

-- Indexes
create index contacts_owner_active_name_idx
  on public.contacts (owner_id, is_archived, name);

create index debts_owner_status_due_idx
  on public.debts (owner_id, status, due_at, issued_at desc);

create index debts_contact_id_idx
  on public.debts (contact_id);

create index debts_origin_tx_idx
  on public.debts (origin_transaction_id)
  where (origin_transaction_id is not null);

create index debt_settlements_debt_settled_idx
  on public.debt_settlements (debt_id, settled_at desc, id desc);

create index debt_settlements_tx_idx
  on public.debt_settlements (transaction_id)
  where (transaction_id is not null);

create index debt_settlements_interest_tx_idx
  on public.debt_settlements (interest_transaction_id)
  where (interest_transaction_id is not null);

-- -----------------------------------------------------------------------------
-- 3. Triggers for updated_at, ownership validation, and debt-tx protection
-- -----------------------------------------------------------------------------

create trigger contacts_set_updated_at
  before update on public.contacts
  for each row execute function public.set_updated_at();

create trigger debts_set_updated_at
  before update on public.debts
  for each row execute function public.set_updated_at();

create or replace function public.validate_contact_write()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and new.owner_id is distinct from old.owner_id then
    raise exception 'Cannot change contact owner.'
      using errcode = '22023';
  end if;

  new.name := trim(new.name);
  if new.phone is not null then
    new.phone := nullif(trim(new.phone), '');
  end if;
  if new.note is not null then
    new.note := nullif(trim(new.note), '');
  end if;

  return new;
end;
$$;

create trigger contacts_validate_write
  before insert or update on public.contacts
  for each row execute function public.validate_contact_write();

create or replace function public.validate_debt_write()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_contact_owner_id text;
begin
  if tg_op = 'UPDATE' then
    if new.owner_id is distinct from old.owner_id then
      raise exception 'Cannot change debt owner.'
        using errcode = '22023';
    end if;

    if new.direction is distinct from old.direction then
      raise exception 'Cannot change debt direction.'
        using errcode = '22023';
    end if;

    if new.currency_code is distinct from old.currency_code then
      raise exception 'Cannot change debt currency_code.'
        using errcode = '22023';
    end if;

    if new.principal_minor is distinct from old.principal_minor then
      raise exception 'Cannot change debt principal_minor.'
        using errcode = '22023';
    end if;
  end if;

  select c.owner_id
    into v_contact_owner_id
  from public.contacts c
  where c.id = new.contact_id;

  if not found then
    raise exception 'Contact not found.'
      using errcode = '23503';
  end if;

  if v_contact_owner_id <> new.owner_id then
    raise exception 'Contact must belong to the same owner.'
      using errcode = '22023';
  end if;

  new.title := trim(new.title);
  new.currency_code := upper(trim(new.currency_code));
  if new.note is not null then
    new.note := nullif(trim(new.note), '');
  end if;

  if new.remaining_minor = 0 then
    new.status := 'settled';
  elsif new.remaining_minor < new.principal_minor then
    new.status := 'partial';
  else
    new.status := 'open';
  end if;

  return new;
end;
$$;

create trigger debts_validate_write
  before insert or update on public.debts
  for each row execute function public.validate_debt_write();

-- Guard against deleting debt-linked transactions directly from the Ledger screen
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

  return old;
end;
$$;

drop trigger if exists transactions_validate_delete on public.transactions;
create trigger transactions_validate_delete
  before delete on public.transactions
  for each row execute function public.validate_transaction_delete();

-- -----------------------------------------------------------------------------
-- 4. Row Level Security & privileges
-- -----------------------------------------------------------------------------

alter table public.contacts enable row level security;
alter table public.debts enable row level security;
alter table public.debt_settlements enable row level security;

revoke all on table public.contacts from anon;
revoke all on table public.debts from anon;
revoke all on table public.debt_settlements from anon;

grant select, insert, update, delete on table public.contacts to authenticated;
grant select, insert, update, delete on table public.debts to authenticated;
grant select, insert, update, delete on table public.debt_settlements to authenticated;

-- contacts policies
create policy contacts_select_own on public.contacts
  for select
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'));

create policy contacts_insert_own on public.contacts
  for insert
  to authenticated
  with check (owner_id = (select auth.jwt() ->> 'sub'));

create policy contacts_update_own on public.contacts
  for update
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'))
  with check (owner_id = (select auth.jwt() ->> 'sub'));

create policy contacts_delete_own on public.contacts
  for delete
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'));

-- debts policies
create policy debts_select_own on public.debts
  for select
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'));

create policy debts_insert_own on public.debts
  for insert
  to authenticated
  with check (owner_id = (select auth.jwt() ->> 'sub'));

create policy debts_update_own on public.debts
  for update
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'))
  with check (owner_id = (select auth.jwt() ->> 'sub'));

create policy debts_delete_own on public.debts
  for delete
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'));

-- debt_settlements policies
create policy debt_settlements_select_own on public.debt_settlements
  for select
  to authenticated
  using (
    exists (
      select 1
      from public.debts d
      where d.id = debt_id
        and d.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

create policy debt_settlements_insert_own on public.debt_settlements
  for insert
  to authenticated
  with check (
    exists (
      select 1
      from public.debts d
      where d.id = debt_id
        and d.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

create policy debt_settlements_update_own on public.debt_settlements
  for update
  to authenticated
  using (
    exists (
      select 1
      from public.debts d
      where d.id = debt_id
        and d.owner_id = (select auth.jwt() ->> 'sub')
    )
  )
  with check (
    exists (
      select 1
      from public.debts d
      where d.id = debt_id
        and d.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

create policy debt_settlements_delete_own on public.debt_settlements
  for delete
  to authenticated
  using (
    exists (
      select 1
      from public.debts d
      where d.id = debt_id
        and d.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

-- -----------------------------------------------------------------------------
-- 5. Atomic RPCs for debt lifecycle & updated delete_ledger
-- -----------------------------------------------------------------------------

create or replace function public.create_debt(
  p_contact_id uuid,
  p_direction text,
  p_title text,
  p_currency_code text,
  p_principal_minor bigint,
  p_issued_at timestamptz,
  p_due_at timestamptz default null,
  p_note text default null,
  p_record_transaction boolean default false,
  p_ledger_id uuid default null,
  p_wallet_id uuid default null,
  p_exchange_rate numeric default 1,
  p_base_amount_minor bigint default null
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_currency text := upper(trim(coalesce(p_currency_code, '')));
  v_wallet_currency text;
  v_tx_type text;
  v_tx_id uuid;
  v_debt_id uuid;
  v_base_amount bigint;
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  if p_direction not in ('receivable', 'payable') then
    raise exception 'Invalid debt direction.'
      using errcode = '22023';
  end if;

  if p_principal_minor is null or p_principal_minor <= 0 then
    raise exception 'Debt principal_minor must be positive.'
      using errcode = '22023';
  end if;

  if p_record_transaction then
    if p_ledger_id is null or p_wallet_id is null then
      raise exception 'Ledger and wallet are required when recording a debt transaction.'
        using errcode = '22023';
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

    v_currency := v_wallet_currency;
    v_tx_type := case when p_direction = 'receivable' then 'lend' else 'borrow' end;
    v_base_amount := coalesce(p_base_amount_minor, p_principal_minor);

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
      note
    )
    values (
      p_ledger_id,
      v_tx_type,
      p_issued_at,
      p_issued_at,
      p_wallet_id,
      p_principal_minor,
      v_currency,
      coalesce(p_exchange_rate, 1),
      v_base_amount,
      trim(p_title),
      nullif(trim(coalesce(p_note, '')), '')
    )
    returning id into v_tx_id;
  end if;

  insert into public.debts (
    owner_id,
    contact_id,
    direction,
    title,
    currency_code,
    principal_minor,
    remaining_minor,
    issued_at,
    due_at,
    origin_transaction_id,
    note
  )
  values (
    v_user_id,
    p_contact_id,
    p_direction,
    trim(p_title),
    v_currency,
    p_principal_minor,
    p_principal_minor,
    p_issued_at,
    p_due_at,
    v_tx_id,
    nullif(trim(coalesce(p_note, '')), '')
  )
  returning id into v_debt_id;

  return v_debt_id;
end;
$$;

create or replace function public.record_debt_settlement(
  p_debt_id uuid,
  p_principal_minor bigint,
  p_interest_minor bigint default 0,
  p_settled_at timestamptz default now(),
  p_note text default null,
  p_record_transaction boolean default false,
  p_ledger_id uuid default null,
  p_wallet_id uuid default null,
  p_interest_category_id uuid default null,
  p_exchange_rate numeric default 1,
  p_base_principal_minor bigint default null,
  p_base_interest_minor bigint default null
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_debt record;
  v_wallet_currency text;
  v_group_id uuid;
  v_principal_tx_id uuid;
  v_interest_tx_id uuid;
  v_settlement_id uuid;
  v_principal_tx_type text;
  v_interest_tx_type text;
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  if p_principal_minor is null or p_principal_minor <= 0 then
    raise exception 'Settlement principal_minor must be positive.'
      using errcode = '22023';
  end if;

  if p_interest_minor is null or p_interest_minor < 0 then
    raise exception 'Settlement interest_minor cannot be negative.'
      using errcode = '22023';
  end if;

  select d.id, d.owner_id, d.direction, d.title, d.currency_code, d.remaining_minor
    into v_debt
  from public.debts d
  where d.id = p_debt_id
    and d.owner_id = v_user_id
  for update;

  if not found then
    raise exception 'Debt not found.'
      using errcode = 'P0002';
  end if;

  if p_principal_minor > v_debt.remaining_minor then
    raise exception 'Settlement amount exceeds remaining debt balance.'
      using errcode = '22023';
  end if;

  if p_record_transaction then
    if p_ledger_id is null or p_wallet_id is null then
      raise exception 'Ledger and wallet are required when recording a settlement transaction.'
        using errcode = '22023';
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

    if v_wallet_currency <> v_debt.currency_code then
      raise exception 'Settlement wallet currency (%) must match debt currency (%).',
        v_wallet_currency, v_debt.currency_code
        using errcode = '22023';
    end if;

    v_group_id := case when p_interest_minor > 0 then gen_random_uuid() else null end;
    v_principal_tx_type := case when v_debt.direction = 'receivable' then 'repay_in' else 'repay_out' end;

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
      v_principal_tx_type,
      p_settled_at,
      p_settled_at,
      p_wallet_id,
      p_principal_minor,
      v_debt.currency_code,
      coalesce(p_exchange_rate, 1),
      coalesce(p_base_principal_minor, p_principal_minor),
      v_debt.title,
      nullif(trim(coalesce(p_note, '')), ''),
      v_group_id
    )
    returning id into v_principal_tx_id;

    if p_interest_minor > 0 then
      if p_interest_category_id is null then
        raise exception 'Interest category is required when interest_minor is greater than zero.'
          using errcode = '22023';
      end if;

      v_interest_tx_type := case when v_debt.direction = 'receivable' then 'income' else 'expense' end;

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
        v_interest_tx_type,
        p_settled_at,
        p_settled_at,
        p_wallet_id,
        p_interest_minor,
        v_debt.currency_code,
        coalesce(p_exchange_rate, 1),
        coalesce(p_base_interest_minor, p_interest_minor),
        p_interest_category_id,
        v_debt.title,
        nullif(trim(coalesce(p_note, '')), ''),
        v_group_id
      )
      returning id into v_interest_tx_id;
    end if;
  end if;

  insert into public.debt_settlements (
    debt_id,
    principal_minor,
    interest_minor,
    settled_at,
    transaction_id,
    interest_transaction_id,
    note
  )
  values (
    p_debt_id,
    p_principal_minor,
    p_interest_minor,
    p_settled_at,
    v_principal_tx_id,
    v_interest_tx_id,
    nullif(trim(coalesce(p_note, '')), '')
  )
  returning id into v_settlement_id;

  update public.debts
  set remaining_minor = remaining_minor - p_principal_minor
  where id = p_debt_id;

  return v_settlement_id;
end;
$$;

create or replace function public.delete_debt_settlement(
  p_settlement_id uuid
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_settlement record;
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  select s.id, s.debt_id, s.principal_minor, s.transaction_id, s.interest_transaction_id
    into v_settlement
  from public.debt_settlements s
  join public.debts d on d.id = s.debt_id
  where s.id = p_settlement_id
    and d.owner_id = v_user_id
  for update of d;

  if not found then
    raise exception 'Debt settlement not found.'
      using errcode = 'P0002';
  end if;

  perform set_config('moneta.allow_debt_transaction_delete', 'true', true);

  delete from public.debt_settlements
  where id = v_settlement.id;

  update public.debts
  set remaining_minor = remaining_minor + v_settlement.principal_minor
  where id = v_settlement.debt_id;

  if v_settlement.transaction_id is not null then
    delete from public.transactions where id = v_settlement.transaction_id;
  end if;

  if v_settlement.interest_transaction_id is not null then
    delete from public.transactions where id = v_settlement.interest_transaction_id;
  end if;
end;
$$;

create or replace function public.delete_debt(
  p_debt_id uuid
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_origin_tx_id uuid;
  v_tx_ids uuid[];
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  select d.origin_transaction_id
    into v_origin_tx_id
  from public.debts d
  where d.id = p_debt_id
    and d.owner_id = v_user_id
  for update;

  if not found then
    raise exception 'Debt not found.'
      using errcode = 'P0002';
  end if;

  select array_agg(tx_id)
    into v_tx_ids
  from (
    select v_origin_tx_id as tx_id where v_origin_tx_id is not null
    union
    select s.transaction_id from public.debt_settlements s where s.debt_id = p_debt_id and s.transaction_id is not null
    union
    select s.interest_transaction_id from public.debt_settlements s where s.debt_id = p_debt_id and s.interest_transaction_id is not null
  ) as linked;

  perform set_config('moneta.allow_debt_transaction_delete', 'true', true);

  delete from public.debts
  where id = p_debt_id
    and owner_id = v_user_id;

  if v_tx_ids is not null then
    delete from public.transactions
    where id = any(v_tx_ids);
  end if;
end;
$$;

-- Update delete_ledger to allow deleting debt-linked transactions inside the deleted ledger
create or replace function public.delete_ledger(
  p_ledger_id uuid
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_ledger_count bigint;
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  if p_ledger_id is null then
    raise exception 'Ledger ID is required.'
      using errcode = '22023';
  end if;

  perform pg_advisory_xact_lock(hashtext('delete_ledger:' || v_user_id));

  if not exists (
    select 1
    from public.ledgers l
    where l.id = p_ledger_id
      and l.owner_id = v_user_id
  ) then
    raise exception 'Ledger not found.'
      using errcode = 'P0002';
  end if;

  select count(*)
    into v_ledger_count
  from public.ledgers l
  where l.owner_id = v_user_id;

  if v_ledger_count <= 1 then
    raise exception 'Cannot delete the last remaining ledger.'
      using errcode = '22023';
  end if;

  perform set_config('moneta.allow_system_category_delete', 'true', true);
  perform set_config('moneta.allow_debt_transaction_delete', 'true', true);

  delete from public.transactions
  where ledger_id = p_ledger_id;

  delete from public.categories
  where ledger_id = p_ledger_id
    and parent_id is not null;

  delete from public.categories
  where ledger_id = p_ledger_id;

  delete from public.ledgers
  where id = p_ledger_id
    and owner_id = v_user_id;
end;
$$;
