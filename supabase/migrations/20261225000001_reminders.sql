-- =============================================================================
-- Moneta: Event Reminders (Approach A — Standalone `public.reminders` table)
-- =============================================================================
-- Scope:
--   - Adds owner-scoped `public.reminders` table optionally linked 1-to-1 to
--     an `expense` transaction (`ON DELETE CASCADE`).
--   - Enforces ownership via RLS using `(select auth.jwt() ->> 'sub')`.
--   - Automatically deletes a linked reminder if its source transaction type
--     changes away from `expense`.
--   - Provides atomic SECURITY INVOKER RPC `set_transaction_reminder` for
--     upserting or clearing an expense transaction's reminder.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Table: public.reminders
-- -----------------------------------------------------------------------------

create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  owner_id text not null default (auth.jwt() ->> 'sub'),
  transaction_id uuid unique references public.transactions(id) on delete cascade,
  title text not null,
  remind_at timestamptz not null,
  status text not null default 'pending',
  completed_at timestamptz,
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  constraint reminders_owner_id_not_blank check (char_length(trim(owner_id)) > 0),
  constraint reminders_title_length check (char_length(trim(title)) between 1 and 200),
  constraint reminders_status_valid check (status in ('pending', 'completed'))
);

create index if not exists reminders_owner_status_remind_at_idx
  on public.reminders (owner_id, status, remind_at);

-- -----------------------------------------------------------------------------
-- 2. Validation and lifecycle triggers
-- -----------------------------------------------------------------------------

create or replace function public.validate_reminder_write()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_tx_type text;
  v_ledger_owner_id text;
begin
  if tg_op = 'UPDATE' then
    if new.owner_id is distinct from old.owner_id then
      raise exception 'Cannot change reminder owner.'
        using errcode = '22023';
    end if;

    if new.transaction_id is distinct from old.transaction_id then
      raise exception 'Cannot change reminder transaction_id.'
        using errcode = '22023';
    end if;
  end if;

  new.title := trim(new.title);
  if new.note is not null then
    new.note := nullif(trim(new.note), '');
  end if;

  if new.transaction_id is not null then
    select t.type, l.owner_id
      into v_tx_type, v_ledger_owner_id
    from public.transactions t
    join public.ledgers l on l.id = t.ledger_id
    where t.id = new.transaction_id;

    if not found then
      raise exception 'Transaction not found.'
        using errcode = '23503';
    end if;

    if v_ledger_owner_id <> new.owner_id then
      raise exception 'Transaction must belong to the same owner as the reminder.'
        using errcode = '22023';
    end if;

    if v_tx_type <> 'expense' then
      raise exception 'Only expense transactions can have a reminder.'
        using errcode = '22023';
    end if;
  end if;

  if new.status = 'completed' then
    if new.completed_at is null then
      new.completed_at := now();
    end if;
  else
    new.completed_at := null;
  end if;

  return new;
end;
$$;

drop trigger if exists reminders_validate_write on public.reminders;
create trigger reminders_validate_write
  before insert or update on public.reminders
  for each row execute function public.validate_reminder_write();

drop trigger if exists reminders_set_updated_at on public.reminders;
create trigger reminders_set_updated_at
  before update on public.reminders
  for each row execute function public.set_updated_at();

create or replace function public.cleanup_reminder_on_transaction_type_change()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if old.type = 'expense' and new.type <> 'expense' then
    delete from public.reminders
    where transaction_id = new.id;
  end if;
  return new;
end;
$$;

drop trigger if exists transactions_cleanup_reminder_on_type_change on public.transactions;
create trigger transactions_cleanup_reminder_on_type_change
  after update of type on public.transactions
  for each row execute function public.cleanup_reminder_on_transaction_type_change();

-- -----------------------------------------------------------------------------
-- 3. Row Level Security & privileges
-- -----------------------------------------------------------------------------

alter table public.reminders enable row level security;

revoke all on table public.reminders from anon;
grant select, insert, update, delete on table public.reminders to authenticated;

drop policy if exists reminders_select_own on public.reminders;
create policy reminders_select_own on public.reminders
  for select
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'));

drop policy if exists reminders_insert_own on public.reminders;
create policy reminders_insert_own on public.reminders
  for insert
  to authenticated
  with check (owner_id = (select auth.jwt() ->> 'sub'));

drop policy if exists reminders_update_own on public.reminders;
create policy reminders_update_own on public.reminders
  for update
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'))
  with check (owner_id = (select auth.jwt() ->> 'sub'));

drop policy if exists reminders_delete_own on public.reminders;
create policy reminders_delete_own on public.reminders
  for delete
  to authenticated
  using (owner_id = (select auth.jwt() ->> 'sub'));

-- -----------------------------------------------------------------------------
-- 4. Atomic RPC: set_transaction_reminder
-- -----------------------------------------------------------------------------

create or replace function public.set_transaction_reminder(
  p_transaction_id uuid,
  p_title text default null,
  p_remind_at timestamptz default null,
  p_note text default null
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_tx_type text;
  v_trimmed_title text;
begin
  if v_user_id is null or char_length(trim(v_user_id)) = 0 then
    raise exception 'Authentication required.'
      using errcode = '42501';
  end if;

  if p_transaction_id is null then
    raise exception 'Transaction ID is required.'
      using errcode = '22023';
  end if;

  select t.type
    into v_tx_type
  from public.transactions t
  join public.ledgers l on l.id = t.ledger_id
  where t.id = p_transaction_id
    and l.owner_id = v_user_id
  for update of t;

  if not found then
    raise exception 'Transaction not found.'
      using errcode = 'P0002';
  end if;

  if p_remind_at is null then
    delete from public.reminders
    where transaction_id = p_transaction_id
      and owner_id = v_user_id;
    return;
  end if;

  if v_tx_type <> 'expense' then
    raise exception 'Only expense transactions can have a reminder.'
      using errcode = '22023';
  end if;

  v_trimmed_title := trim(coalesce(p_title, ''));
  if char_length(v_trimmed_title) = 0 then
    raise exception 'Reminder title is required.'
      using errcode = '22023';
  end if;

  insert into public.reminders (owner_id, transaction_id, title, remind_at, note)
  values (v_user_id, p_transaction_id, v_trimmed_title, p_remind_at, nullif(trim(coalesce(p_note, '')), ''))
  on conflict (transaction_id) do update
  set
    title = excluded.title,
    remind_at = excluded.remind_at,
    note = excluded.note,
    status = case
      when public.reminders.remind_at is distinct from excluded.remind_at then 'pending'
      else public.reminders.status
    end,
    updated_at = now();
end;
$$;

revoke execute on function public.validate_reminder_write() from public, anon;
revoke execute on function public.cleanup_reminder_on_transaction_type_change() from public, anon;
revoke execute on function public.set_transaction_reminder(uuid, text, timestamptz, text) from public, anon;
grant execute on function public.set_transaction_reminder(uuid, text, timestamptz, text) to authenticated;
