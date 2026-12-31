-- =============================================================================
-- Moneta: Bulk CSV transaction import RPC
-- =============================================================================
-- Scope:
--   - Provides atomic SECURITY INVOKER RPC `public.import_transactions(p_rows jsonb)`
--     for inserting batches of expense/income transactions (with optional tagged
--     contacts in `public.transaction_contacts`).
--   - Runs under caller RLS (`SECURITY INVOKER`, `SET search_path = ''`) so all
--     ownership, archived-entity, currency, and balance-sync triggers execute
--     identically to single-transaction writes.
-- =============================================================================

create or replace function public.import_transactions(p_rows jsonb)
returns integer
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_row jsonb;
  v_row_count integer;
  v_inserted_count integer := 0;
  v_transaction_id uuid;
  v_ledger_id uuid;
  v_type text;
  v_transacted_at timestamptz;
  v_incurred_at timestamptz;
  v_wallet_id uuid;
  v_amount_minor bigint;
  v_currency_code text;
  v_base_amount_minor bigint;
  v_category_id uuid;
  v_description text;
  v_note text;
  v_contact_id text;
begin
  if p_rows is null or jsonb_typeof(p_rows) <> 'array' then
    raise exception 'p_rows must be a JSON array.'
      using errcode = '22023';
  end if;

  v_row_count := jsonb_array_length(p_rows);
  if v_row_count = 0 then
    return 0;
  end if;

  if v_row_count > 500 then
    raise exception 'Batch size exceeds the 500-row limit.'
      using errcode = '22023';
  end if;

  for v_row in select value from jsonb_array_elements(p_rows)
  loop
    v_ledger_id := (v_row ->> 'ledger_id')::uuid;
    v_type := lower(btrim(coalesce(v_row ->> 'type', '')));
    v_transacted_at := (v_row ->> 'transacted_at')::timestamptz;
    v_incurred_at := coalesce((v_row ->> 'incurred_at')::timestamptz, v_transacted_at);
    v_wallet_id := (v_row ->> 'wallet_id')::uuid;
    v_amount_minor := (v_row ->> 'amount_minor')::bigint;
    v_currency_code := upper(btrim(coalesce(v_row ->> 'currency_code', 'VND')));
    v_base_amount_minor := coalesce((v_row ->> 'base_amount_minor')::bigint, v_amount_minor);
    v_category_id := nullif(btrim(coalesce(v_row ->> 'category_id', '')), '')::uuid;
    v_description := nullif(btrim(coalesce(v_row ->> 'description', '')), '');
    v_note := nullif(btrim(coalesce(v_row ->> 'note', '')), '');

    if v_type not in ('expense', 'income') then
      raise exception 'Imported transactions must have type expense or income.'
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
      note
    )
    values (
      v_ledger_id,
      v_type,
      v_transacted_at,
      v_incurred_at,
      v_wallet_id,
      v_amount_minor,
      v_currency_code,
      1,
      v_base_amount_minor,
      v_category_id,
      v_description,
      v_note
    )
    returning id into v_transaction_id;

    if jsonb_typeof(v_row -> 'contact_ids') = 'array' then
      for v_contact_id in
        select distinct btrim(elem)
        from jsonb_array_elements_text(v_row -> 'contact_ids') as elem
        where btrim(elem) <> ''
      loop
        insert into public.transaction_contacts (transaction_id, contact_id)
        values (v_transaction_id, v_contact_id::uuid)
        on conflict (transaction_id, contact_id) do nothing;
      end loop;
    end if;

    v_inserted_count := v_inserted_count + 1;
  end loop;

  return v_inserted_count;
end;
$$;

revoke all on function public.import_transactions(jsonb) from public, anon;
grant execute on function public.import_transactions(jsonb) to authenticated;
