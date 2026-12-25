# KIBAR Persisted Reminders — Migration Source Reconciliation

Audit date: 2026-12-25
Repository: `unto22unti29-sketch/kibar-lite`
Working branch: `feat/persisted-service-reminders-20261225`
Active Supabase project: `ulrkpktdtchsrcdoevum`
Method: GitHub tree/branch inspection and read-only Supabase migration ledger/catalog queries.

## Verified counts

- Active Supabase migration ledger: 41 applied versions.
- Current persisted-reminders working branch: 15 tracked SQL migration files.
- Exact version matches between working-branch files and active ledger: 1 (20261218120950_kibar_81a_ib_suggestion_suppressions.sql).
- Working branch migration files not represented in the active ledger: 14.
- Known KIBAR 8.0 revision baseline branch `codex/kibar-mandiri-8.0-revision`: 3 tracked SQL migration files; exact version matches in active ledger: 0.
- Repository `main` points to commit `601fd6656504bb760e4287951f16a2d22a30656b` dated 2026-12-16. Its commit tree contains no `supabase/migrations/*.sql` files.

## Active ledger versions

- `20261205032119` — `kibar_auth_profiles_and_reproduction_schema`
- `20261205032134` — `tighten_kibar_auth_function_permissions`
- `20261205032215` — `move_admin_guard_to_private_schema`
- `20261205032615` — `add_superadmin_role`
- `20261205033640` — `fix_kibar_auth_profile_default_role`
- `20261205034145` — `grant_superadmin_admin_scope`
- `20261205035233` — `support_kibar_whatsapp_alias_profiles`
- `20261207005939` — `kibar_role_operational_data_access`
- `20261207010010` — `kibar_staff_farmer_directory_access`
- `20261207010023` — `kibar_safe_staff_farmer_directory_access`
- `20261207010039` — `fix_kibar_staff_read_all_operational_records`
- `20261207075626` — `create_kibar_villages_reference`
- `20261207095514` — `add_petugas_work_district`
- `20261207100737` — `auto_approve_petugas_signup`
- `20261207111447` — `kibar_staff_spam_recovery`
- `20261207111457` — `schedule_kibar_spam_purge`
- `20261215143559` — `kibar_permanent_animal_identity`
- `20261215160937` — `kibar_qa_ib_isolated_storage`
- `20261215164450` — `kibar_qa_pkb_birth_chain`
- `20261215164522` — `kibar_qa_birth_list_rpc`
- `20261216010601` — `kibar_qa_animal_identity_genealogy`
- `20261216014301` — `restrict_anon_sensitive_rpcs`
- `20261216015753` — `lock_down_backup_and_qa_snapshot_rls`
- `20261216015921` — `harden_public_function_default_execute_privileges`
- `20261216153420` — `kibar_80_isolated_demo_domain`
- `20261216153524` — `kibar_80_demo_rpc_crud`
- `20261217132141` — `kibar_mandiri_sequential_reproduction_delete`
- `20261217132414` — `kibar_mandiri_category_order_guard`
- `20261218120950` — `kibar_81a_ib_suggestion_suppressions`
- `20261220175610` — `kibar_81a_latest_service_archive`
- `20261221121657` — `kibar_ib_number_manual_override`
- `20261222115831` — `allow_petugas_self_profile_save`
- `20261222130551` — `add_staff_official_id_to_profiles`
- `20261222133305` — `allow_petugas_self_update_official_id`
- `20261222135932` — `repair_staff_photo_storage_and_documents`
- `20261222140913` — `allow_petugas_self_home_location_update`
- `20261222142422` — `add_petugas_home_location_columns`
- `20261222192240` — `petugas_password_approval`
- `20261222212257` — `petugas_password_notification_acknowledgement`
- `20261223121420` — `allow_staff_reactivate_saved_bull_suggestions`
- `20261223131635` — `add_staff_account_status_and_admin_rpc`

## Working branch migration files

- `20261208120000_kibar_reproduction_automation.sql` — version is not present in active ledger
- `20261208143000_superadmin_animal_permanent_delete.sql` — version is not present in active ledger
- `20261208170500_kibar_reproduction_automation_v11.sql` — version is not present in active ledger
- `20261217190500_kibar_mandiri_81_reproduction_automation.sql` — version is not present in active ledger
- `20261218120950_kibar_81a_ib_suggestion_suppressions.sql` — version is present in active ledger
- `20261218190000_kibar_81a_latest_service_archive.sql` — version is not present in active ledger
- `20261221190000_kibar_ib_number_manual_override.sql` — version is not present in active ledger
- `20261221203000_kibar_81a_immutable_batch_owner.sql` — version is not present in active ledger
- `20261222160000_add_staff_official_id_to_profiles.sql` — version is not present in active ledger
- `20261222210000_kibar_staff_profile_documents.sql` — version is not present in active ledger
- `20261222220000_allow_petugas_self_update_official_id.sql` — version is not present in active ledger
- `20261222230000_repair_staff_photo_storage_and_documents.sql` — version is not present in active ledger
- `20261222233000_allow_petugas_self_home_location_update.sql` — version is not present in active ledger
- `20261222235000_add_petugas_home_location_columns.sql` — version is not present in active ledger
- `20261223100000_petugas_password_approval.sql` — version is not present in active ledger


