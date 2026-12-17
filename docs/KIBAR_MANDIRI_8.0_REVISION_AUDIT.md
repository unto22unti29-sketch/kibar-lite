# KIBAR MANDIRI 8.0 — Revision Audit & Safe Execution Plan

Audit date: 2026-12-17
Repository: `unto22unti29-sketch/kibar-lite`
Revision branch: `codex/kibar-mandiri-8.0-revision`
Branch base: `b2bc22ca19ff1a15addef395defde26970134730` (CODEx 1.0 visual-baseline commit)
Scope: read-only source and Supabase inspection. No Auth login, data mutation, migration, deployment, or merge performed.

## 1. Verified frontend baseline

- Root `index.html` is a single-file application (about 190 KB).
- Login currently calls Supabase Auth `signInWithPassword`, then reads `public.profiles` and checks `approval_status` and the operational `role`.
- The frontend directly queries or mutates operational resources, including `profiles`, `kibar_villages`, `animals`, `inseminations`, `pkb_records`, `birth_records`, `kibar_audit_logs`, `kibar_repair_queue`, and `kibar_spam_items`.
- The frontend does not call `kibar_demo_*` RPCs and does not read the `kibar_demo` schema.
- Therefore, the current frontend is NOT safe to use as the KIBAR MANDIRI demo client yet. Do not use real operational credentials or run browser CRUD against this version.

## 2. Verified Supabase demo backend

Project: `ulrkpktdtchsrcdoevum` (`kibar-lite`), status `ACTIVE_HEALTHY`.

Read-only inspection confirmed:
- Schema `kibar_demo` exists with seven tables: `tenants`, `memberships`, `animals`, `ib_records`, `pkb_records`, `birth_records`, and `animal_parentage`.
- RLS is enabled on all seven demo tables.
- The demo domain currently has one tenant and one membership; demo animal, IB, PKB, birth, and parentage record counts are all zero.
- Thirteen public `kibar_demo_*` RPCs exist for context, list, save, delete, and birth confirmation operations.
- All inspected public demo RPCs deny `anon` execution and allow `authenticated` execution; they are SECURITY INVOKER functions.
- The private membership helper checks authenticated user identity, active membership, membership expiry, active tenant, and tenant expiry.
- The birth confirmation RPC creates a calf animal and parentage link and returns the existing calf ID on repeat confirmation (idempotent behavior).

These checks establish the backend objects and access configuration, not successful browser authentication or end-to-end behavior.

## 3. Migration-history drift — release blocker

The live Supabase migration ledger contains 25 entries, including:
- `20261216153420_kibar_80_isolated_demo_domain`
- `20261216153524_kibar_80_demo_rpc_crud`

The revision branch's `supabase/migrations/` directory currently contains only three migration files, all dated 2026-12-08.

This means the checked-out repository does not contain the complete migration history represented by the live project. Existing documentation that says the demo-domain migration is only a proposal is stale relative to the current database ledger.

**Do not run, generate, reset, rebase, or apply migrations from this branch** until the exact applied migration SQL and repository history have been reconciled and backed up.

## 4. Required frontend revision

1. Replace operational-profile role resolution for the demo entry flow with a post-login call to `kibar_demo_context`. Use its server-derived demo role; do not trust a role supplied by the browser.
2. Route all demo animal, IB, PKB, birth, list, update, delete, and confirmation operations through the existing `kibar_demo_*` RPC contract.
3. Remove operational-table fallbacks from the demo path. A missing demo membership or RPC error must fail closed; it must never silently fall back to `public.inseminations`, `public.pkb_records`, or `public.birth_records`.
4. Replace operational village/profile dependencies with safe demo-only reference data or read-only public reference data after its access scope is verified.
5. Hide or disable operational-only user administration, repair queue, spam recovery, and staff management in the demo experience unless a separate demo-scoped implementation is proven.
6. Preserve the approved CODEx 1.0/KIBAR 8.0 visual journeys while mapping the UI to the demo data contract.
7. Keep one birth record per offspring event so one IB can be associated with multiple offspring; confirm schema constraints and UI behavior before claiming D07 complete.
8. Add static checks that fail if the demo frontend references operational write paths or operational-only RPCs.

