# KIBAR Persisted Reminders — Baseline Audit

Audit date: 2026-12-25
Method: read-only inspection of the connected active Supabase project, branch files, migration ledger, and PostgreSQL catalog.
No production DDL/DML was executed.

## Verified active operational schema

- `public.inseminations` exists. Its `animal_id` references `public.animals(id)`; `created_by` and `farmer_profile_id` reference `public.profiles(id)`.
- `public.pkb_records` exists. `insemination_id` references `public.inseminations(id)`; PKB status is a PostgreSQL enum.
- `public.birth_records` exists. `insemination_id` references `public.inseminations(id)`; the active schema currently has a UNIQUE constraint on `birth_records.insemination_id`.
- Both PKB and birth records contain manual/automatic and superseded-state fields. The exact active columns were inspected read-only.
- Existing records and operational tables are out of scope for destructive changes.

## Important negative findings

The active database did **not** contain `public.kibar_birth_followups`, `public.kibar_service_reminders`, or `public.kibar_reminders` at audit time.

The active database catalog did not expose a public persisted-reminder/follow-up function. It did expose `private.kibar_audit_reproduction_changes()`, which is an audit function and must not be treated as a reminder scheduler.

A branch migration file mentioning reproduction automation is not evidence that its migration has been applied to the active database. The earlier assumption that `kibar_birth_followups` was an active table was incorrect; this audit corrects that statement.

## Migration history reconciliation blocker

The active Supabase migration ledger contains 41 recorded versions. The feature branch currently tracks 15 SQL migration files. Their histories are not equivalent, and several active ledger versions are not represented by files in this branch.

Do not run `supabase db push`, `supabase migration repair`, or any migration against the active project until the full migration source/ledger discrepancy is reconciled and reviewed.

## Rollback and implementation consequence

- A draft additive reminder table, trigger functions, trigger wiring, and non-destructive rollback now exist under `tests/sql`; they are not in `supabase/migrations` and have not been applied to Supabase.
- The rollback disables the feature by detaching the reminder triggers, dropping only the new reminder functions, and revoking table access. It retains reminder rows for recovery and does not modify operational IB, PKB, or birth records.
- The API's persisted read path is gated by `KIBAR_PERSISTED_REMINDERS_ENABLED`, which defaults to off. Any stored-read error falls back to the existing calculation.
- Persisted rows are stored per IB cycle. The API selects the latest IB only within the caller's RLS-visible set, matching legacy behavior for petugas, peternak, and admin.
- The active Supabase migration history remains a blocker for promoting draft SQL into `supabase/migrations` or applying it to any connected Supabase project.

## Current CI evidence

Workflow Run #17 completed successfully on working-branch commit `a9047edfefb1f2c6b8da473b81b7c5a99f345e28`:
- 14 API tests passed, including legacy/persisted response parity, fallback, caller-scoped latest-IB selection for two petugas sharing one animal, and composite fallback for unlinked historical IB rows.
- 22 unit tests passed.
- The disposable PostgreSQL 16 test applied the draft forward SQL and paired rollback, verified per-IB backfill, trigger recalculation, RLS scope for two petugas and ADMIN, idempotency, manual PKB correction, birth completion, archive/restore ordering, and non-destructive rollback.
- All 15 tracked `supabase/migrations/*.sql` files passed PostgreSQL parser validation.

This is isolated test evidence only. It does not authorize production migration, feature activation, merge, Vercel preview, or release. The active migration source/ledger reconciliation remains incomplete, and direct-table RLS behavior on existing automatic PKB/birth policies remains a separate security review item.