## Additional historical source candidates inspected

These branches provide partial historical SQL sources, but none is a complete, exact source archive for all 41 active ledger entries:

- `demo/v8-staging-reconciliation` at `b0b70c8c6f7038da067743d915689e6d2734cb54`: 8 migration files; exact active-ledger version matches include `20261215143559` and `20261216014301`.
- `feature/kibar-lite-v8-candidate` at `e03e8c9f26e6fecf939b3fb297f35e19c3494034`: 4 migration files; exact active-ledger version match `20261215143559`.
- `feat/kibar-leader-vault` at `601a8ecdf8294eb6fcc1b8fdca1eb54a114a68c3`: 5 migration files; exact active-ledger version match `20261218120950`.
- `feature/kibar-mandiri-8.1-understood-save-popups` at `30b8b8a7025791c7dcb2098348fc9866f9b026ec`: 4 migration files, including the 8.1 reproduction-automation candidate. PR #50 is OPEN and DRAFT; its own description explicitly says the migration is branch-only and has not been applied to Supabase.
- `feature/kibar-mandiri-8.1A` at `49ac462d08efd169e4215286213f44c104e34b38`: 4 migration files; no exact version matches in the active ledger.

The earlier 8.1 candidate PR is therefore useful as a business-rule reference, not as proof of an applied migration. In particular, its `20261217190500_kibar_mandiri_81_reproduction_automation.sql` is absent from the active ledger and `kibar_birth_followups` is absent from the live catalog.


### Ledger-to-source candidate mapping

A wider scan of the historical branches found 12 of the 41 active ledger names with a filename-slug candidate:

- 3 candidates match the active ledger version exactly: `20261215143559`, `20261216014301`, and `20261218120950`.
- 9 candidates have the same migration name/slug but a different timestamp/version: `20261216010601`, `20261220175610`, `20261221121657`, `20261222130551`, `20261222133305`, `20261222135932`, `20261222140913`, `20261222142422`, and `20261222192240`.
- The remaining 29 ledger entries do not yet have a candidate source in the branches examined.

The 9 slug-only matches are recovery leads, not verified source pairs. A matching filename slug does not prove the SQL body is byte-identical to the migration originally applied. Each candidate must be compared against its branch history and the live catalog before it can be accepted as historical provenance.


## Historical WC04 provenance records — separate staging project

The earlier S03/WC04 archive contains `docs/MIGRATION_SOURCE_RECOVERY_SCAN.md`, `docs/STAGING_MIGRATION_RECONCILIATION.md`, and `docs/PRODUCTION_SCHEMA_CATALOG_READONLY.md`. These are useful provenance evidence, but their staging ledger refers to a **different isolated project** `lziabmwnnpfzzleiujdz`, not the active project `ulrkpktdtchsrcdoevum` audited above.

That historical scan recorded four staging ledger entries with 0/4 exact source pairs, plus six later production migration sources and eleven foundational production versions that were not recovered in the refs inspected at that time. It explicitly forbids renaming related SQL candidates or treating timestamp/name similarity as exact provenance. Its historical staging project was empty at that inspection; it is not a valid substitute test target for this current task.

The current 41-entry active-project audit is a separate, later read-only snapshot. The partial source candidates mapped above improve recovery coverage but do not close the full provenance gap. Do not mix the two projects' migration ledgers or use a staging candidate as if it were an applied production migration.

## Findings and release decision

1. The working branch is not a complete migration source archive for the connected active database.
2. The known KIBAR 8.0 revision baseline also does not contain a complete copy of the applied migration sources.
3. The active database schema can be inspected, but its migration ledger does not contain the original SQL source bodies. Reconstructing historical SQL from the final catalog would not reproduce the exact historical migration intent or ordering.
4. A new migration could be additive in isolation and still be unsafe to apply when the repository's applied-history record is incomplete or inconsistent.
5. No `supabase db push`, migration repair, schema DDL, trigger creation, cron scheduling, or production data write is authorized or performed.

## Safe next step

Recover the authoritative SQL source files for the applied migration versions from the original deployment repository/artifacts or original branch history, then compare each file's version/name with the active ledger. If exact original sources cannot be recovered, prepare a separately reviewed baseline snapshot from the live catalog and explicitly treat it as a new baseline; do not silently mark old migrations as applied or replay them.

## Current CI evidence

CI Run #3 succeeded on working-branch HEAD `874efebc9f94e0092377f7a18c32671f8ddf0154`. This verifies the configured API/unit/security test suite and SQL parser only. It does not prove forward/rollback migration behavior because no persisted-reminder migration exists yet.
