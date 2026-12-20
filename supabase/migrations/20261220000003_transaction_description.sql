-- =============================================================================
-- Add optional human-readable description ("Nội dung giao dịch") to transactions
-- =============================================================================

alter table public.transactions
  add column if not exists description text;

alter table public.transactions
  drop constraint if exists transactions_description_length;

alter table public.transactions
  add constraint transactions_description_length
  check (description is null or char_length(trim(description)) between 1 and 200);
