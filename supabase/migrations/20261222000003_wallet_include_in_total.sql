-- =============================================================================
-- Moneta: Add include_in_total option to public.wallets
-- =============================================================================

alter table public.wallets
  add column if not exists include_in_total boolean not null default true;
