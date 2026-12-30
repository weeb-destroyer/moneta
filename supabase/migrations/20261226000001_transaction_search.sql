-- =============================================================================
-- Transaction Content Search (description + note) with Vietnamese unaccent & pg_trgm
-- =============================================================================
-- Scope:
--   - Enables pg_trgm, unaccent, and btree_gin in the extensions schema
--   - Adds an IMMUTABLE normalize_search_text helper (unaccent + lowercase + đ->d)
--   - Adds stored generated column transactions.search_text over description + note
--   - Adds a composite partial GIN index on (ledger_id, search_text gin_trgm_ops)
-- =============================================================================

create extension if not exists pg_trgm with schema extensions;
create extension if not exists unaccent with schema extensions;
create extension if not exists btree_gin with schema extensions;

create or replace function public.normalize_search_text(input text)
returns text
language sql
immutable
parallel safe
set search_path = ''
as $$
  select regexp_replace(
    trim(
      replace(
        lower(extensions.unaccent('extensions.unaccent'::regdictionary, coalesce(input, ''))),
        'đ',
        'd'
      )
    ),
    '\s+',
    ' ',
    'g'
  );
$$;

alter table public.transactions
  add column if not exists search_text text
  generated always as (
    public.normalize_search_text(coalesce(description, '') || ' ' || coalesce(note, ''))
  ) stored;

create index if not exists transactions_ledger_search_trgm_idx
  on public.transactions
  using gin (ledger_id, search_text extensions.gin_trgm_ops)
  where (search_text <> '');
