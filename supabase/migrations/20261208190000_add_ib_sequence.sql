-- KIBAR Lite: persist the operator-entered insemination sequence number.
-- This migration is reviewed in a development PR only; do not apply to production without backup and approval.
alter table public.inseminations
  add column if not exists ib_sequence integer
  check (ib_sequence is null or ib_sequence >= 1);
