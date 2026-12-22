-- =============================================================================
-- Default "Trả nợ" / "Thu nợ" categories for debt settlement interest
-- =============================================================================
-- Seeds "Trả nợ" (expense) and "Thu nợ" (income) for existing ledgers and new
-- ledgers created via bootstrap_personal_ledger / create_ledger, and updates
-- record_debt_settlement to fall back to them when p_interest_category_id is
-- omitted.
-- =============================================================================

-- 1. Backfill existing ledgers missing "Trả nợ" (expense) or "Thu nợ" (income)
insert into public.categories (ledger_id, name, type, icon, sort_order, is_system)
select l.id, 'Trả nợ', 'expense', 'landmark', 11, false
from public.ledgers l
where not exists (
  select 1
  from public.categories c
  where c.ledger_id = l.id
    and c.type = 'expense'
    and c.parent_id is null
    and lower(trim(c.name)) = 'trả nợ'
);

insert into public.categories (ledger_id, name, type, icon, sort_order, is_system)
select l.id, 'Thu nợ', 'income', 'hand-coins', 5, false
from public.ledgers l
where not exists (
  select 1
  from public.categories c
  where c.ledger_id = l.id
    and c.type = 'income'
    and c.parent_id is null
    and lower(trim(c.name)) = 'thu nợ'
);

