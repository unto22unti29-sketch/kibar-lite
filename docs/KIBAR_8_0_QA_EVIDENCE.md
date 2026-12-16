# KIBAR Lite 8.0 — QA Evidence & Integration Gaps

Inspection date: 2026-12-16  
Branch: `feature/kibar-8.0-integration`  
Latest inspected commit: `67d9e8e12bd375abb335a147d0a51f4acf9a5546`  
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
- The three spam RPCs are SECURITY DEFINER and executable by authenticated users, but each function performs internal profile/role checks.

## Confirmed gaps / risks

1. **Livestock identity link is incomplete.** The schema contains `public.animals` and nullable FK `inseminations.animal_id -> animals.id`, but the current IB form inserts an IB row without setting `animal_id`. The search/history UI currently derives animal cards from `inseminations`, not the canonical `animals` table. Do not silently invent a deduplication strategy; define identity matching and migration/backfill rules first.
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

1. Decide canonical livestock identity and implement safe `animals` ↔ `inseminations` linkage.
2. Resolve and prove PKB and Kelahiran RLS behavior per role using isolated synthetic test identities/data.
3. Review public PETUGAS registration policy and Edge Function abuse controls.
4. Verify the IB→PKB→Kelahiran scheduler source and idempotency/catch-up behavior.
5. Obtain an isolated Netlify deploy preview for this integration branch.
6. Run role-based browser E2E with synthetic demo accounts/data; verify persistence after reload and access isolation.
7. Only then mark the demo ready for client use.
