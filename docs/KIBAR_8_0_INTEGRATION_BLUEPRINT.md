# KIBAR Lite 8.0 Integration Blueprint

Status: EXECUTION BASELINE — 2026-12-16  
Owner: Project Owner / Single Lead Engineer  
Repository: unto22unti29-sketch/kibar-lite

## 1. Non-negotiable product outcome

KIBAR Lite 8.0 is a client-testable, writable application. Preserve the approved Kodeks 1.0 Simulation UI, navigation, modules and user journeys as closely as possible, while replacing every mock/in-memory data path with the existing KIBAR Lite Supabase backend. A deployed preview is not accepted as complete until real authentication, role enforcement, persistence and core workflows pass end-to-end tests.

## 2. Protected foundation and deployment

- Backend project: Supabase project `ulrkpktdtchsrcdoevum` (KIBAR Lite).
- Protected reference: PR #6, branch `feature/reproduction-automation-rules`, commit `c0aac700096b56222dc6aaeacdfd38d7fa4678df`.
- Protected reference deployment: Netlify Deploy Preview #6, `https://deploy-preview-6--kibar-lite.netlify.app/`.
- Integration branch: `feature/kibar-8.0-integration`, created from the exact PR #6 commit.
- The integration branch must receive its own isolated preview. Do not overwrite PR #6, publish to the production Netlify alias, merge to main, or change production Supabase schema/data without separate approval.

## 3. Verified baseline facts

- Supabase project exists and reports ACTIVE_HEALTHY.
- 15 public tables were observed; all had RLS enabled.
- Four active Edge Functions were observed: register-staff, superadmin-create-account, admin-delete-staff, admin-update-account.
- PR #6 frontend initializes Supabase directly against `https://ulrkpktdtchsrcdoevum.supabase.co`; Netlify site environment-variable listing returned no variables. This is a code-level link, not proof that every deployed browser session is operational.
- PR #6 currently uses profiles, kibar_audit_logs, kibar_repair_queue, inseminations, pkb_records, birth_records, kibar_villages and kibar_spam_items.
- `animals` exists but PR #6 frontend usage inspected so far does not establish it as the canonical identity source for all livestock search/history flows.
- Five `kibar_qa_*` tables have RLS enabled but no policies in the inspected inventory; do not expose them to ordinary client roles without an explicit policy design.
- A synthetic authenticated PETUGAS context passed a transactional IB insert and a PKB insert against an eligible existing IB. Those transactions were rolled back. A combined PKB/Kelahiran test hit an RLS denial; the exact failing statement/policy still requires isolation. No password login or full browser E2E test has yet been evidenced.

## 4. UI source of truth

Use the approved `feature/simulasi-codex-1.0` branch as the UI/feature reference only. Its `index.html` is the current single-file application source (179 KB at inspection); `simulasi/mock-supabase.js` is a synthetic in-memory adapter and must not be shipped as the production/demo data adapter.

Preserve the UI and feature inventory from that branch. Before porting, inventory every screen, action, role gate, table read/write, RPC call, local mock dataset and export. Do not silently drop a screen or replace a working workflow with a placeholder.

## 5. Integration architecture

- Keep the existing Supabase project and its current auth/data model as the backend foundation.
- Introduce a small typed/centralized data-access layer (Supabase client + domain repositories) so UI components do not call mock data directly.
- Keep public browser configuration limited to the Supabase project URL and publishable/anon key. Never place service-role keys, database passwords or privileged tokens in frontend code, Netlify public variables, commits or logs.
- Use Supabase Auth for actual accounts; resolve role and approval from `profiles` on every authenticated session. Enforce authorization in RLS/Edge Functions, not only hidden UI buttons.
- Map UI modules to existing domain tables/RPCs first. Prefer compatible existing schema/functions; propose additive, reversible migrations only for proven gaps. No destructive schema changes.
- Keep the `animals` identity decision explicit: reconcile whether it is canonical or derived from IB records before implementing search, profile and history.
- Keep IB, PKB and birth workflows transaction-safe and idempotent. Verify actual foreign keys, required fields, status enums, trigger behavior and RLS policies before coding each mutation.
- Keep QA fixtures separate from client demo records. Do not create or alter live records merely to make an automated test pass.