-- 2. Update bootstrap_personal_ledger & create_ledger starter categories
create or replace function public.bootstrap_personal_ledger(
  p_name text default 'Sổ cá nhân',
  p_base_currency_code text default 'VND'
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_ledger_id uuid;
  v_name text := trim(coalesce(p_name, ''));
  v_currency text := upper(trim(coalesce(p_base_currency_code, '')));
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  if char_length(v_name) not between 1 and 100 then
    raise exception 'Ledger name must be between 1 and 100 characters.'
      using errcode = '22023';
  end if;

  if v_currency !~ '^[A-Z]{3}$' then
    raise exception 'base_currency_code must be a 3-letter ISO 4217 code.'
      using errcode = '22023';
  end if;

  perform pg_advisory_xact_lock(hashtext('bootstrap_personal_ledger:' || v_user_id));

  select l.id
    into v_ledger_id
  from public.ledgers l
  where l.owner_id = v_user_id
  order by l.created_at asc, l.id asc
  limit 1;

  if v_ledger_id is not null then
    return v_ledger_id;
  end if;

  insert into public.ledgers (owner_id, name, base_currency_code)
  values (v_user_id, v_name, v_currency)
  returning id into v_ledger_id;

  -- Starter wallets only if the user has no wallets yet
  if not exists (
    select 1
    from public.wallets w
    where w.owner_id = v_user_id
  ) then
    insert into public.wallets (owner_id, name, type, currency_code, opening_balance_minor, icon, sort_order)
    values
      (v_user_id, 'Tiền mặt', 'cash', v_currency, 0, 'banknote', 1),
      (v_user_id, 'Tài khoản ngân hàng', 'bank', v_currency, 0, 'landmark', 2);
  end if;

  -- Starter expense & income categories (only "Khác" fallback categories are protected system rows)
  insert into public.categories (ledger_id, name, type, icon, sort_order, is_system)
  values
    (v_ledger_id, 'Ăn uống', 'expense', 'utensils', 1, false),
    (v_ledger_id, 'Đi chợ / Nhu yếu phẩm', 'expense', 'shopping-basket', 2, false),
    (v_ledger_id, 'Nhà ở & Hóa đơn', 'expense', 'house', 3, false),
    (v_ledger_id, 'Di chuyển', 'expense', 'car', 4, false),
    (v_ledger_id, 'Mua sắm', 'expense', 'shopping-bag', 5, false),
    (v_ledger_id, 'Sức khỏe', 'expense', 'heart-pulse', 6, false),
    (v_ledger_id, 'Học tập / Phát triển', 'expense', 'graduation-cap', 7, false),
    (v_ledger_id, 'Giải trí', 'expense', 'gamepad-2', 8, false),
    (v_ledger_id, 'Quà tặng / Hiếu hỉ', 'expense', 'gift', 9, false),
    (v_ledger_id, 'Khác', 'expense', 'ellipsis', 10, true),
    (v_ledger_id, 'Trả nợ', 'expense', 'landmark', 11, false),
    (v_ledger_id, 'Lương', 'income', 'briefcase', 1, false),
    (v_ledger_id, 'Thưởng', 'income', 'trophy', 2, false),
    (v_ledger_id, 'Kinh doanh / Làm thêm', 'income', 'wallet', 3, false),
    (v_ledger_id, 'Khác', 'income', 'ellipsis', 4, true),
    (v_ledger_id, 'Thu nợ', 'income', 'hand-coins', 5, false);

  return v_ledger_id;
end;
$$;

create or replace function public.create_ledger(
  p_name text,
  p_base_currency_code text default 'VND'
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_ledger_id uuid;
  v_name text := trim(coalesce(p_name, ''));
  v_currency text := upper(trim(coalesce(p_base_currency_code, '')));
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  if char_length(v_name) not between 1 and 100 then
    raise exception 'Ledger name must be between 1 and 100 characters.'
      using errcode = '22023';
  end if;

  if v_currency !~ '^[A-Z]{3}$' then
    raise exception 'base_currency_code must be a 3-letter ISO 4217 code.'
      using errcode = '22023';
  end if;

  insert into public.ledgers (owner_id, name, base_currency_code)
  values (v_user_id, v_name, v_currency)
  returning id into v_ledger_id;

  -- Starter expense & income categories (only "Khác" fallback categories are protected system rows)
  insert into public.categories (ledger_id, name, type, icon, sort_order, is_system)
  values
    (v_ledger_id, 'Ăn uống', 'expense', 'utensils', 1, false),
    (v_ledger_id, 'Đi chợ / Nhu yếu phẩm', 'expense', 'shopping-basket', 2, false),
    (v_ledger_id, 'Nhà ở & Hóa đơn', 'expense', 'house', 3, false),
    (v_ledger_id, 'Di chuyển', 'expense', 'car', 4, false),
    (v_ledger_id, 'Mua sắm', 'expense', 'shopping-bag', 5, false),
    (v_ledger_id, 'Sức khỏe', 'expense', 'heart-pulse', 6, false),
    (v_ledger_id, 'Học tập / Phát triển', 'expense', 'graduation-cap', 7, false),
    (v_ledger_id, 'Giải trí', 'expense', 'gamepad-2', 8, false),
    (v_ledger_id, 'Quà tặng / Hiếu hỉ', 'expense', 'gift', 9, false),
    (v_ledger_id, 'Khác', 'expense', 'ellipsis', 10, true),
    (v_ledger_id, 'Trả nợ', 'expense', 'landmark', 11, false),
    (v_ledger_id, 'Lương', 'income', 'briefcase', 1, false),
    (v_ledger_id, 'Thưởng', 'income', 'trophy', 2, false),
    (v_ledger_id, 'Kinh doanh / Làm thêm', 'income', 'wallet', 3, false),
    (v_ledger_id, 'Khác', 'income', 'ellipsis', 4, true),
    (v_ledger_id, 'Thu nợ', 'income', 'hand-coins', 5, false);

  return v_ledger_id;
end;
$$;

-- 3. Fall back to "Trả nợ" / "Thu nợ" (then "Khác") when p_interest_category_id is omitted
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
  v_interest_category_id uuid;
  v_default_category_name text;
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
      v_interest_tx_type := case when v_debt.direction = 'receivable' then 'income' else 'expense' end;
      v_default_category_name := case when v_debt.direction = 'receivable' then 'thu nợ' else 'trả nợ' end;
      v_interest_category_id := p_interest_category_id;

      if v_interest_category_id is null then
        select c.id
          into v_interest_category_id
        from public.categories c
        where c.ledger_id = p_ledger_id
          and c.type = v_interest_tx_type
          and c.is_archived = false
        order by
          (lower(trim(c.name)) = v_default_category_name) desc,
          c.is_system desc,
          c.sort_order asc,
          c.created_at asc
        limit 1;
      end if;

      if v_interest_category_id is null then
        raise exception 'Interest category is required when interest_minor is greater than zero.'
          using errcode = '22023';
      end if;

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
        v_interest_category_id,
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
