-- =============================================================================
-- Moneta Phase 1: Personal Accounting Ledger Schema
-- =============================================================================
-- Scope:
--   - Single-owner personal ledger (owner_id = Firebase Auth UID as text)
--   - Multi-currency ready (ISO 4217 codes, bigint minor units, rate snapshots)
--   - Dual-date reporting (transacted_at = cash basis, incurred_at = accrual)
--   - Atomic wallet balance sync with deadlock-safe deterministic row locking
--   - RLS enforced via Firebase Auth JWT: (select auth.jwt() ->> 'sub')
--
-- Out of scope for Phase 1 (deferred to later migrations):
--   - Family sharing (ledger_members)
--   - Pay-on-behalf / split bills & debt book (contacts, debts, receivable/payable)
--   - Automatic FX rate lookup table (exchange_rates)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Core tables
-- -----------------------------------------------------------------------------

create table public.ledgers (
  id uuid primary key default gen_random_uuid(),
  owner_id text not null,
  name text not null,
  base_currency_code text not null default 'VND',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint ledgers_owner_id_not_empty check (char_length(trim(owner_id)) > 0),
  constraint ledgers_name_length check (char_length(trim(name)) between 1 and 100),
  constraint ledgers_base_currency_iso check (base_currency_code ~ '^[A-Z]{3}$')
);

create table public.wallets (
  id uuid primary key default gen_random_uuid(),
  ledger_id uuid not null references public.ledgers(id) on delete cascade,
  name text not null,
  type text not null,
  currency_code text not null default 'VND',
  opening_balance_minor bigint not null default 0,
  current_balance_minor bigint not null default 0,
  icon text,
  color text,
  sort_order integer not null default 0,
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint wallets_name_length check (char_length(trim(name)) between 1 and 100),
  constraint wallets_type_valid check (type in ('cash', 'bank', 'e_wallet', 'credit_card', 'savings')),
  constraint wallets_currency_iso check (currency_code ~ '^[A-Z]{3}$')
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  ledger_id uuid not null references public.ledgers(id) on delete cascade,
  parent_id uuid references public.categories(id) on delete restrict,
  name text not null,
  type text not null,
  icon text,
  color text,
  sort_order integer not null default 0,
  is_system boolean not null default false,
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint categories_name_length check (char_length(trim(name)) between 1 and 100),
  constraint categories_type_valid check (type in ('expense', 'income')),
  constraint categories_no_self_parent check (parent_id is null or parent_id <> id)
);

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  ledger_id uuid not null references public.ledgers(id) on delete cascade,
  type text not null,
  transacted_at timestamptz not null,
  incurred_at timestamptz not null,
  wallet_id uuid not null references public.wallets(id) on delete restrict,
  amount_minor bigint not null,
  currency_code text not null,
  exchange_rate numeric(18, 8) not null default 1,
  base_amount_minor bigint not null,
  category_id uuid references public.categories(id) on delete restrict,
  destination_wallet_id uuid references public.wallets(id) on delete restrict,
  destination_amount_minor bigint,
  destination_currency_code text,
  note text,
  created_by text not null default (auth.jwt() ->> 'sub'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint transactions_type_valid check (type in ('expense', 'income', 'transfer')),
  constraint transactions_amount_positive check (amount_minor > 0),
  constraint transactions_base_amount_positive check (base_amount_minor > 0),
  constraint transactions_exchange_rate_positive check (exchange_rate > 0),
  constraint transactions_currency_iso check (currency_code ~ '^[A-Z]{3}$'),
  constraint transactions_created_by_not_empty check (char_length(trim(created_by)) > 0),
  constraint transactions_shape_valid check (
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
  )
);

-- -----------------------------------------------------------------------------
-- 2. Indexes (RLS ownership, foreign keys, and dual-date reporting patterns)
-- -----------------------------------------------------------------------------

create index ledgers_owner_id_idx
  on public.ledgers (owner_id);

create index wallets_ledger_id_sort_idx
  on public.wallets (ledger_id, sort_order, created_at);

