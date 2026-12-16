# KIBAR Lite v8 — migration source recovery scan

Scan date: 2026-12-16
Scope: Git repository history only. No database was queried or changed during this scan.

## Purpose

Record a reproducible inventory of migration files found on selected v8 and historical branches. This is a source-recovery record, not an executable migration and not authorization to apply SQL.

## Branch inventory

| Branch | Head commit | Migration files found |
|---|---|---:|
| `feature/kibar-lite-v8-client-ready` | `1afec92eca0878a9a9cc16353babbc360757c4f3` | 3 |
| `feature/kibar-lite-v8-candidate` | `e03e8c9f26e6fecf939b3fb297f35e19c3494034` | 4 |
| `release/v8.0-rc.1` | `d0f85ba731ef51548ef874139c41bd80833f4f6a` | 7 |
| `fix/ib-qa-isolated-save-20261215` | `9c9b55e7ab2b923e041f5b67b0896eeea43896fa` | 5 |

The v8 client-ready branch predates the later identity and genealogy work. The candidate branch adds permanent animal identity. RC1 adds the RPC restriction and genealogy migrations. The historical IB QA branch contains a related isolated-storage migration, but its timestamp and filename differ from the production history entry.

## Exact-source recovery result

The repository trees inspected in this scan did **not** contain exact files for these production migration versions:

- `20261215160937_kibar_qa_isolated_storage`
- `20261215164450_kibar_qa_pkb_birth_chain`
- `20261215164522_kibar_qa_birth_list_rpc`
- `20261216010601_kibar_qa_animal_identity_genealogy`
- `20261216015753_lock_down_backup_and_qa_snapshot_rls`
- `20261216015921_harden_public_function_default_execute_privileges`

The historical branch contains `20261215090000_kibar_qa_ib_isolated_storage.sql`. This is only a related artifact. Do not rename it to the production timestamp or treat it as semantically equivalent without a line-by-line and catalog-level reconciliation.

The earlier RC1 audit also records that the first eleven foundational production migration versions are not represented in the seven-file RC1 folder. This branch scan did not recover those foundations either.

## Safety conclusion

- No missing migration was fabricated or renamed.
- No SQL was applied to any database.
- No production data was read or copied in this scan.
- Staging remains a separate empty project until a complete, reviewed install chain is available.
- The app's production Supabase literals remain a release blocker for any transactional demo deployment.

## Next recovery path

1. Obtain exact historical migration blobs from the original commits/PRs, or obtain a schema-only/catalog definition export from the project owner through an approved read-only path.
2. Reconcile every table, enum, constraint, index, trigger, policy, grant, and function against the migration sequence.
3. Build a clean-install chain and test it locally before applying anything to the isolated staging project.
4. Review RLS and every SECURITY DEFINER function, including owner, fixed search_path, role checks, and EXECUTE grants.
5. Only then configure staging-only frontend credentials and controlled synthetic accounts.

This record must not be interpreted as approval to run production SQL on staging without review.


## Expanded repository-wide branch and commit scan (run 3)

The scan was expanded beyond the four original v8 branches. GitHub branch refs were enumerated and the following additional candidate refs were inspected by their immutable commit trees:

- `fix/ib-qa-isolated-save-20261215` (`9c9b55e7ab2b923e041f5b67b0896eeea43896fa`): five migration files; includes only the related `20261215090000_kibar_qa_ib_isolated_storage.sql`, not the exact production version.
- `feat/animal-identity-genealogy-v8` (`65ebfdc9ca6be665c1925be163f323afa5edcdca`): seven migration files; same seven-file chain as RC1.
- `feature/kibar-lite-v8-candidate` (`e03e8c9f26e6fecf939b3fb297f35e19c3494034`): four migration files.
- `release/v8.0-rc.1` (`d0f85ba731ef51548ef874139c41bd80833f4f6a`): seven migration files.
- `demo/v8-staging-reconciliation` (`8911686b549ff8d1f67034849e907a58b917bcd8`): same seven migration files; audit documents only add evidence, not SQL.
- Recovery/rehearsal candidate refs `ops/kibar-local-restore-rehearsal`, `fix/restore-rehearsal-public-schema`, and `fix/restore-rehearsal-supabase-auth-stubs` were checked by recursive Git tree; they contain workflow definitions but no migration SQL files.
- `fix/reproduction-migration-v11-safe` contains only the three December 8 reproduction migrations; it does not supply the missing December 15–16 files.
- `fix/restore-auth-fk-and-clean-dump` contains Edge Function sources and workflow files, but no migration SQL files.

GitHub commit search was also repeated for each of the six exact missing migration version/name pairs and selected migration names. All nine searches returned zero matching commits in this repository. This is repository-search evidence, not proof that no source exists in unlisted forks, deleted refs, private archives, or external backups.

### Result and safe next dependency

No additional exact source was recovered. The clean-install blocker remains: eleven foundational production versions (per the existing catalog audit) plus six later versions are not represented by the seven-file RC1 chain. No schema has been fabricated, no database was queried or changed in this scan, and no migration was applied.

Next viable recovery input is an owner-approved **schema-only export** or exact original migration blobs/PR references. Any export must exclude operational rows, Auth users, secrets, and storage objects. Once obtained, compare definitions and security grants locally, then build and test a deterministic staging-only migration chain.


## PR-level migration provenance cross-check (run 4)

To avoid relying only on branch-name scans, pull-request changed-file inventories were inspected for PRs #26, #25, #27, #28, #30, #33, #34, and #35. The targeted v8 QA/genealogy PRs do not contain the six missing exact migration sources:

- PR #35 changed only these migration SQL files: `20261216014301_restrict_anon_sensitive_rpcs.sql`, `20261216100000_kibar_animal_identity_genealogy_v8.sql`, and `20261216113000_kibar_qa_animal_identity_genealogy.sql`. Its other changed files are application, workflow, and test files.
- PR #34 contains only `20261215143559_kibar_permanent_animal_identity.sql` under `supabase/migrations`; its QA behavior in `simulasi/mock-supabase.js` is mock code, not a database migration.
- PRs #25 and #26 concern backup/restore workflows and contain no migration SQL.
- PRs #27, #28, #30, and #33 contain UI/workflow/test assets and no migration SQL.

Exact-name PR searches for `kibar_qa_pkb_birth_chain`, `kibar_qa_birth_list_rpc`, `lock_down_backup_and_qa_snapshot_rls`, and `harden_public_function_default_execute_privileges` returned no matching pull requests.

This narrows the recovery result: the missing artifacts are not merely absent from the current RC1 branch; they are also absent from the changed-file inventories of the examined v8 and QA-related PRs. This does not exclude deleted refs, forks, inaccessible repositories, or external archives.

### Safety and next dependency

No backup artifact containing operational data was downloaded or restored. No database was queried or changed. No SQL was fabricated. Next authoritative input remains the exact original migration blobs or a schema-only/catalog export that excludes rows, Auth users, secrets, and storage objects. Supabase's current migration guidance distinguishes migration source files from the remote migration history and warns that history repair only edits tracking records; it does not execute SQL. See the official [migration deployment guide](https://supabase.com/docs/guides/deployment/database-migrations) and [CLI migration reference](https://supabase.com/docs/reference/cli/supabase-issues).
