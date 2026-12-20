-- =============================================================================
-- Moneta: Delete Ledger RPC & Last-Ledger Protection Trigger
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Trigger function: prevent deleting the owner's last remaining ledger
-- -----------------------------------------------------------------------------

create or replace function public.validate_ledger_delete()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  perform pg_advisory_xact_lock(hashtext('delete_ledger:' || old.owner_id));

  if not exists (
    select 1
    from public.ledgers l
    where l.owner_id = old.owner_id
      and l.id <> old.id
  ) then
    raise exception 'Cannot delete the last remaining ledger.'
      using errcode = '22023';
  end if;

  return old;
end;
$$;

drop trigger if exists ledgers_validate_delete on public.ledgers;

create trigger ledgers_validate_delete
  before delete on public.ledgers
  for each row execute function public.validate_ledger_delete();

-- -----------------------------------------------------------------------------
-- 2. RPC: delete a ledger and its dependent rows in FK-safe order
-- -----------------------------------------------------------------------------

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

  -- Delete dependent rows in FK-safe order to satisfy ON DELETE RESTRICT constraints.
  delete from public.transactions
  where ledger_id = p_ledger_id;

  delete from public.categories
  where ledger_id = p_ledger_id
    and parent_id is not null;

  delete from public.categories
  where ledger_id = p_ledger_id;

  delete from public.wallets
  where ledger_id = p_ledger_id;

  delete from public.ledgers
  where id = p_ledger_id
    and owner_id = v_user_id;
end;
$$;

-- -----------------------------------------------------------------------------
-- 3. Restrict function execution privileges
-- -----------------------------------------------------------------------------

revoke execute on function public.validate_ledger_delete() from public, anon;
revoke execute on function public.delete_ledger(uuid) from public, anon;

grant execute on function public.delete_ledger(uuid) to authenticated;
