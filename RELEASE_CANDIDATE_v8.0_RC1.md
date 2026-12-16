# KIBAR Lite v8.0 — Release Candidate 1

**Status:** HOLD — RC CI checks passed; not approved for production client data entry.  
**Candidate branch:** `release/v8.0-rc.1`  
**Source branch:** `feat/animal-identity-genealogy-v8`  
**Source commit:** `65ebfdc9ca6be665c1925be163f323afa5edcdca`  
**Database:** Supabase project `ulrkpktdtchsrcdoevum` (active operational project; no isolated staging database available).

## Scope and preservation rules

- This RC branch is isolated from `main`, PR #6, and the approved Beta baseline PR #6.
- It snapshots the v8 genealogy QA implementation and write-boundary changes from PR #35.
- Do not apply the operational genealogy migration to the active database as part of this RC.
- Do not run write-path QA against operational tables or real client accounts.
- Do not enable the Peternak role for this release candidate.
- No production promotion, merge to `main`, or destructive database action is authorized by this candidate.

## Verified at candidate creation

- PR #35 is open, Draft, and unmerged; source commit is the SHA recorded above.
- PR #6 remains open, Draft, and unmerged at `c0aac700096b56222dc6aaeacdfd38d7fa4678df`.
- Vercel deployment for the source commit is READY (this is the source QA preview, not a deployment of the RC branch).
- RC-specific GitHub Actions push run #3 (`49699563191`) passed all 3 jobs: JavaScript/SQL validation, synthetic PostgreSQL integration, and Playwright browser smoke.
- RC-specific GitHub Actions pull-request run #4 (`49699572697`) passed all 3 jobs with the same coverage.
- The Vercel project has no Git repository connection and no project environment variables. A direct GitHub-source preview deployment was created for RC commit `44b62becedcc901c5d413d52166954af07d9b343`: `kibar-lite-genealogy-39t6vyn4c-unto22unti29-4154.vercel.app` (READY). Project-level SSO protection is enabled; access is not public.
- The frontend still contains the operational Supabase project URL and publishable key. RC preview code now detects Vercel deployments and Netlify deploy-preview hosts and fails closed before any Supabase request; it also displays a UI-only notice. A Playwright test was added to assert the Supabase client receives a 403 without an outbound request. This is a protective browser guard, not a substitute for database-side isolation.
- Current Supabase account inventory shows two active projects (KIBAR Lite and Sambel Kentir Demo Client) and one inactive Sambel Kentir POS project. There is no spare active staging project; do not repurpose either Sambel Kentir project.
- Supabase migration history includes the QA genealogy and permission-hardening migrations through `20261216015921`.
- Previous operational row-count verification: 91 IB, 8 PKB, 2 Kelahiran; no operational rows were modified during that verification.
- QA genealogy tables were previously verified empty; operational `animals` table was previously verified empty.

## Release blockers — must close before production

1. **Database isolation:** the frontend hardcodes the active Supabase project URL and publishable key. The RC preview now blocks all Supabase traffic on Vercel and Netlify deploy-preview hosts, so it is UI-only; this guard does not provide database-side isolation. Do not enable client data entry. Provision an isolated QA/staging database or redesign and verify strict server-side isolation before any client access.
2. **Migration provenance:** historical migrations `20261215160937`, `20261215164450`, `20261215164522`, and `20261216010601` are recorded in the active database but their complete source artifacts are not all present on the candidate branch. Reconcile from authoritative source; do not recreate by guesswork.
3. **Operational schema migration:** `20261216100000_kibar_animal_identity_genealogy_v8.sql` has not been approved/applied to the active database. Review, test on disposable PostgreSQL, and prepare rollback before any production application.
4. **Legacy identity mapping:** operational `animals` previously contained zero rows while legacy IB/PKB/birth records existed. Do not infer animal identity or parentage from names; provide reviewed/manual reconciliation.
5. **Reproduction scheduler:** daily 00:05 WIB IB→PKB→Kelahiran automation, catch-up, idempotency, newest-IB priority, manual PKB handling, audit trail, and timezone behavior have not been proven end-to-end. Existing Spam purge cron is separate and must remain unchanged.
6. **Authenticated workflow testing:** successful browser smoke tests are not proof of authenticated end-to-end create/edit/correction flows. Complete those tests only in isolated QA with test identities and synthetic data.
7. **Security review:** Supabase advisors still report 13 authenticated-executable SECURITY DEFINER functions and leaked-password protection disabled. Review each function's authorization/ownership checks and enable the Auth protection setting before production.
8. **Backup and recovery:** verify a complete off-platform backup and perform a restore rehearsal in an isolated target. A table snapshot or Auth inventory is not a complete recovery backup.
9. **Registration/CORS:** verify Petugas registration Edge Function behavior and exact allowed origins for the intended client host; do not widen CORS to wildcard.
10. **Release operations:** verify role matrix, session persistence/expiry, monitoring/alerts, deployment rollback, and client onboarding on the final release domain.

## Acceptance gates

- [x] Earlier RC commit passed push and pull-request CI (3/3 jobs each).
- [ ] Latest preview-guard test revision passes full CI (push run #10 is still running; Playwright/PostgreSQL jobs not yet complete).
- [ ] Isolated staging environment and synthetic dataset are ready (not currently available).
- [ ] All migrations are reproducible from tracked source files on a clean database.
- [ ] Database/RPC authorization tests pass for each role and cross-user access.
- [ ] IB, manual PKB, birth, corrections, audit, and idempotent scheduler pass end-to-end tests.
- [ ] Petugas registration and all permitted roles pass authenticated tests; Peternak remains disabled.
- [ ] Backup restore rehearsal passes with documented recovery point and recovery time.
- [ ] Security advisor findings are remediated or explicitly risk-accepted by the owner.
- [ ] Client UAT and rollback procedure are signed off.
- [ ] Production promotion is separately authorized.

## Release decision

**Current decision: HOLD.** This branch is a traceable v8.0 RC snapshot for continued validation, not a production-ready release. A successful Vercel build or UI smoke test alone must never be interpreted as production approval.