create index wallets_ledger_active_idx
  on public.wallets (ledger_id, sort_order)
  where (not is_archived);

create index categories_ledger_type_sort_idx
  on public.categories (ledger_id, type, sort_order, created_at);

create index categories_parent_id_idx
  on public.categories (parent_id)
  where (parent_id is not null);

create index transactions_ledger_transacted_idx
  on public.transactions (ledger_id, transacted_at desc, id desc);

create index transactions_ledger_incurred_idx
  on public.transactions (ledger_id, incurred_at desc, id desc);

create index transactions_wallet_transacted_idx
  on public.transactions (wallet_id, transacted_at desc, id desc);

create index transactions_dest_wallet_transacted_idx
  on public.transactions (destination_wallet_id, transacted_at desc, id desc)
  where (destination_wallet_id is not null);

create index transactions_category_incurred_idx
  on public.transactions (category_id, incurred_at desc)
  where (category_id is not null);

-- -----------------------------------------------------------------------------
-- 3. Trigger functions (SECURITY INVOKER with empty search_path)
-- -----------------------------------------------------------------------------

create or replace function public.set_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create or replace function public.handle_wallet_write()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.current_balance_minor := new.opening_balance_minor;
    return new;
  end if;

  if new.ledger_id is distinct from old.ledger_id then
    raise exception 'Cannot move a wallet to another ledger.'
      using errcode = '22023';
  end if;

  if new.currency_code is distinct from old.currency_code then
    if exists (
      select 1
      from public.transactions t
      where t.wallet_id = old.id
         or t.destination_wallet_id = old.id
    ) then
      raise exception 'Cannot change currency_code of a wallet that already has transactions.'
        using errcode = '22023';
    end if;
  end if;

  if new.opening_balance_minor is distinct from old.opening_balance_minor then
    new.current_balance_minor :=
      old.current_balance_minor + (new.opening_balance_minor - old.opening_balance_minor);
  end if;

  return new;
end;
$$;

create or replace function public.validate_category_write()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_parent_ledger_id uuid;
  v_parent_type text;
  v_parent_parent_id uuid;
begin
  if tg_op = 'UPDATE' then
    if new.ledger_id is distinct from old.ledger_id then
      raise exception 'Cannot move a category to another ledger.'
        using errcode = '22023';
    end if;

    if new.type is distinct from old.type then
      if exists (select 1 from public.categories c where c.parent_id = old.id) then
        raise exception 'Cannot change type of a category that has child categories.'
          using errcode = '22023';
      end if;

      if exists (select 1 from public.transactions t where t.category_id = old.id) then
        raise exception 'Cannot change type of a category that already has transactions.'
          using errcode = '22023';
      end if;
    end if;
  end if;

  if new.parent_id is not null then
    select c.ledger_id, c.type, c.parent_id
      into v_parent_ledger_id, v_parent_type, v_parent_parent_id
    from public.categories c
    where c.id = new.parent_id;

    if not found then
      raise exception 'Parent category not found.'
        using errcode = '23503';
    end if;

    if v_parent_ledger_id <> new.ledger_id then
      raise exception 'Parent category must belong to the same ledger.'
        using errcode = '22023';
    end if;

    if v_parent_type <> new.type then
      raise exception 'Parent category type must match child category type.'
        using errcode = '22023';
    end if;

    if v_parent_parent_id is not null then
      raise exception 'Categories support at most 2 levels (parent and child).'
        using errcode = '22023';
    end if;

    if tg_op = 'UPDATE' and exists (select 1 from public.categories c where c.parent_id = old.id) then
      raise exception 'Cannot assign a parent to a category that already has children.'
        using errcode = '22023';
    end if;
  end if;

  return new;
end;
$$;

create or replace function public.validate_transaction_write()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_ledger_base_currency text;
  v_wallet_ledger_id uuid;
  v_wallet_currency text;
  v_wallet_archived boolean;
  v_dest_ledger_id uuid;
  v_dest_currency text;
  v_dest_archived boolean;
  v_category_ledger_id uuid;
  v_category_type text;
  v_category_archived boolean;
