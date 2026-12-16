# KIBAR Lite 8.0 — Fast Track Staging Scope

Status: implementation plan derived from the current `demo/v8-staging-reconciliation` branch and the live isolated staging project's catalog on 2026-12-16.

## Guardrails
- Target database: `kibar-lite-demo-staging` (`lziabmwnnpfzzleiujdz`) only.
- Production project `ulrkpktdtchsrcdoevum` remains read-only.
- Do not copy operational rows or Auth users from production.
- Do not expose service-role/secret keys in the browser or public Vercel variables.
- Do not change `main`, approved Beta PR #6, or Sambel Kentir.
- Peternak stays inactive for this client demo.

## Verified starting point
- Staging is ACTIVE_HEALTHY.
- Staging public schema currently has zero tables and migration history is empty.
- The current app still hardcodes the production Supabase URL and a publishable key.
- The app's preview fetch guard deliberately blocks auth and database traffic on Vercel/Netlify preview hosts. It must not simply be removed.
- The UI uses operational tables (`profiles`, `inseminations`, `pkb_records`, `birth_records`, `kibar_audit_logs`) in several dashboard/search/admin paths.
- The dedicated isolated IB path calls `kibar_qa_create_ib_v2`; genealogy QA calls `kibar_qa_list_animals` and `kibar_qa_confirm_birth`.
- The existing QA genealogy migration depends on `profiles`, `kibar_qa_ib_records`, and `kibar_qa_birth_records`, which are not yet present in staging.
- A historical branch contains an earlier isolated QA IB migration, but its RPC is the older `kibar_qa_create_ib` contract and does not alone satisfy the current UI.

## Fast-track implementation scope
Build a dedicated staging-only data layer rather than cloning the production schema wholesale.

### Slice A — authentication and profile bootstrap
- Create only the minimum profile/role model needed by SUPERADMIN, ADMIN, and PETUGAS.
- Do not trust `raw_user_meta_data` for role assignment.
- New self-registrations, if enabled at all, must remain PENDING and non-privileged.
- Provision demo staff through a trusted server-side/admin path; no service-role key in browser code.
- Keep Peternak disabled.

### Slice B — isolated QA transactions
- Create QA-only IB, PKB, and birth records with JSONB payloads, actor ownership, timestamps, and explicit foreign keys.
- Use authenticated RPCs for writes; verify `auth.uid()`, approved profile role, input shape, and ownership on every call.
- Keep QA tables inaccessible to anon and deny direct table writes to authenticated clients.
- Make birth confirmation idempotent and preserve explicit mother/calf identity linkage.
- Do not fabricate real PKB examination results or actual births through scheduled automation.

### Slice C — app integration
- Replace hardcoded production Supabase configuration with build-time staging configuration.
- Fail closed if staging URL/publishable key are absent or if host is not the dedicated demo deployment.
- Keep the current preview guard active on all other previews.
- Route demo dashboard, search, edit, and transaction screens to the QA data layer; do not leave hidden reads/writes to production tables.
- Only after end-to-end tests pass, publish a dedicated Vercel demo URL.

## Acceptance gates
1. Staging migration history and catalog show only intended QA objects.
2. No request from the demo browser targets production Supabase.
3. SUPERADMIN, ADMIN, PETUGAS can authenticate; Peternak cannot enter.
4. Cross-user access is denied for PETUGAS.
5. IB → PKB → Kelahiran can be created, listed, edited where allowed, and remains after refresh.
6. Birth confirmation and genealogy linkage are idempotent.
7. Negative RLS/RPC tests pass.
8. No production migration, data mutation, or merge to main occurs.

## Known blocker to resolve before the first staging migration
The current app has broad dependencies on the operational `profiles`, `inseminations`, `pkb_records`, and `birth_records` tables. The fast-track branch must first route all client-demo paths to the isolated QA tables/RPCs. Applying only the historical QA IB migration would leave the app partially connected and is not an acceptable demo.
