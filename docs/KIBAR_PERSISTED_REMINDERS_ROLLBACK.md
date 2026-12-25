# KIBAR Persisted Reminders — Rollback Contract

Status: mandatory release gate; database implementation is not yet authorized for application.
Scope: `feat/persisted-service-reminders-20261225` only.

## Safety boundary

- This feature branch must not be merged into `main` without owner approval.
- No migration, DDL, DML, scheduler change, or feature activation may be run against the active Supabase project as part of development.
- The active database migration ledger and the branch migration files are not yet reconciled. A new schema migration is blocked until that reconciliation is complete.
- Existing `inseminations`, `pkb_records`, `birth_records`, and existing reproduction automation objects are protected. Rollback must not drop, truncate, rewrite, or recreate these records or objects.

## Required rollback layers before a database migration can be considered ready

1. **Application rollback:** keep the existing reminder calculation path available behind an explicit server-side feature flag. Turning the flag off must return traffic to the previous verified path without requiring a database change.
2. **Schema rollback:** every new migration must have a paired, version-matched SQL rollback script under `supabase/rollback/`. The rollback may remove only objects introduced by that exact migration. It must not drop operational tables, existing columns, existing functions/triggers, or persisted operational records.
3. **Data preservation:** if the new feature writes reminder state, rollback must first preserve that state in a documented export/backup or retain the new table in a disabled state. A rollback that destroys user-created state is not acceptable.
4. **Scheduler rollback:** any newly introduced job/trigger must be disabled or detached by its exact name. Existing KIBAR reproduction jobs and triggers must remain untouched.
5. **Verification:** PostgreSQL CI must apply the forward migration to a clean disposable database, assert the new behavior, execute the paired rollback, and assert that the pre-migration schema/data and legacy reminder path remain intact. A second test must prove the forward migration is safe to re-apply only if it is intentionally designed to be idempotent.

## Current implementation status

- The current feature branch contains an API reminder reader and unit/API tests.
- A new CI workflow now runs API tests, isolated PostgreSQL security regression tests, unit/export tests, and PostgreSQL SQL parsing.
- No new persisted-reminder database migration has been added in this step.
- Consequently, there is no database rollback SQL to execute yet. This is intentional: writing a rollback before the exact forward migration and migration-history reconciliation would be unsafe and could remove existing KIBAR behavior.
- The current CI-only commit can be reverted independently with Git revert; no database rollback is required for that commit because it changes only workflow configuration.

## Release gate

Do not mark persisted reminders complete, activate a feature flag, publish a client preview, merge, or deploy until:
- the migration ledger/source reconciliation is complete;
- the forward migration and paired rollback script both exist;
- PostgreSQL CI proves forward + rollback behavior;
- old/new reminder outputs match across the approved scenario matrix;
- petugas data isolation is verified;
- visual and interaction tests (MATA + TANGAN) pass with captured evidence.