begin
  if tg_op = 'UPDATE' then
    if new.ledger_id is distinct from old.ledger_id then
      raise exception 'Cannot move a transaction to another ledger.'
        using errcode = '22023';
    end if;

    if new.created_by is distinct from old.created_by then
      raise exception 'Cannot change transaction creator.'
        using errcode = '22023';
    end if;
  end if;

  new.incurred_at := coalesce(new.incurred_at, new.transacted_at);

  select l.base_currency_code
    into v_ledger_base_currency
  from public.ledgers l
  where l.id = new.ledger_id;

  if not found then
    raise exception 'Ledger not found.'
      using errcode = '23503';
  end if;

  -- Validate source wallet
  select w.ledger_id, w.currency_code, w.is_archived
    into v_wallet_ledger_id, v_wallet_currency, v_wallet_archived
  from public.wallets w
  where w.id = new.wallet_id;

  if not found then
    raise exception 'Source wallet not found.'
      using errcode = '23503';
  end if;

  if v_wallet_ledger_id <> new.ledger_id then
    raise exception 'Source wallet must belong to the same ledger.'
      using errcode = '22023';
  end if;

  if new.currency_code <> v_wallet_currency then
    raise exception 'Transaction currency_code (%) must match source wallet currency_code (%).',
      new.currency_code, v_wallet_currency
      using errcode = '22023';
  end if;

  if v_wallet_archived and (tg_op = 'INSERT' or new.wallet_id is distinct from old.wallet_id) then
    raise exception 'Cannot record a transaction using an archived source wallet.'
      using errcode = '22023';
  end if;

  -- Same-currency normalization against ledger base currency
  if new.currency_code = v_ledger_base_currency then
    if new.exchange_rate <> 1 then
      raise exception 'exchange_rate must be 1 when currency_code matches ledger base_currency_code.'
        using errcode = '22023';
    end if;

    if new.base_amount_minor <> new.amount_minor then
      raise exception 'base_amount_minor must equal amount_minor when currency_code matches ledger base_currency_code.'
        using errcode = '22023';
    end if;
  end if;

  -- Validate expense / income category
  if new.type in ('expense', 'income') then
    select c.ledger_id, c.type, c.is_archived
      into v_category_ledger_id, v_category_type, v_category_archived
    from public.categories c
    where c.id = new.category_id;

    if not found then
      raise exception 'Category not found.'
        using errcode = '23503';
    end if;

    if v_category_ledger_id <> new.ledger_id then
      raise exception 'Category must belong to the same ledger.'
        using errcode = '22023';
    end if;

    if v_category_type <> new.type then
      raise exception 'Category type (%) must match transaction type (%).',
        v_category_type, new.type
        using errcode = '22023';
    end if;

    if v_category_archived and (tg_op = 'INSERT' or new.category_id is distinct from old.category_id) then
      raise exception 'Cannot record a transaction using an archived category.'
        using errcode = '22023';
    end if;
  end if;

  -- Validate transfer destination wallet
  if new.type = 'transfer' then
    select w.ledger_id, w.currency_code, w.is_archived
      into v_dest_ledger_id, v_dest_currency, v_dest_archived
    from public.wallets w
    where w.id = new.destination_wallet_id;

    if not found then
      raise exception 'Destination wallet not found.'
        using errcode = '23503';
    end if;

    if v_dest_ledger_id <> new.ledger_id then
      raise exception 'Destination wallet must belong to the same ledger.'
        using errcode = '22023';
    end if;

    if new.destination_currency_code <> v_dest_currency then
      raise exception 'destination_currency_code (%) must match destination wallet currency_code (%).',
        new.destination_currency_code, v_dest_currency
        using errcode = '22023';
    end if;

    if v_dest_archived and (tg_op = 'INSERT' or new.destination_wallet_id is distinct from old.destination_wallet_id) then
      raise exception 'Cannot transfer to an archived destination wallet.'
        using errcode = '22023';
    end if;

    if new.currency_code = new.destination_currency_code
       and new.destination_amount_minor <> new.amount_minor then
      raise exception 'destination_amount_minor must equal amount_minor for same-currency transfers.'
        using errcode = '22023';
    end if;
  end if;

  return new;
