# KIBAR Lite 8.0 — QA Evidence & Integration Gaps

Inspection date: 2026-12-16  
Branch: `feature/kibar-8.0-integration`  
Latest code verification commit: `756b91ba3fd49edfa3b127f5765ecef0ccc1cb96`  
Draft PR: [#40](https://github.com/unto22unti29-sketch/kibar-lite/pull/40)

## Verified in this pass

- Static GitHub Actions workflow `KIBAR 8.0 Static Integration QA` completed successfully (run #5, run ID `49804895730`).
- Inline JavaScript in the integrated root `index.html` parses successfully under Node.js 22.
- The frontend points to the existing KIBAR Lite Supabase project and uses Supabase Auth `signInWithPassword`.
- Login resolves the authenticated user profile and compares the stored profile role with the selected login role.
- Mock adapter reference and simulation banner are absent from the integrated frontend.
- No service-role/secret key identifier was found in the browser HTML.
- The Petugas route redirects to the integrated app with `portal=petugas`.
- Read-only schema inspection confirms the expected domain tables and UI columns exist for `inseminations`, `pkb_records`, `birth_records`, `profiles`, `kibar_villages`, `kibar_audit_logs`, `kibar_repair_queue`, and `kibar_spam_items`.
- Relevant domain tables have RLS policies for approved roles. The exact effective behavior still needs role-by-role E2E verification.
- The three spam RPCs are SECURITY DEFINER and executable by authenticated users, but each function performs internal profile/role checks.\n- Current schema read confirms `animals` has the required identity fields (`created_by`, `farmer_name`, `animal_name`, `district`, `village`, `dam_type`) and `inseminations.animal_id` is a nullable FK to `animals.id`.\n- The current `animals` RLS allows approved staff to insert; read scope for PETUGAS is limited to records they created, while ADMIN/SUPERADMIN can read broadly.\n- The IB form now requires an explicit identity lookup before submission. It either verifies a selected existing `animals` row against the entered farmer/animal/location values or creates a new `animals` row, then writes its ID to `inseminations.animal_id`. This is a code/static integration change only; no live insert was run.\n- The SUPERADMIN Data Ternak page now reads canonical `animals` rows and derives linked IB/PKB/birth counts through `animal_id`. It separately reports historical IB rows that are not linked yet.\n- Removed a misleading bulk-delete action from the Data Ternak page: the previous handler deleted rows from `inseminations` by IDs presented as animals, not canonical `animals` records. No delete is offered until referential behavior and archival policy are explicitly verified.

## Confirmed gaps / risks

1. **Historical livestock identity remains incomplete.** New IB entries now explicitly select or create a canonical `animals` identity and link `animal_id`. Existing historical IB rows with null `animal_id` have not been backfilled. Identity matching is based on an explicit staff choice from exact farmer/animal/location matches; PETUGAS only sees matches permitted by RLS. A stable ear-tag/registration identifier is not present in the current schema, so ambiguous matches still require human selection.
2. **Public staff registration is intentionally unauthenticated at the Edge Function gateway.** `register-staff` has `verify_jwt=false`, checks an allowlisted Origin, restricts created role to PETUGAS, validates input, rate-limits IP/phone attempts, and verifies the created profile. Origin/CORS is not authentication for non-browser callers. Review whether open self-registration is the intended product policy before client release; consider invite/admin approval or stronger abuse controls. No Edge Function was changed.
3. **Reproduction scheduler is not evidenced in database cron.** The read-only `cron.job` inventory returned only the expired-spam cleanup job. No IB→PKB→Kelahiran scheduler was present in that inventory. External scheduler/automation sources were not exhaustively inspected.
4. **PKB/Kelahiran RLS denial remains unresolved.** Previous transactional synthetic test reported a combined PKB/Kelahiran denial. This pass inspected schema and policy expressions but did not run live writes or authenticated browser tests.
5. **Deployment preview for PR #40 is not yet verified.** The recent Netlify deployments returned other branches; no deployment URL was found for `feature/kibar-8.0-integration`. Do not share an assumed URL.

## Safety boundaries observed

- No Supabase data writes, migrations, Edge Function deployments, account creation, or destructive actions were performed.
- No real account login or browser CRUD test was performed.
- No changes were made to PR #6, production deployment aliases, or the production database.
- PR #40 remains a draft and is not merged.

## Next release gates

1. Backfill/migrate historical `animal_id` values only after a reviewed identity reconciliation plan and approved migration; do not auto-merge animals by name.
2. Resolve and prove PKB and Kelahiran RLS behavior per role using isolated synthetic test identities/data.
3. Review public PETUGAS registration policy and Edge Function abuse controls.
4. Verify the IB→PKB→Kelahiran scheduler source and idempotency/catch-up behavior.
5. Vercel preview is now created and ready for commit `86e0984382e74efbe6bb67c1429c94dd7ad8b19d`; redeploy latest code commit after this evidence update. Netlify preview for this branch remains blocked/unavailable; latest account deployment was skipped for credit usage and the current PR base branch is not known to be Deploy-Preview-enabled.
6. Run role-based browser E2E with synthetic demo accounts/data; verify persistence after reload and access isolation.
7. Only then mark the demo ready for client use.


## Follow-up database inspection — 2026-12-16

Additional read-only inspection is documented in [Demo Isolation & RLS Investigation](KIBAR_8_0_DEMO_ISOLATION_RLS_DESIGN.md).

Verified:
- Five `kibar_qa_*` tables exist, all with RLS enabled and no RLS policies.
- Their table ACLs show table access for `postgres` and `service_role`; no direct `authenticated` or `anon` grants were observed.
- Authenticated EXECUTE is granted on the inspected QA SECURITY DEFINER RPCs; anonymous EXECUTE is false.
- The inspected QA RPCs check `auth.uid()`, approved staff role and creator ownership for PETUGAS, and write only to QA tables.
- PKB INSERT policy requires `created_by = auth.uid()`, an approved staff role, and an eligible referenced IB: for PETUGAS, the parent IB must have the same `created_by`. This is a confirmed restriction and a strong candidate for the earlier PKB denial.
- Manual Kelahiran INSERT requires `created_by = auth.uid()` and an approved staff role. `birth_records.insemination_id` is NOT NULL.
- The exact statement/SQLSTATE from the earlier combined PKB/Kelahiran failure is not present in the current evidence, so the Kelahiran cause remains unresolved.
- The existing QA subsystem is suitable for controlled engineering tests through its RPC boundary, but it is not approved or proven as a client-demo tenant.

No writes, migrations, policy/grant changes, account creation, or production CRUD tests were performed.

## CI trigger note

Commit `18e7790c8f448406f1ea0e81ca18bca8861c3b75` adds documentation only. The static QA workflow path filters include application HTML, the Petugas route, validator script and workflow file, but not `docs/**`; therefore no workflow run was expected for this documentation-only commit. Prior static QA success remains evidence for the previously tested code commit, not this documentation commit.


## Follow-up frontend policy-payload check — 2026-12-16

The integrated frontend's manual mutation handlers were inspected:
- PKB submission sends `insemination_id: selectedPkbIb.id`, `created_by: me.id`, and `is_automatic: false`.
- Kelahiran submission sends `insemination_id: selectedBirthLatestIb.id`, `created_by: me.id`, and `is_automatic: false`.
- The PKB search is constrained by the active user's RLS-visible IB rows for PETUGAS; the browser does not override database ownership policy.
- These checks establish payload shape and linkage only; they do not establish that live authenticated CRUD succeeds.

The static validator now enforces those payload invariants. GitHub Actions run #26 (run ID `49812674146`) completed SUCCESS for commit `049cacef90c20ff69d788d943fbffce870e3d441`; the `Validate KIBAR 8.0 integration` step passed.

No production database writes or browser login tests were performed.


## Security review refinement — 2026-12-16

Read-only policy/constraint inspection identified a Kelahiran authorization gap: manual INSERT checks the caller's approved staff role and `created_by = auth.uid()`, but does not verify that the referenced IB belongs to that PETUGAS. The frontend's search filter is not a substitute for a database authorization check. This is now an explicit release blocker. The birth parent FK only proves the IB exists; `birth_records.insemination_id` is UNIQUE, allowing one birth row per IB. Do not attempt a live exploit test or change the policy until a reviewed isolated migration and disposable test fixture are approved.


## Demo schema proposal and preview verification — 2026-12-16

- Added `docs/KIBAR_8_0_DEMO_ISOLATION_MIGRATION_PROPOSAL.sql`. This is a schema-only proposal stored outside `supabase/migrations/`; it has not been executed. It uses a separate `kibar_demo` schema, membership mapping, demo-only tables and composite tenant-scoped foreign keys. Direct browser table grants are revoked in the proposal; narrowly scoped RPCs remain a prerequisite and are not yet implemented.
- Added composite tenant foreign keys for animal → IB → PKB/birth relations so cross-tenant parent references are rejected at the database constraint layer.
- Added a static validator assertion that PETUGAS birth search candidates are constrained by `created_by = me.id`. This is UI defense-in-depth only. The operational Kelahiran INSERT policy still lacks a parent-IB ownership check and remains a release blocker.
- Vercel preview created and verified READY for exact branch commit `6a27075a6bddddcf0018ef17e68b165dda780e29`: https://kibar-lite-owwunp6ap-unto22unti29-4154.vercel.app/
- Netlify has no Deploy Preview for `feature/kibar-8.0-integration`. The latest available Netlify preview belongs to `ops/telegram-issue-coordination`; production deployment was skipped due account credit usage. Available Netlify tools expose read-only deploy inspection and production publishing, not a safe branch-preview trigger or branch-deploy setting update. No production publish was attempted.
- GitHub Actions run #26 passed on the earlier validator commit. No workflow run was returned for latest validator commit `6a27075a6bddddcf0018ef17e68b165dda780e29`; therefore the latest validator change is not yet CI-verified and must not be represented as passed.
