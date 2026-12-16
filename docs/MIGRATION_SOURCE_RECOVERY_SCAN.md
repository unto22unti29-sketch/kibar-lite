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