## 6. Feature-to-backend mapping (initial)

| UI domain | Existing backend candidate | Integration requirement |
|---|---|---|
| Login, profile, role, approval | auth.users, profiles | Real password login; role + approval gate; session refresh/logout |
| User/staff management | profiles + four Edge Functions | Validate authorization, input validation and function contracts |
| IB | inseminations | Confirm required columns, ownership, district/village filtering, write/update rules |
| PKB | pkb_records + inseminations | Confirm manual/automatic paths, permitted statuses, relation and RLS |
| Kelahiran | birth_records + inseminations | Resolve RLS denial and exact schema/ownership rules before write |
| Livestock search and history | animals + inseminations + pkb_records + birth_records | Decide canonical animal identity and consistent joins/search |
| Village selectors | kibar_villages | Verify active rows, district keys, ordering and uniqueness |
| Audit | kibar_audit_logs | Confirm event coverage and append-only permissions |
| Repair queue | kibar_repair_queue | Map screens and permitted transitions |
| Spam/recovery | kibar_spam_items + RPCs | Verify role restrictions, restore/delete behavior and audit trail |
| Reports/export | domain tables | Ensure role-scoped queries and accurate totals |
| QA screens/fixtures | kibar_qa_* | Isolate from normal users; define policies before use |

## 7. Execution sequence

1. Freeze baseline references and capture branch/commit/deployment metadata.
2. Inventory Kodeks UI and every mock adapter method/action.
3. Inspect exact schemas, constraints, triggers, RPC definitions, grants and RLS policy expressions for every mapped table.
4. Build a mapping matrix from each mock method to a real repository query/mutation/RPC.
5. Implement real Auth/session/profile adapter and role gates.
6. Implement domain adapters in order: villages/reference data, IB, PKB, birth, animals/search/history, staff/admin, audit/repair/spam, reports.
7. Add only minimal additive migrations when a verified gap cannot be solved in application code. Run migrations on isolated staging first; production migration requires explicit approval.
8. Add automated tests for role access, ownership, CRUD, relationship integrity, invalid transitions, idempotency and unauthorized access.
9. Deploy the integration branch to an isolated preview without changing PR #6 or the production site alias.
10. Perform browser E2E with dedicated demo accounts and synthetic demo data. Confirm persistence after reload and isolation between roles.
11. Publish evidence and a release gate report. Client handover only after all critical workflows pass.

## 8. Release gates

- UI parity: every approved Kodeks screen/action is present and connected.
- Auth: real login/logout/session recovery works for intended demo roles.
- Security: RLS and server-side authorization prevent cross-role/cross-owner access.
- Data: IB, PKB, birth, livestock search/history and reports persist correctly.
- Reliability: no duplicate writes on retries; errors are visible and recoverable.
- Deployment: isolated preview works on mobile/tablet/desktop; PR #6 baseline remains unchanged.
- Evidence: screenshots, test logs, commit SHA, deployment ID and test-account role matrix are recorded.

## 9. Explicit non-actions

Until separately approved: no merge to main; no overwrite of PR #6; no replacement of active client/demo URL; no production migrations; no bulk data edits/deletions; no service-role secret exposure; no staff delegation. Existing production data is not a QA fixture.

## 10. Current blockers to clear first

1. Netlify environment configuration is empty while PR #6 embeds its Supabase endpoint and publishable key in the frontend; determine the safe public-key configuration and deployment scope before changing it.
2. The exact RLS rule causing the combined PKB/Kelahiran test denial must be isolated with minimal reversible test cases.
3. Resolve `animals` as canonical identity vs legacy/derived records.
4. Confirm the approved simulation UI branch is the intended final source snapshot and enumerate its actual screens/actions before porting.
