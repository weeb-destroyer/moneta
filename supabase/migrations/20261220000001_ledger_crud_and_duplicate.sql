-- =============================================================================
-- Moneta: Ledger Create, Edit Validation, and Duplicate RPCs
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Trigger function: protect immutable ledger fields
-- -----------------------------------------------------------------------------

create or replace function public.validate_ledger_update()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.owner_id is distinct from old.owner_id then
    raise exception 'Cannot change ledger owner.'
      using errcode = '22023';
  end if;

  new.name := trim(new.name);
  new.base_currency_code := upper(trim(new.base_currency_code));

  if new.base_currency_code is distinct from old.base_currency_code then
    if exists (
      select 1
      from public.transactions t
      where t.ledger_id = old.id
    ) then
      raise exception 'Cannot change base_currency_code of a ledger that already has transactions.'
        using errcode = '22023';
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists ledgers_validate_update on public.ledgers;

create trigger ledgers_validate_update
  before update on public.ledgers
  for each row execute function public.validate_ledger_update();

-- -----------------------------------------------------------------------------
-- 2. RPC: create a new ledger with starter wallets and categories
-- -----------------------------------------------------------------------------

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

-- -----------------------------------------------------------------------------
-- 3. RPC: duplicate an existing ledger (active wallets at 0 & category tree)
-- -----------------------------------------------------------------------------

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

  -- Copy active wallets with opening_balance_minor = 0 (trigger sets current_balance_minor = 0)
  insert into public.wallets (
    ledger_id,
    name,
    type,
    currency_code,
    opening_balance_minor,
    icon,
    color,
    sort_order
  )
  select
    v_new_ledger_id,
    w.name,
    w.type,
    w.currency_code,
    0,
    w.icon,
    w.color,
    w.sort_order
  from public.wallets w
  where w.ledger_id = p_source_ledger_id
    and not w.is_archived
  order by w.sort_order asc, w.created_at asc, w.id asc;

  -- Copy active categories preserving 2-level hierarchy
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

-- -----------------------------------------------------------------------------
-- 4. Restrict function execution privileges
-- -----------------------------------------------------------------------------

revoke execute on function public.validate_ledger_update() from public, anon;
revoke execute on function public.create_ledger(text, text) from public, anon;
revoke execute on function public.duplicate_ledger(uuid, text, text) from public, anon;

grant execute on function public.create_ledger(text, text) to authenticated;
grant execute on function public.duplicate_ledger(uuid, text, text) to authenticated;
