-- =============================================================================
-- Protect default "Khác" (Other) system categories from deletion
-- =============================================================================
-- Repurposes `categories.is_system` to mark only the protected fallback
-- categories ("Khác" for expense and income) so that:
--   - All other starter categories can be freely edited and deleted when unused
--   - Protected system categories ("Khác") cannot be deleted directly by users
--   - Deleting an entire ledger via `delete_ledger` still removes its categories
--   - Clients cannot flip `is_system` on UPDATE
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Backfill existing categories so only root "Khác" categories stay is_system
-- -----------------------------------------------------------------------------

update public.categories
set is_system = (
  parent_id is null
  and (icon = 'ellipsis' or lower(trim(name)) = 'khác')
)
where is_system;

-- -----------------------------------------------------------------------------
-- 2. Harden category write & delete triggers
-- -----------------------------------------------------------------------------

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

    if new.is_system is distinct from old.is_system then
      raise exception 'Cannot change is_system flag of a category.'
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

create or replace function public.validate_category_delete()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if old.is_system
     and coalesce(current_setting('moneta.allow_system_category_delete', true), '') <> 'true' then
    raise exception 'Cannot delete a protected system category.'
      using errcode = '22023';
  end if;

  return old;
end;
$$;

drop trigger if exists categories_validate_delete on public.categories;
create trigger categories_validate_delete
  before delete on public.categories
  for each row execute function public.validate_category_delete();

-- -----------------------------------------------------------------------------
-- 3. Update ledger RPCs: only "Khác" categories are marked is_system = true,
--    and delete_ledger sets the transaction-local flag before deleting rows.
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
    (v_ledger_id, 'Lương', 'income', 'briefcase', 1, false),
    (v_ledger_id, 'Thưởng', 'income', 'trophy', 2, false),
    (v_ledger_id, 'Kinh doanh / Làm thêm', 'income', 'wallet', 3, false),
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
    (v_ledger_id, 'Lương', 'income', 'briefcase', 1, false),
    (v_ledger_id, 'Thưởng', 'income', 'trophy', 2, false),
    (v_ledger_id, 'Kinh doanh / Làm thêm', 'income', 'wallet', 3, false),
    (v_ledger_id, 'Khác', 'income', 'ellipsis', 4, true);

  return v_ledger_id;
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

  -- Allow deleting protected system categories belonging to the ledger being removed.
  perform set_config('moneta.allow_system_category_delete', 'true', true);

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