end;
$$;

create or replace function public.sync_wallet_balances_on_transaction()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_wallet_ids uuid[];
begin
  -- Collect distinct affected wallet IDs and lock in deterministic ascending order
  -- to prevent deadlocks on concurrent opposing transfers (A->B and B->A).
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
    if old.type = 'expense' then
      update public.wallets
      set current_balance_minor = current_balance_minor + old.amount_minor
      where id = old.wallet_id;
    elsif old.type = 'income' then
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
    if new.type = 'expense' then
      update public.wallets
      set current_balance_minor = current_balance_minor - new.amount_minor
      where id = new.wallet_id;
    elsif new.type = 'income' then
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

-- Attach triggers
create trigger ledgers_set_updated_at
  before update on public.ledgers
  for each row execute function public.set_updated_at();

create trigger wallets_set_updated_at
  before update on public.wallets
  for each row execute function public.set_updated_at();

create trigger wallets_handle_write
  before insert or update on public.wallets
  for each row execute function public.handle_wallet_write();

create trigger categories_set_updated_at
  before update on public.categories
  for each row execute function public.set_updated_at();

create trigger categories_validate_write
  before insert or update on public.categories
  for each row execute function public.validate_category_write();

create trigger transactions_set_updated_at
  before update on public.transactions
  for each row execute function public.set_updated_at();

create trigger transactions_validate_write
  before insert or update on public.transactions
  for each row execute function public.validate_transaction_write();

create trigger transactions_sync_wallet_balances
  after insert or update or delete on public.transactions
  for each row execute function public.sync_wallet_balances_on_transaction();

-- -----------------------------------------------------------------------------
-- 4. Row Level Security & table privileges
-- -----------------------------------------------------------------------------

alter table public.ledgers enable row level security;
alter table public.wallets enable row level security;
alter table public.categories enable row level security;
alter table public.transactions enable row level security;

revoke all on table public.ledgers from anon;
revoke all on table public.wallets from anon;
revoke all on table public.categories from anon;
revoke all on table public.transactions from anon;

grant select, insert, update, delete on table public.ledgers to authenticated;
grant select, insert, update, delete on table public.wallets to authenticated;
grant select, insert, update, delete on table public.categories to authenticated;
grant select, insert, update, delete on table public.transactions to authenticated;

-- ledgers policies
create policy ledgers_select_own on public.ledgers
  for select
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'));

create policy ledgers_insert_own on public.ledgers
  for insert
  to authenticated
  with check (owner_id = (select auth.jwt() ->> 'sub'));

create policy ledgers_update_own on public.ledgers
  for update
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'))
  with check (owner_id = (select auth.jwt() ->> 'sub'));

create policy ledgers_delete_own on public.ledgers
  for delete
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'));

