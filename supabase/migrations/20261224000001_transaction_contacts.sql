-- =============================================================================
-- Moneta: Tag people (contacts) on expense/income transactions
-- =============================================================================
-- Scope:
--   - Adds owner-scoped join table `public.transaction_contacts` linking
--     `expense` and `income` transactions to one or more `public.contacts`.
--   - Purely informational: does not create debts or affect wallet balances.
--   - Provides atomic SECURITY INVOKER RPC `set_transaction_contacts`.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Join table: public.transaction_contacts
-- -----------------------------------------------------------------------------

create table if not exists public.transaction_contacts (
  transaction_id uuid not null references public.transactions(id) on delete cascade,
  contact_id uuid not null references public.contacts(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (transaction_id, contact_id)
);

create index if not exists transaction_contacts_contact_id_idx
  on public.transaction_contacts (contact_id);

-- -----------------------------------------------------------------------------
-- 2. Validation trigger
-- -----------------------------------------------------------------------------

create or replace function public.validate_transaction_contact_write()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_tx_type text;
  v_ledger_owner_id text;
  v_contact_owner_id text;
begin
  select t.type, l.owner_id
    into v_tx_type, v_ledger_owner_id
  from public.transactions t
  join public.ledgers l on l.id = t.ledger_id
  where t.id = new.transaction_id;

  if not found then
    raise exception 'Transaction not found.'
      using errcode = '23503';
  end if;

  if v_tx_type not in ('expense', 'income') then
    raise exception 'Only expense and income transactions can be tagged with contacts.'
      using errcode = '22023';
  end if;

  select c.owner_id
    into v_contact_owner_id
  from public.contacts c
  where c.id = new.contact_id;

  if not found then
    raise exception 'Contact not found.'
      using errcode = '23503';
  end if;

  if v_contact_owner_id <> v_ledger_owner_id then
    raise exception 'Contact must belong to the same owner as the transaction ledger.'
      using errcode = '22023';
  end if;

  return new;
end;
$$;

drop trigger if exists transaction_contacts_validate_write on public.transaction_contacts;
create trigger transaction_contacts_validate_write
  before insert or update on public.transaction_contacts
  for each row execute function public.validate_transaction_contact_write();

-- -----------------------------------------------------------------------------
-- 3. Row Level Security & privileges
-- -----------------------------------------------------------------------------

alter table public.transaction_contacts enable row level security;

revoke all on table public.transaction_contacts from anon;
grant select, insert, delete on table public.transaction_contacts to authenticated;

drop policy if exists transaction_contacts_select_own on public.transaction_contacts;
create policy transaction_contacts_select_own on public.transaction_contacts
  for select
  to authenticated
  using (
    exists (
      select 1
      from public.transactions t
      join public.ledgers l on l.id = t.ledger_id
      where t.id = transaction_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

drop policy if exists transaction_contacts_insert_own on public.transaction_contacts;
create policy transaction_contacts_insert_own on public.transaction_contacts
  for insert
  to authenticated
  with check (
    exists (
      select 1
      from public.transactions t
      join public.ledgers l on l.id = t.ledger_id
      where t.id = transaction_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
    and exists (
      select 1
      from public.contacts c
      where c.id = contact_id
        and c.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

drop policy if exists transaction_contacts_delete_own on public.transaction_contacts;
create policy transaction_contacts_delete_own on public.transaction_contacts
  for delete
  to authenticated
  using (
    exists (
      select 1
      from public.transactions t
      join public.ledgers l on l.id = t.ledger_id
      where t.id = transaction_id
        and l.owner_id = (select auth.jwt() ->> 'sub')
    )
  );

-- -----------------------------------------------------------------------------
-- 4. Atomic RPC: set_transaction_contacts
-- -----------------------------------------------------------------------------

create or replace function public.set_transaction_contacts(
  p_transaction_id uuid,
  p_contact_ids uuid[] default array[]::uuid[]
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_tx_type text;
  v_distinct_ids uuid[];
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

  select coalesce(array_agg(distinct cid), array[]::uuid[])
    into v_distinct_ids
  from unnest(coalesce(p_contact_ids, array[]::uuid[])) as cid
  where cid is not null;

  if array_length(v_distinct_ids, 1) > 0 and v_tx_type not in ('expense', 'income') then
    raise exception 'Only expense and income transactions can be tagged with contacts.'
      using errcode = '22023';
  end if;

  delete from public.transaction_contacts tc
  where tc.transaction_id = p_transaction_id
    and not (tc.contact_id = any(v_distinct_ids));

  if array_length(v_distinct_ids, 1) > 0 then
    insert into public.transaction_contacts (transaction_id, contact_id)
    select p_transaction_id, cid
    from unnest(v_distinct_ids) as cid
    on conflict (transaction_id, contact_id) do nothing;
  end if;
end;
$$;

revoke execute on function public.validate_transaction_contact_write() from public, anon;
revoke execute on function public.set_transaction_contacts(uuid, uuid[]) from public, anon;
grant execute on function public.set_transaction_contacts(uuid, uuid[]) to authenticated;
