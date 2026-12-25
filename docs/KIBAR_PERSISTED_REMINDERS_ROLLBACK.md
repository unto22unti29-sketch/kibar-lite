# KIBAR Persisted Reminders — Rollback Contract

Status: draft implementation and isolated rollback test; production application is not authorized.
Scope: `feat/persisted-service-reminders-20261225` only.

## Safety boundary

- This feature branch must not be merged into `main` without owner approval.
- No migration, DDL, DML, scheduler change, or feature activation may be run against the active Supabase project as part of development.
- The active database migration ledger and repository migration sources are not fully reconciled. Draft SQL is therefore kept under `tests/sql`, not `supabase/migrations`.
- Existing `inseminations`, `pkb_records`, `birth_records`, and existing reproduction automation objects are protected. Rollback must not drop, truncate, rewrite, or recreate these records or objects.

## Required rollback layers

1. **Application rollback:** `KIBAR_PERSISTED_REMINDERS_ENABLED` defaults to off. Turning it off returns requests to the existing read-time calculation path without requiring a database change.
2. **Trigger/function rollback:** detach only the three newly named reminder triggers and drop only their two trigger functions and the per-IB refresh function.
3. **Data preservation:** the draft rollback revokes table access but deliberately retains `kibar_service_reminders` and its rows. No reminder state is destroyed. Full table cleanup is a separate destructive action requiring an approved backup and explicit owner approval.
4. **Scheduler rollback:** no cron or scheduler was introduced. The feature computes due-state at read time.
5. **Verification:** disposable PostgreSQL CI applies the draft forward SQL, tests backfill, trigger behavior, RLS, idempotency and role scope, then runs the paired non-destructive rollback and verifies operational records and reminder rows remain intact.

## Current implementation status

- The legacy API calculation remains the default.
- A disabled-by-default persisted read path exists. If its table read fails, the API falls back to the legacy calculation.
- Draft forward SQL, fixture, and paired rollback SQL exist under `tests/sql`. They are intentionally excluded from Supabase CLI migration discovery while the migration source/ledger mismatch remains unresolved.
- The draft SQL persists one reminder row per IB cycle. It does not create PKB or birth clinical records.
- Latest-IB selection remains in the API and is performed only over the caller's RLS-visible IB set. This preserves the existing behavior when separate petugas have records for the same animal.
- CI Run #17 passed: 14 API tests, 22 unit tests, and PostgreSQL parser validation of all 15 tracked Supabase migration files. The disposable PostgreSQL test applied the draft forward SQL, tested RLS, idempotency, manual corrections, archive/restore ordering, paired rollback, and data preservation. API parity tests also cover separate petugas sharing one permanent animal ID and the 99 unlinked legacy-history fallback.
- No draft migration has been applied to Supabase. The feature flag remains off. No production database writes, merge, or deployment have occurred.

## Release gate

Do not mark persisted reminders complete, activate the feature flag, publish a client preview, merge, or deploy until:
- the migration ledger/source reconciliation is complete and reviewed;
- the draft SQL is promoted into the deployable migration location with a paired rollback artifact;
- forward + rollback tests pass on the final promoted files;
- old/new reminder outputs match across the approved scenario matrix;
- two-petugas and ADMIN/PETERNAK data isolation is verified;
- visual and interaction tests (MATA + TANGAN) pass with captured evidence.
