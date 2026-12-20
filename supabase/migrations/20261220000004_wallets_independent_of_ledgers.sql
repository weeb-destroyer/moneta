-- =============================================================================
-- Moneta: Decouple wallets from ledgers (wallets belong directly to owner_id)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Migrate public.wallets ownership from ledger_id to owner_id
-- -----------------------------------------------------------------------------

alter table public.wallets
  add column if not exists owner_id text;

update public.wallets w
set owner_id = l.owner_id
from public.ledgers l
where l.id = w.ledger_id
  and w.owner_id is null;

alter table public.wallets
  alter column owner_id set default (auth.jwt() ->> 'sub'),
  alter column owner_id set not null;

alter table public.wallets
  drop constraint if exists wallets_owner_id_not_empty;

alter table public.wallets
  add constraint wallets_owner_id_not_empty
  check (char_length(trim(owner_id)) > 0);

-- Drop ledger-scoped RLS policies and indexes before dropping ledger_id
drop policy if exists wallets_select_own on public.wallets;
drop policy if exists wallets_insert_own on public.wallets;
drop policy if exists wallets_update_own on public.wallets;
drop policy if exists wallets_delete_own on public.wallets;

drop index if exists public.wallets_ledger_id_sort_idx;
drop index if exists public.wallets_ledger_active_idx;

alter table public.wallets
  drop column if exists ledger_id;

-- Recreate owner-scoped indexes
create index if not exists wallets_owner_id_sort_idx
  on public.wallets (owner_id, sort_order, created_at);

create index if not exists wallets_owner_active_idx
  on public.wallets (owner_id, sort_order)
  where (not is_archived);

-- Recreate owner-scoped RLS policies
create policy wallets_select_own on public.wallets
  for select
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'));

create policy wallets_insert_own on public.wallets
  for insert
  to authenticated
  with check (owner_id = (select auth.jwt() ->> 'sub'));

create policy wallets_update_own on public.wallets
  for update
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'))
  with check (owner_id = (select auth.jwt() ->> 'sub'));

create policy wallets_delete_own on public.wallets
  for delete
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'));

-- -----------------------------------------------------------------------------
-- 2. Update triggers: handle_wallet_write & validate_transaction_write
-- -----------------------------------------------------------------------------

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

  if new.owner_id is distinct from old.owner_id then
    raise exception 'Cannot change wallet owner.'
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

create or replace function public.validate_transaction_write()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_ledger_owner_id text;
  v_ledger_base_currency text;
  v_wallet_owner_id text;
  v_wallet_currency text;
  v_wallet_archived boolean;
  v_dest_owner_id text;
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

  select l.owner_id, l.base_currency_code
    into v_ledger_owner_id, v_ledger_base_currency
  from public.ledgers l
  where l.id = new.ledger_id;

  if not found then
    raise exception 'Ledger not found.'
      using errcode = '23503';
  end if;

  -- Validate source wallet belongs to the same owner
  select w.owner_id, w.currency_code, w.is_archived
    into v_wallet_owner_id, v_wallet_currency, v_wallet_archived
  from public.wallets w
  where w.id = new.wallet_id;

  if not found then
    raise exception 'Source wallet not found.'
      using errcode = '23503';
  end if;

  if v_wallet_owner_id <> v_ledger_owner_id then
    raise exception 'Source wallet must belong to the same owner.'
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

  -- Validate transfer destination wallet belongs to the same owner
  if new.type = 'transfer' then
    select w.owner_id, w.currency_code, w.is_archived
      into v_dest_owner_id, v_dest_currency, v_dest_archived
    from public.wallets w
    where w.id = new.destination_wallet_id;

    if not found then
      raise exception 'Destination wallet not found.'
        using errcode = '23503';
    end if;

    if v_dest_owner_id <> v_ledger_owner_id then
      raise exception 'Destination wallet must belong to the same owner.'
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

-- -----------------------------------------------------------------------------
-- 3. Update ledger RPCs so ledgers no longer own, duplicate, or delete wallets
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

  -- Seed starter user wallets only when the user has none yet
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

  -- Starter expense & income categories (wallets are user-level and shared across ledgers)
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

create or replace function public.duplicate_ledger(
  p_source_ledger_id uuid,
  p_name text,
  p_base_currency_code text default null
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_source_base_currency text;
  v_new_ledger_id uuid;
  v_name text := trim(coalesce(p_name, ''));
  v_currency text;
  v_root record;
  v_new_parent_id uuid;
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  if p_source_ledger_id is null then
    raise exception 'Source ledger ID is required.'
      using errcode = '22023';
  end if;

  select l.base_currency_code
    into v_source_base_currency
  from public.ledgers l
  where l.id = p_source_ledger_id
    and l.owner_id = v_user_id;

  if not found then
    raise exception 'Source ledger not found.'
      using errcode = 'P0002';
  end if;

  if char_length(v_name) not between 1 and 100 then
    raise exception 'Ledger name must be between 1 and 100 characters.'
      using errcode = '22023';
  end if;

  v_currency := upper(coalesce(nullif(trim(coalesce(p_base_currency_code, '')), ''), v_source_base_currency));

  if v_currency !~ '^[A-Z]{3}$' then
    raise exception 'base_currency_code must be a 3-letter ISO 4217 code.'
      using errcode = '22023';
  end if;

  insert into public.ledgers (owner_id, name, base_currency_code)
  values (v_user_id, v_name, v_currency)
  returning id into v_new_ledger_id;

  -- Copy active categories preserving 2-level hierarchy (wallets are shared across ledgers)
  for v_root in
    select
      c.id,
      c.name,
      c.type,
      c.icon,
      c.color,
      c.sort_order,
      c.is_system
    from public.categories c
    where c.ledger_id = p_source_ledger_id
      and c.parent_id is null
      and not c.is_archived
    order by c.sort_order asc, c.created_at asc, c.id asc
  loop
    insert into public.categories (
      ledger_id,
      parent_id,
      name,
      type,
      icon,
      color,
      sort_order,
      is_system
    )
    values (
      v_new_ledger_id,
      null,
      v_root.name,
      v_root.type,
      v_root.icon,
      v_root.color,
      v_root.sort_order,
      v_root.is_system
    )
    returning id into v_new_parent_id;

    insert into public.categories (
      ledger_id,
      parent_id,
      name,
      type,
      icon,
      color,
      sort_order,
      is_system
    )
    select
      v_new_ledger_id,
      v_new_parent_id,
      child.name,
      child.type,
      child.icon,
      child.color,
      child.sort_order,
      child.is_system
    from public.categories child
    where child.ledger_id = p_source_ledger_id
      and child.parent_id = v_root.id
      and not child.is_archived
    order by child.sort_order asc, child.created_at asc, child.id asc;
  end loop;

  return v_new_ledger_id;
end;
$$;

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

  -- Delete dependent rows in FK-safe order; deleting transactions reverses their wallet balance impact.
  -- Wallets are user-owned and are NOT deleted when a ledger is deleted.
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