-- wallets policies
create policy wallets_select_own on public.wallets
  for select
  to authenticated
  using (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

create policy wallets_insert_own on public.wallets
  for insert
  to authenticated
  with check (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

create policy wallets_update_own on public.wallets
  for update
  to authenticated
  using (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  )
  with check (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

create policy wallets_delete_own on public.wallets
  for delete
  to authenticated
  using (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

-- categories policies
create policy categories_select_own on public.categories
  for select
  to authenticated
  using (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

create policy categories_insert_own on public.categories
  for insert
  to authenticated
  with check (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

create policy categories_update_own on public.categories
  for update
  to authenticated
  using (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  )
  with check (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

create policy categories_delete_own on public.categories
  for delete
  to authenticated
  using (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

-- transactions policies
create policy transactions_select_own on public.transactions
  for select
  to authenticated
  using (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

create policy transactions_insert_own on public.transactions
  for insert
  to authenticated
  with check (
    created_by = (select auth.jwt() ->> 'sub')
    and exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

create policy transactions_update_own on public.transactions
  for update
  to authenticated
  using (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  )
  with check (
    created_by = (select auth.jwt() ->> 'sub')
    and exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

create policy transactions_delete_own on public.transactions
  for delete
  to authenticated
  using (
    exists (
      select 1
      from public.ledgers l
      where l.id = ledger_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

-- -----------------------------------------------------------------------------
-- 5. RPC functions (SECURITY INVOKER with empty search_path)
-- -----------------------------------------------------------------------------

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

  -- Prevent duplicate default ledgers if multiple tabs call bootstrap concurrently.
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

  -- Starter wallets
  insert into public.wallets (ledger_id, name, type, currency_code, opening_balance_minor, icon, sort_order)
  values
    (v_ledger_id, 'Tiền mặt', 'cash', v_currency, 0, 'banknote', 1),
    (v_ledger_id, 'Tài khoản ngân hàng', 'bank', v_currency, 0, 'landmark', 2);

  -- Starter expense & income categories
  insert into public.categories (ledger_id, name, type, icon, sort_order, is_system)
  values
    (v_ledger_id, 'Ăn uống', 'expense', 'utensils', 1, true),
    (v_ledger_id, 'Đi chợ / Nhu yếu phẩm', 'expense', 'shopping-basket', 2, true),
    (v_ledger_id, 'Nhà ở & Hóa đơn', 'expense', 'house', 3, true),
    (v_ledger_id, 'Di chuyển', 'expense', 'car', 4, true),
    (v_ledger_id, 'Mua sắm', 'expense', 'shopping-bag', 5, true),
    (v_ledger_id, 'Sức khỏe', 'expense', 'heart-pulse', 6, true),
    (v_ledger_id, 'Học tập / Phát triển', 'expense', 'graduation-cap', 7, true),
    (v_ledger_id, 'Giải trí', 'expense', 'gamepad-2', 8, true),
    (v_ledger_id, 'Quà tặng / Hiếu hỉ', 'expense', 'gift', 9, true),
    (v_ledger_id, 'Khác', 'expense', 'ellipsis', 10, true),
    (v_ledger_id, 'Lương', 'income', 'briefcase', 1, true),
    (v_ledger_id, 'Thưởng', 'income', 'trophy', 2, true),
    (v_ledger_id, 'Kinh doanh / Làm thêm', 'income', 'wallet', 3, true),
    (v_ledger_id, 'Khác', 'income', 'ellipsis', 4, true);

  return v_ledger_id;
end;
$$;

create or replace function public.get_ledger_summary(
  p_ledger_id uuid,
  p_start_at timestamptz,
  p_end_at timestamptz,
  p_date_basis text default 'incurred_at'
)
returns table (
  total_income_base_minor bigint,
  total_expense_base_minor bigint,
  net_base_minor bigint,
  transaction_count bigint
)
language plpgsql
stable
security invoker
set search_path = ''
as $$
begin
  if p_date_basis not in ('incurred_at', 'transacted_at') then
    raise exception 'p_date_basis must be either ''incurred_at'' or ''transacted_at''.'
      using errcode = '22023';
  end if;

  if p_start_at >= p_end_at then
    raise exception 'p_start_at must be earlier than p_end_at.'
      using errcode = '22023';
  end if;

  if p_date_basis = 'incurred_at' then
    return query
    select
      coalesce(sum(case when t.type = 'income' then t.base_amount_minor else 0 end), 0)::bigint,
      coalesce(sum(case when t.type = 'expense' then t.base_amount_minor else 0 end), 0)::bigint,
      coalesce(
        sum(
          case
            when t.type = 'income' then t.base_amount_minor
            when t.type = 'expense' then -t.base_amount_minor
            else 0
          end
        ),
        0
      )::bigint,
      count(*)::bigint
    from public.transactions t
    where t.ledger_id = p_ledger_id
      and t.type in ('income', 'expense')
      and t.incurred_at >= p_start_at
      and t.incurred_at < p_end_at;
  else
    return query
    select
      coalesce(sum(case when t.type = 'income' then t.base_amount_minor else 0 end), 0)::bigint,
      coalesce(sum(case when t.type = 'expense' then t.base_amount_minor else 0 end), 0)::bigint,
      coalesce(
        sum(
          case
            when t.type = 'income' then t.base_amount_minor
            when t.type = 'expense' then -t.base_amount_minor
            else 0
          end
        ),
        0
      )::bigint,
      count(*)::bigint
    from public.transactions t
    where t.ledger_id = p_ledger_id
      and t.type in ('income', 'expense')
      and t.transacted_at >= p_start_at
      and t.transacted_at < p_end_at;
  end if;
end;
$$;

create or replace function public.get_category_breakdown(
  p_ledger_id uuid,
  p_start_at timestamptz,
  p_end_at timestamptz,
  p_type text default 'expense',
  p_date_basis text default 'incurred_at'
)
returns table (
  category_id uuid,
  category_name text,
  parent_id uuid,
  icon text,
  color text,
  total_base_minor bigint,
  transaction_count bigint
)
language plpgsql
stable
security invoker
set search_path = ''
as $$
begin
  if p_type not in ('expense', 'income') then
    raise exception 'p_type must be either ''expense'' or ''income''.'
      using errcode = '22023';
  end if;

  if p_date_basis not in ('incurred_at', 'transacted_at') then
    raise exception 'p_date_basis must be either ''incurred_at'' or ''transacted_at''.'
      using errcode = '22023';
  end if;

  if p_start_at >= p_end_at then
    raise exception 'p_start_at must be earlier than p_end_at.'
      using errcode = '22023';
  end if;

  if p_date_basis = 'incurred_at' then
    return query
    select
      c.id,
      c.name,
      c.parent_id,
      c.icon,
      c.color,
      coalesce(sum(t.base_amount_minor), 0)::bigint as total_base_minor,
      count(t.id)::bigint as transaction_count
    from public.transactions t
    inner join public.categories c on c.id = t.category_id
    where t.ledger_id = p_ledger_id
      and t.type = p_type
      and t.incurred_at >= p_start_at
      and t.incurred_at < p_end_at
    group by c.id, c.name, c.parent_id, c.icon, c.color
    order by total_base_minor desc, c.name asc;
  else
    return query
    select
      c.id,
      c.name,
      c.parent_id,
      c.icon,
      c.color,
      coalesce(sum(t.base_amount_minor), 0)::bigint as total_base_minor,
      count(t.id)::bigint as transaction_count
    from public.transactions t
    inner join public.categories c on c.id = t.category_id
    where t.ledger_id = p_ledger_id
      and t.type = p_type
      and t.transacted_at >= p_start_at
      and t.transacted_at < p_end_at
    group by c.id, c.name, c.parent_id, c.icon, c.color
    order by total_base_minor desc, c.name asc;
  end if;
end;
$$;

-- Restrict function execution privileges
revoke execute on function public.set_updated_at() from public, anon;
revoke execute on function public.handle_wallet_write() from public, anon;
revoke execute on function public.validate_category_write() from public, anon;
revoke execute on function public.validate_transaction_write() from public, anon;
revoke execute on function public.sync_wallet_balances_on_transaction() from public, anon;

revoke execute on function public.bootstrap_personal_ledger(text, text) from public, anon;
revoke execute on function public.get_ledger_summary(uuid, timestamptz, timestamptz, text) from public, anon;
revoke execute on function public.get_category_breakdown(uuid, timestamptz, timestamptz, text, text) from public, anon;

grant execute on function public.bootstrap_personal_ledger(text, text) to authenticated;
grant execute on function public.get_ledger_summary(uuid, timestamptz, timestamptz, text) to authenticated;
grant execute on function public.get_category_breakdown(uuid, timestamptz, timestamptz, text, text) to authenticated;
