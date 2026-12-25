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

- No persisted-reminder schema migration has been authored or applied.
- No rollback SQL can honestly be described as tested yet.
- The first persisted-reminder migration must be additive and must have an exact paired rollback file.
- Rollback may remove only objects created by that migration. It must not delete or rewrite operational IB, PKB, birth, animal, profile, or history data.
- Before rollback of any stateful reminder store, preserve or retain reminder state in a documented reversible manner.
- PostgreSQL forward + rollback integration tests are a hard release gate.

## Current CI evidence

Workflow Run #5 completed successfully on working-branch HEAD `8544e00e9aed62885d38b34965618643895cb7f7`:
- 9 API tests passed, including three new reminder parity / PETUGAS parent-scope cases.
- 22 unit tests passed.
- 15 tracked SQL migration files parsed successfully by the PostgreSQL parser.
- The disposable PostgreSQL 16 service container initialized successfully, and the existing isolated PostgreSQL/RLS integration test passed.
- The run did not apply a persisted-reminder forward migration or its paired rollback; no such migration exists yet.

This is stronger application-level regression evidence, but it is not proof of persisted-reminder migration/rollback behavior, direct-table two-petugas RLS isolation, reminder data parity against a stored implementation, or production readiness.
