# KIBAR Persisted Service Reminders — Design and Release Gates

Status: DRAFT IMPLEMENTATION IN ISOLATED FEATURE BRANCH
Working branch: `feat/persisted-service-reminders-20261225`
Date: 2026-12-25

## Scope

Persist only administrative reminder state for the existing operational IB → PKB → birth chain.

The reminder store is not a clinical record:
- It does not create or modify `inseminations`, `pkb_records`, or `birth_records`.
- It never invents a PKB result.
- It never creates an actual birth.
- A birth follow-up exists only after the latest effective non-superseded PKB for that IB is POSITIF.
- Existing read-time reminder calculation remains the default.

## Data model

Draft table: `public.kibar_service_reminders`

One row per `insemination_id + reminder_type`:
- `PKB`: due at IB + 4 calendar months.
- `KELAHIRAN`: due at IB + 9 calendar months + 12 days, only after a positive effective PKB.
- State: `TERJADWAL`, `SELESAI`, `DIBATALKAN` (and reserved `DIGANTIKAN` state).
- Completion points to the source PKB/birth record ID without changing those records.
- Unique key makes refresh/backfill idempotent.

RLS read policy derives visibility from the parent `inseminations` row. Authenticated users receive SELECT only; trigger functions maintain the store. The table does not trust client-supplied ownership fields.

## Critical parity decision: latest IB is caller-scoped

The existing API first reads IB rows through the authenticated token/RLS, then selects the latest IB within that visible set. This means two petugas may have separate records for the same permanent animal:
- PETUGAS A sees the latest IB in A's permitted records.
- PETUGAS B sees the latest IB in B's permitted records.
- ADMIN/SUPERADMIN see the latest IB across all permitted records.

Therefore the database stores reminders per IB cycle and does **not** globally mark another petugas' cycle as superseded. The API applies the same latest-IB selection after fetching only reminders whose parent IBs are visible to the caller. This preserves the legacy response for each role and avoids cross-petugas leakage or hidden reminders.


## Live data sizing and legacy identity boundary

Read-only counts from the active database at audit time:
- 803 IB rows total; 704 have a permanent `animal_id`; 99 have `animal_id IS NULL`.
- 680 distinct non-null permanent animal IDs.
- 47 PKB rows (31 POSITIF and 16 NEGATIF, all currently non-superseded in the inspected result) and 13 birth rows.
- A first backfill is therefore expected to scan 803 IB cycles and create at most one PKB reminder per IB plus birth reminders for eligible positive PKB cycles. No operational record is changed.

The 99 unlinked historical IB rows must not be auto-merged or assigned new permanent IDs by this reminder feature. Until the separate identity-reconciliation work is approved and completed, the API preserves the existing composite identity fallback (animal name, farmer name, district, village, dam type) exactly as the legacy path does. The persisted table stores rows per IB and the API applies that legacy grouping only within the caller's RLS-visible IB set.

PR #62 (legacy IB identity reconciliation) and PR #63 (latest PKB per animal) were verified as OPEN/DRAFT and unmerged during this audit. This reminder branch does not modify either PR or its branches.

## Lifecycle

- IB insert/update: refresh the PKB reminder for that IB.
- PKB insert/update/delete: recompute that IB's PKB completion and birth follow-up state.
- Birth insert/update/delete: recompute that IB's birth follow-up completion.
- Archive/restore ordering is covered in isolated PostgreSQL tests: child records may be removed before the IB, the IB delete cascades only its reminder rows, and restoring IB → PKB → birth rebuilds the same reminder state.
- Newer IBs do not delete older reminder rows. The API chooses the latest cycle within the caller's visible IB set.
- Backfill iterates each existing IB independently and writes only to the new reminder table.

No cron or scheduler is introduced. The API computes overdue/today/upcoming from the stored due date at read time, preserving timezone behavior and avoiding an extra hourly job.

## Feature flag and fallback

`KIBAR_PERSISTED_REMINDERS_ENABLED` defaults to off. When not exactly `true`, the existing read-time calculation runs unchanged.

When enabled:
1. API authenticates and reads the caller's visible IB rows.
2. It reads persisted reminder rows only for those IB IDs.
3. It applies caller-scoped latest-IB selection and maps to the existing response shape.
4. If the persisted table cannot be read, the API logs the failure and falls back to the existing calculation.

The flag must remain off until SQL migration/rollback tests, API parity, role-scope tests, and visual/interaction regression all pass.

## Draft SQL and tests

Draft files are deliberately outside `supabase/migrations` because the active migration source/ledger history is incomplete:
- `tests/sql/reminders_persisted_fixture.sql`
- `tests/sql/reminders_persisted_forward.sql`
- `tests/sql/reminders_persisted_rollback.sql`
- `tests/api/reminders-migration.test.js`

The disposable PostgreSQL test covers:
- month-end due-date arithmetic;
- backfill and repeat-apply idempotency;
- positive/negative PKB and manual correction;
- manual birth completion;
- newer IB cycles without cross-petugas global supersession;
- RLS visibility for two petugas and ADMIN;
- rollback detaches triggers/functions, revokes table access, retains reminder rows, and leaves operational IB/PKB/birth rows unchanged.

## Rollback behavior

Rollback is intentionally non-destructive:
- drops the three reminder triggers;
- drops the reminder trigger functions;
- revokes access to the reminder table;
- retains the reminder table and its rows for recovery/export.

The old API path remains available and is the default. Full removal of the retained table is a separate destructive cleanup and requires an approved backup and explicit owner approval.

## Hard release blockers

1. Active Supabase migration source/ledger reconciliation is still incomplete (41 applied ledger entries; only partial historical source recovery).
2. Draft SQL has not been moved into `supabase/migrations` and has not been applied to any Supabase project.
3. Feature flag remains off.
4. No Vercel preview has been created or presented as ready.
5. MATA/TANGAN/CAPTURE/Regression against the full UI is not yet complete.

No merge, production migration, production DDL/DML, or deployment has been performed.