## 5. Verification gates

- Static: JavaScript syntax, RPC name/argument contract, no service-role/secret key, no operational write calls in demo code.
- Auth: dedicated demo account only; verify active membership and role via `kibar_demo_context`.
- Data: synthetic demo fixtures only; create/read/update/delete IB, PKB, birth, animal and parentage workflows; test repeat birth confirmation.
- Isolation: confirm demo account cannot read or mutate operational records or another tenant's demo records.
- UX: login, Home, Data IB, Data PKB, Kelahiran, Pencarian Data, history, reports, and responsive tablet/mobile views.
- Evidence: commit SHA, CI output, screenshots, role matrix, and negative-access results.

## 6. Explicit safety boundaries

- No operational login or CRUD.
- No Auth user, profile, tenant, membership, or demo record created or changed during this audit.
- No SQL DDL/DML or migration executed.
- No Supabase Auth, RLS, grants, Edge Function, or scheduler changed.
- No deployment, PR merge, or main-branch change.
- The isolated GitHub revision branch is the only permitted code target until a separate release decision.


## 7. Hosting and deployment inspection

- The supplied Vercel URL resolves to project `kibar-lite-fighter-demo`, deployment `dpl_HhV8RKxuZRd8vqCLsDdGLk7jwzfH`, state `READY`.
- That deployment was built from branch `ui/home-codex-visual-baseline` at commit `b2bc22ca19ff1a15addef395defde26970134730`, which is the starting point of this revision branch.
- Vercel reports `target: null` and project `live: false`; password and SSO protection are disabled. Treat this as a shareable preview URL, not a protected client environment.
- The existing Netlify project `kibar-lite` has a ready published deploy. Its password and SSO protections are also disabled.
- No deployment was created or changed during this audit. The new revision branch has not been deployed.


## 8. Owner-approved D07 conflict — release blocker

The WC04 Owner Decision Register confirms D07: one observed birth event may contain one or more calves, each with its own permanent animal UUID and genealogy link.

A fresh read-only catalog check found the current `kibar_demo` schema does not meet D07:
- `birth_records` has `UNIQUE (tenant_id, ib_id)` and a singular `calf_animal_id`.
- `animal_parentage` has `UNIQUE (birth_record_id)`, so one birth event can have at most one parentage row.
- `kibar_demo_confirm_birth(p_birth_id)` creates one calf and one parentage row.

The one-event-per-IB uniqueness is not itself the issue. The singular calf field and one-parentage-row-per-event constraints prevent one birth event from representing multiple calves. D07 remains NOT IMPLEMENTED in the current demo schema. A branch-only design proposal is recorded in `docs/KIBAR_MANDIRI_8.0_D07_SCHEMA_PROPOSAL.md`; it is not an executable migration and has not been applied.

## 9. Source-reconciliation caution

The live Supabase migration ledger includes the 16 December demo-domain entries, but the current revision branch has no matching migration source files in `supabase/migrations/`. The branch's migration folder still contains only three 8 December files. Related WC04 recovery documentation also records unrecovered production migration sources on other branches. Do not infer SQL equivalence from migration names or catalog shape; exact source provenance remains a prerequisite for any future schema work.

## 10. Related branch survey

- `feature/simulasi-codex-1.0` is a mock/simulation UI source with no Supabase project URL.
- `demo/v8-staging-reconciliation` contains QA RPC references but still has many direct operational-table references; it is not a safe client demo frontend.
- `release/v8.0-rc.1` points to the existing KIBAR Lite Supabase project and still contains operational-table access paths.
- No inspected branch is currently verified as a complete frontend wired exclusively to the `kibar_demo_*` RPC contract.

This reinforces the required implementation: build a fail-closed demo frontend adapter against the existing demo RPCs, while keeping D07 blocked until its schema is separately approved and corrected.

## Current conclusion

The backend demo isolation layer is already present in Supabase, but the frontend in this revision branch is still wired to operational tables. The next implementation task is a fail-closed frontend adapter/route that uses the existing demo RPCs exclusively, followed by static and synthetic-account QA. No live browser test is valid until that frontend isolation is complete.
