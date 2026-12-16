# KIBAR Lite v8 staging migration reconciliation

Status date: 2026-12-16
Scope: isolated staging only. This document is an audit register, not an executable migration.

## Safety boundary

- Staging project: `kibar-lite-demo-staging` (`lziabmwnnpfzzleiujdz`), region `ap-southeast-1`.
- Production project is read-only for this work. No production records are copied.
- Do not apply any migration to production.
- Do not expose or commit Supabase service-role/secret credentials.
- Keep approved Netlify PR #6 baseline untouched; do not merge to `main`.
- Do not enable the Peternak role in the client demo.

## Verified state

- Production migration history contains 24 recorded versions.
- The v8 RC1 repository branch currently contains seven migration files.
- Staging is ACTIVE_HEALTHY and its public schema currently has zero tables; its migration history is empty.
- Therefore the current seven-file RC1 migration folder is not a complete fresh-install chain for a clean staging project.

## Recorded production migrations not present in RC1 migration folder

The following six later migration versions were verified in production history but their exact source files were not recovered in the RC1 branch:

| Version | Recorded name | Recovery status |
|---|---|---|
| 20261215160937 | kibar_qa_ib_isolated_storage | A related historical file exists at a different version; exact production source not proven |
| 20261215164450 | kibar_qa_pkb_birth_chain | Exact source not recovered |
| 20261215164522 | kibar_qa_birth_list_rpc | Exact source not recovered |
| 20261216010601 | kibar_qa_animal_identity_genealogy | Exact source not recovered |
| 20261216015753 | lock_down_backup_and_qa_snapshot_rls | Exact source not recovered |
| 20261216015921 | harden_public_function_default_execute_privileges | Exact source not recovered |

Additionally, the first eleven foundational versions in the production history (20261205032119 through 20261207111457) are not represented as files in the RC1 migration folder. They must be recovered from the authoritative repository history or reconstructed from catalog definitions and independently reviewed before a fresh install can be considered reproducible.

## Related historical artifact (not a substitute)

Branch `fix/ib-qa-isolated-save-20261215` contains
`supabase/migrations/20261215090000_kibar_qa_ib_isolated_storage.sql`.
Its version/name differs from the production migration `20261215160937_kibar_qa_isolated_storage`; do not rename or apply it as if it were the exact recorded source without a verified semantic comparison.

## Security review gates before staging migration

1. Reconcile every table, enum, constraint, index, trigger, policy, grant, and function required by the app.
2. Review every SECURITY DEFINER function body, owner, search_path, EXECUTE grants, and role checks.
3. Ensure public signup cannot self-assign privileged roles. The production auth trigger's behavior must not be copied blindly.
4. Do not include destructive permanent-animal-delete privileges in client-facing roles.
5. Ensure authenticated users can only access records permitted by their approved role and assigned district.
6. Verify anon cannot execute privileged RPCs and cannot read/write operational tables.
7. Run migrations only on the isolated staging project, then run security advisors and negative authorization tests.

## Release gates

A client demo is not ready until all are verified against staging:
- Dedicated preview URL and deployed commit are identified.
- Login succeeds for synthetic SUPERADMIN, ADMIN, and PETUGAS accounts; Peternak remains disabled.
- Create, edit, search, refresh, and a new-session reload preserve data correctly.
- Synthetic IB -> PKB -> Kelahiran workflow passes with valid status transitions.
- Browser network traffic is confirmed to target staging only.
- No service-role key is present in browser assets or public environment variables.

Until all gates pass, do not label any UI-only or mock preview as a transactional client demo.

## Application wiring blocker discovered during source audit

- RC1 `index.html` initializes the Supabase client with a literal production project URL and a literal production publishable key. The value is intentionally not reproduced in this document.
- The RC1 app therefore must not be deployed as a transactional demo until this hard-coded production target is removed from the demo branch and replaced with a build-time staging-only configuration.
- The Vercel project `kibar-lite` currently has SSO protection enabled for deployment URLs. A client-facing deployment needs a separately isolated project/configuration with public preview access, not a change to the existing protected project.
- The staging project's security advisor currently returns no findings because its public schema is empty. This is not a completed security review.
