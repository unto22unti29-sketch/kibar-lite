-- DRAFT ONLY: non-destructive rollback for tests/sql/reminders_persisted_forward.sql.
-- This rollback disables reminder generation and access, but retains the new table and rows.
-- Keeping reminder rows is intentional: rollback must not destroy state created after activation.
-- Do not run against any connected database without a separate approval.

drop trigger if exists kibar_service_reminders_after_ib_change on public.inseminations;
drop trigger if exists kibar_service_reminders_after_pkb_change on public.pkb_records;
drop trigger if exists kibar_service_reminders_after_birth_change on public.birth_records;

drop function if exists private.kibar_service_reminders_after_ib_change();
drop function if exists private.kibar_service_reminders_after_child_change();
drop function if exists private.kibar_refresh_service_reminder_group(uuid, text, text, text, text, text);

revoke all on table public.kibar_service_reminders from anon, authenticated, service_role;

comment on table public.kibar_service_reminders is
  'DISABLED BY NON-DESTRUCTIVE ROLLBACK. Rows are retained for recovery/export; do not drop without an approved backup and cleanup plan.';
