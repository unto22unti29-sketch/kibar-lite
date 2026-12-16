# KIBAR Lite 8.0 — Architecture Blueprint (Work Cycle 03)

**Staff:** S01 — Architecture & Forensic Audit Engineer  
**Work cycle:** WC03  
**Status:** DESIGN BLUEPRINT COMPLETE — OWNER/LEAD ARCHITECTURE DECISIONS AND IMPLEMENTATION GATES PENDING  
**Authority:** STRICT READ-ONLY. This document is architecture analysis and documentation only. It does not authorize coding, branch/PR changes, login, registration, transactions, SQL, migrations, Auth provisioning, database/data access, deployment, secrets, or configuration changes.  
**Repository evidence scope:** `unto22unti29-sketch/kibar-lite`  
**Reference source revision examined:** `1afec92eca0878a9a9cc16353babbc360757c4f3`

---

## 1. Executive architecture position

KIBAR Lite 8.0 should be delivered as a **clean rebuild around approved business behavior and explicit contracts**, not as a technical continuation or wholesale copy of the inspected legacy frontend. The legacy application is useful as a behavioral/structural reference for workflow discovery, terminology, and navigation expectations. It is not evidence that its implementation, schema, authorization model, or current deployment are production-safe or technically fit for 8.0.

Recommended target shape:

- **Frontend:** responsive, role-aware web application with explicit route definitions, shared design system, feature modules, typed service interfaces, centralized auth/session state, and no client-side authority over permissions.
- **Backend:** server-enforced application boundary for authentication context, authorization, domain operations, validation, idempotency, audit, and transactional workflows.
- **Data:** relational domain model organized around immutable animal identity and separate IB, PKB examination, reminder/follow-up, birth event, calf, ownership, and audit entities.
- **Automation:** scheduler/worker invokes idempotent domain commands; automation creates administrative reminders, never clinical results or unobserved real-world events.
- **Deployment:** immutable, traceable candidate builds with separate development, isolated QA/staging, and client-demo environments. A stable client URL must be mapped to an explicitly approved release/deployment and must not point at a developer preview or Production data by accident.
- **Security:** every protected request revalidates trusted server-side role, active/approval state, and data scope. UI navigation is presentation only.

This is a **target architecture recommendation**, not an implemented or runtime-verified system.

## 2. Evidence standard and confidence vocabulary

Every statement in this blueprint uses one of these categories:

| Label | Meaning |
|---|---|
| **VERIFIED-SOURCE** | Directly observed in immutable repository source at a named commit/blob. Proves source content only. |
| **VERIFIED-CONTROL-PLANE** | Directly observed from deployment/repository metadata. Does not prove public route reachability or app behavior. |
| **HISTORICAL-REPORT** | Earlier staff report or Issue comment. Evidence is attributed to its report and not silently promoted to a fresh independent observation. |
| **OWNER-APPROVED** | Product/business decision explicitly approved by Owner/L00 and cited. Approval does not authorize implementation or testing. |
| **PROPOSED-TARGET** | Recommended design for KIBAR 8.0; requires L00/Owner approval before becoming a build contract. |
| **INFERENCE** | Reasonable conclusion from multiple facts; not a directly observed behavior. |
| **UNKNOWN** | Available evidence does not establish the claim. |
| **BLOCKED** | A specific verification was attempted or is unavailable under the approved boundary; no claim is made beyond the observed failure. |
| **TBD-OWNER** | Product/security/hosting decision requiring an explicit Owner/L00 decision. |

### Key limitations

- A source call to Supabase/Auth/RPC is not proof that the deployed endpoint exists, is secure, or succeeds.
- Vercel deployment `READY` is a control-plane state, not proof of public reachability, correct runtime behavior, or client acceptance.
- Frontend role menu visibility is not backend authorization.
- RLS enabled does not prove policies/grants/function ACLs are complete or safe.
- A migration ledger entry is not a substitute for its exact tracked source and immutable provenance.

## 3. Provenance: repository, source, branch, commit and deployment

### 3.1 Repository and source identity

| Item | Evidence | Classification |
|---|---|---|
| Repository | `unto22unti29-sketch/kibar-lite` | VERIFIED-CONTROL-PLANE |
| Repository visibility/default branch | Public; default branch `main` at inspection | VERIFIED-CONTROL-PLANE |
| Examined reference commit | `1afec92eca0878a9a9cc16353babbc360757c4f3` | VERIFIED-SOURCE |
| Commit message/date | “Bound location filter wait when opening linked records”; created 2026-12-14T12:20:08Z | VERIFIED-SOURCE |
| Reference branch in deployment metadata | `fix/kibar-responsive-svg-banners-demo-c` | VERIFIED-CONTROL-PLANE |
| Main entry source | `index.html`; blob `49af50a2b2981d5a6c4b3c56d2f6ac8e91bf7265` | VERIFIED-SOURCE |
| Petugas entry source | `petugas/index.html`; blob `898fb584aa9de167415293d6597e9f37c8e38980` | VERIFIED-SOURCE |

Commit diff reviewed: latest change bounded an asynchronous village-option wait to 30 attempts when opening a linked PKB record. This is a narrow UI reliability change; it does not establish overall application quality or readiness.

### 3.2 Deployment metadata

| Item | Value | Classification |
|---|---|---|
| Vercel project | `kibar-lite` | VERIFIED-CONTROL-PLANE |
| Project ID | `prj_PLdG5DvqJBvBcOwEIlPUH8T8rfeO` | VERIFIED-CONTROL-PLANE |
| Deployment ID | `dpl_wdkCjwMg3qDUYhPerYs2fVGrKado` | VERIFIED-CONTROL-PLANE |
| Deployment URL | `https://kibar-lite-n5ydxf0na-unto22unti29-4154.vercel.app/` | VERIFIED-CONTROL-PLANE |
| Petugas path | `/petugas/` | VERIFIED-SOURCE route; runtime reachability UNKNOWN |
| Deployment state | `READY` | VERIFIED-CONTROL-PLANE |
| Created | 2026-12-14T12:20:18.187Z | VERIFIED-CONTROL-PLANE |
| Git ref/SHA | `fix/kibar-responsive-svg-banners-demo-c` / `1afec92eca0878a9a9cc16353babbc360757c4f3` | VERIFIED-CONTROL-PLANE |
| Alias | `kibar-lite-git-fix-kibar-responsive-sv-ffec3b-unto22unti29-4154.vercel.app` | VERIFIED-CONTROL-PLANE |
| Deployment target | `null` | VERIFIED-CONTROL-PLANE; target environment UNKNOWN |

### 3.3 Anonymous reachability status

**BLOCKED — not runtime-verified.** Previous S01 inspection through web open and container HTTP/DNS path did not produce a usable anonymous HTTP response. DNS resolution failed in the container path; web inspection returned inaccessible/internal errors. L00 separately reported failure through its own inspection path. The same failed path was not repeated during WC03.

Not established: HTTP status, final redirect URL, TLS/headers, required asset status, runtime JS errors, viewport rendering, or unauthenticated route output. These failures do **not** establish that the deployment is down.

Evidence reports:
- S01 WC01: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7767638343
- S01 WC02: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7767881102
- S01 WC02 follow-up: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768563196
- S01 WC03 progress pulse: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7771925429

## 4. Legacy application architecture map (reference, not target)

### 4.1 Entry points and routes

**VERIFIED-SOURCE at commit `1afec92...`:**

| Entry | Source | Structural role |
|---|---|---|
| General app | `/` → `index.html` | Main SPA shell/login/application |
| Petugas portal | `/petugas/` → `petugas/index.html` | Dedicated Petugas entry shell |

The main HTML source contains 13 page IDs/sections:

| Page ID | Interpreted module | Evidence status |
|---|---|---|
| `home` | Home/dashboard | VERIFIED-SOURCE |
| `ib` | Input/manage Inseminasi Buatan | VERIFIED-SOURCE |
| `pkb` | PKB examination | VERIFIED-SOURCE |
| `birth` | Kelahiran | VERIFIED-SOURCE |
| `records` | Records/operational data | VERIFIED-SOURCE |
| `reports` | Reports | VERIFIED-SOURCE |
| `animals` | Livestock/animal identity and search | VERIFIED-SOURCE |
| `staff` | Staff management | VERIFIED-SOURCE |
| `users` | User/account management | VERIFIED-SOURCE |
| `create` | Account/request creation | VERIFIED-SOURCE |
| `approvals` | Approval management | VERIFIED-SOURCE |
| `repair` | Repair/reconciliation queue | VERIFIED-SOURCE |
| `spam` | Spam/abuse review | VERIFIED-SOURCE |

The source uses internal page sections and a `showPage(name)`-style navigation mechanism, consistent with an SPA-style single-document app. These IDs are not independently verified HTTP routes. The exact page visibility, menu presentation by role, deep-link semantics, and browser history behavior are UNKNOWN at runtime.

### 4.2 Legacy role map

| Role | Source-observed entry/behavior | Target policy treatment |
|---|---|---|
| SUPERADMIN | Main entry; email/password path | Active candidate role; privileged operations must be explicit and audited |
| ADMIN | Main entry; normalized WhatsApp alias/password path | Active candidate role; geographic/data scope must be server-enforced |
| PETUGAS | Dedicated `/petugas/` source and WhatsApp alias/password path | Active candidate role; assignment/scope and approval enforced server-side |
| PETERNAK | Hidden/disabled in inspected source UI | INACTIVE until explicit Owner activation; no account provisioning or route access by inference |

Auth source observations include `signInWithPassword`, `getSession`, profile lookup by Auth UID, role and approval checks, and calls to account lifecycle functions. These are source-level facts only. The role/status lifecycle, actual permissions and deployed enforcement require S02/S03 authoritative evidence and Owner decisions.

### 4.3 Legacy navigation/feature relationship

Source-level workflow interpretation:

- Home/navigation → IB, PKB, Birth, Records, Reports, Animals.
- IB event → later PKB context/search → PKB examination outcome → follow-up/birth context.
- Animal search/records can open linked operational contexts, including a linked PKB action.
- Staff/Users/Create/Approvals expose account lifecycle or management functions.
- Repair and Spam represent exception/abuse/quality operations.

This is a structural interpretation of the legacy source inventory, not a verified user journey. Do not infer that all role-navigation combinations are approved.

## 5. Frontend-to-backend evidence map (legacy)

### 5.1 Source references observed

| Frontend capability | Observed backend/data reference | Evidence level | Runtime status |
|---|---|---|---|
| Authentication/session | Supabase Auth `signInWithPassword()`, `getSession()` | VERIFIED-SOURCE | UNKNOWN |
| Profile/role gate | `profiles`, Auth UID linkage, role/approval checks | VERIFIED-SOURCE | Enforcement UNKNOWN |
| IB | `inseminations` | VERIFIED-SOURCE | Persistence UNKNOWN |
| PKB | `pkb_records` | VERIFIED-SOURCE | Persistence UNKNOWN |
| Birth | `birth_records` | VERIFIED-SOURCE | Persistence UNKNOWN |
| Locations | `kibar_villages` | VERIFIED-SOURCE | Completeness/currentness UNKNOWN |
| Audit | `kibar_audit_logs` reference | VERIFIED-SOURCE | Completeness/immutability UNKNOWN |
| Repair | `kibar_repair_queue` | VERIFIED-SOURCE | Runtime UNKNOWN |
| Account onboarding | `register-staff` | SOURCE call/HISTORICAL deployed evidence from S03 | Unsafe/unverified staging finding; do not reuse without remediation |
| Superadmin account creation | `superadmin-create-account` | VERIFIED-SOURCE call | Deployed provenance/security UNKNOWN |
| Admin account update/delete | `admin-update-account`, `admin-delete-staff` | VERIFIED-SOURCE call | Deployed provenance/security UNKNOWN |
| Spam operations | Source section exists; exact backend binding not established in this audit | UNKNOWN | UNKNOWN |

### 5.2 Staging backend evidence and blockers (attributed to S03)

S03 reports read-only staging evidence for Supabase project `kibar-lite-demo-staging`, ref `lziabmwnnpfzzleiujdz`, region `ap-southeast-1`, status `ACTIVE_HEALTHY`, PostgreSQL 17. The report identifies seven public tables with RLS enabled and zero reported rows: `profiles`, `kibar_qa_animals`, `kibar_qa_ib_records`, `kibar_qa_pkb_records`, `kibar_qa_birth_records`, `kibar_qa_animal_parentage`, and `kibar_registration_attempts`. Migration ledger reported four versions:
- `20261216080143 kibar_v8_fast_track_qa_core`
- `20261216080156 kibar_v8_fast_track_profile_read_policy`
- `20261216085100 kibar_v71_petugas_auth_staging`
- `20261216085441 kibar_v71_auth_profile_trigger_staging`

S03 reports source/ledger mismatches, a `register-staff` Edge Function with `verify_jwt=false`, and a trigger pattern that trusts client-controlled `requested_role` metadata and can approve PETUGAS. Treat these as **HISTORICAL-REPORT from S03**, not a new independent S01 runtime test. This is a critical warning: do not use the reported staging account-provisioning path for a client demo until exact source, grants/ACLs, caller authorization, trigger behavior and negative tests have been reviewed and remediated by the responsible owners.

RLS enabled on a table does not, alone, prove safe policies/grants or RPC access. No SQL, Auth, RPC, Edge Function invocation, or data read was performed by S01.

Relevant Issue evidence:
- S03 initial backend audit: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7766279622
- S03 later staging metadata reconciliation: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7771058254
- S02 auth security blueprint report: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7770268101

## 6. Owner-approved business behavior translated into architecture constraints

D01–D08 are **OWNER-APPROVED** in L00/Owner comment #7768546915 and are specified by S04/S06. Their approval does not authorize implementation or testing.

| Decision | Domain invariant | Architecture consequence |
|---|---|---|
| D01 — PKB reminder | Automation may create a due reminder/task, never a clinical PKB result | Separate reminder/task model from PKB examination/result; scheduler calls reminder service only |
| D02 — Manual PKB | POSITIF/NEGATIF is recorded by authorized examiner after real examination; correction audited | Manual command with actor/role, examination date, outcome validation, audit and controlled correction |
| D03 — Birth follow-up vs actual birth | Follow-up is not a birth event; actual event is human-reported and then confirmed | Separate follow-up task, birth report/event, confirmation workflow |
| D04 — Permanent animal identity | Immutable internal UUID; names/owner/location are attributes | Animal aggregate keyed by UUID; external identifiers are secondary, scoped aliases |
| D05 — Verified ownership | Peternak visibility requires verified profile/farmer relationship, never name matching | Explicit profile↔farmer ownership/assignment relation enforced on server and data queries |
| D06 — Repeated IB | Every IB is a distinct event/cycle, including same-day repeats | IB event is append-oriented with distinct identity; idempotency key distinguishes retry from genuinely new event |
| D07 — Multiple calves | A birth event may have one or more independently identified calves | Birth event parent with 1..N calf entities and individual parentage links |
| D08 — Confirmed birth correction | Confirmed birth locked; correction privileged, reasoned, audited, history preserved | State-machine guard plus explicit correction command and append-only audit/version history |

### Core domain relationships (PROPOSED-TARGET)

- Farmer/holding ↔ Animal: explicit verified ownership/assignment history; one animal has a stable UUID independent of names/location.
- Animal → IB Event: one animal can have many distinct IB cycles.
- IB Event → PKB Reminder: zero or one/many reminder records as policy decides; each reminder references the exact cycle.
- IB Event → PKB Examination: manually recorded result references the specific examined cycle.
- IB Event/eligible outcome → Follow-up Task: administrative task with due/overdue/closed status; not a clinical fact.
- Birth Event → Calf: one birth event has one or more calf records; each calf has its own UUID.
- Calf → Parentage: individual mother/father/lineage references where known and approved.
- Every privileged correction/state transition → Audit Event with actor, action, entity, before/after, reason, timestamp and correlation/request ID.

The final multiplicity, nullable fields, retention, status enums and ownership cardinality are data-contract decisions for S03/S04/L00; this blueprint intentionally does not define SQL schema.

## 7. KIBAR 8.0 target architecture (clean rebuild)

### 7.1 Logical component view

```text
Client Browser
  |
  v
Stable Client Demo URL / Web Frontend (CDN + immutable build)
  |-- Public shell / Login
  |-- Role-aware route registry and navigation
  |-- Feature modules (Dashboard, Livestock, IB, PKB, Follow-up, Birth,
  |                    Reports, User/Staff Admin, Exceptions)
  |-- Auth/session client (token lifecycle only; not permission authority)
  |-- Typed API client + request/correlation IDs
  |
  | HTTPS + bearer token where required
  v
Trusted Application Boundary (server-side APIs / Edge Functions)
  |-- Authentication context resolver (JWT -> Auth subject)
  |-- Authorization policy service (trusted profile, active status, scope)
  |-- Domain command/query handlers
  |-- Validation + idempotency + transaction coordination
  |-- Scheduler/worker entry points
  |-- Audit/event writer
  |
  v
Relational Database
  |-- Profiles, roles, status, assignments
  |-- Farmers/holdings/ownership
  |-- Animals (permanent UUID)
  |-- IB events and PKB examinations
  |-- Reminders/follow-up tasks
  |-- Birth events, calves and parentage
  |-- Audit events, idempotency records, job execution ledger
  |
  +--> Observability (sanitized logs, metrics, correlation IDs)
  +--> Scheduled worker / cron (retry-safe and catch-up capable)
```

### 7.2 Frontend layers

**PROPOSED-TARGET:**
1. **Application shell:** responsive layout, global error boundary, offline/network indicator, loading/empty/error states.
2. **Route registry:** explicit named routes, route guards for UX, deep-link/refresh behavior, role-aware menu configuration generated from an approved permission manifest.
3. **Feature modules:** isolated domain-specific pages and components. Avoid one giant HTML/script file or shared mutable global state.
4. **State/query layer:** typed service hooks or equivalent; cache invalidation after writes; no optimistic display of a successful record until authoritative response is received.
5. **API client:** a single transport layer, structured error mapping, abort/timeout handling, correlation ID, token refresh policy and safe retry rules.
6. **Design system:** reusable form fields, data tables, filters, status chips, dialogs, empty/loading/error states, accessible touch targets and tablet landscape patterns.
7. **Telemetry:** sanitized client error reporting only; no credentials, access tokens, personal data or livestock operational fields in logs by default.

Frontend permissions are a usability aid. The server must repeat all sensitive authorization decisions.

### 7.3 Backend layers

**PROPOSED-TARGET:**
1. **Identity adapter:** validate Supabase JWT or other Owner-approved identity-provider token; resolve stable subject.
2. **Principal/profile resolver:** bind Auth UID to one trusted profile; reject missing, mismatched, inactive, unapproved or unknown roles.
3. **Policy layer:** operation-specific role, status, ownership and geography checks. Never accept client-supplied role, approval state, owner ID or trusted assignment.
4. **Application/domain services:** commands and queries grouped by business capability; transaction boundaries explicitly documented.
5. **Persistence adapter:** parameterized DB operations, constraints, foreign keys and narrow RPCs only where justified.
6. **Background processing:** scheduler calculates reminders/tasks only; every job has stable idempotency key, execution record, retry policy and dead-letter/exception visibility.
7. **Audit:** append-oriented event record for sensitive changes and corrections, carrying actor, role, entity, action, before/after summary, reason and correlation ID.
8. **Error contract:** consistent response envelope (S03 proposal): `{ data, error, request_id }`; stable codes such as `UNAUTHENTICATED`, `FORBIDDEN`, `VALIDATION_ERROR`, `CONFLICT`, `NOT_FOUND`, `INTERNAL_ERROR`. Exact response format is subject to API contract approval.

### 7.4 Recommended service boundaries

| Domain module | Core responsibilities | Critical invariant |
|---|---|---|
| Identity & Access | login/session context, profile, status, roles, assignments, account lifecycle | Server resolves role/status from trusted source |
| Geography | district/village catalogue and scope resolution | No browser-provided scope bypass |
| Farmer & Ownership | farmer identity, profile linkage, ownership/assignment | verified relationship, not name matching |
| Livestock | animal identity, search, profile, lineage | immutable UUID; no fuzzy identity merge |
| Insemination (IB) | create/read/correct IB cycles | repeated IB remains a distinct event |
| PKB | reminder and manual examination/result | scheduler cannot create clinical result |
| Follow-up | tasks, due/overdue and disposition | task is not an observed event |
| Birth & Calves | report, confirm, multiple calves, parentage | birth event separate from calf identity; D08 guarded corrections |
| Reports | authorized aggregations/exports | report scope follows same policy as source records |
| Administration | staff/user provisioning, approval, offboarding | privileged, server-authorized and audited |
| Exceptions & Audit | repair queue, reconciliation, abuse review, immutable history | no silent data rewrite |

These are logical boundaries; they need not become separately deployed microservices. **Recommendation:** start with a modular monolith / cohesive server application plus worker process, not microservices, unless measured scale or team boundaries prove a need. This reduces operational complexity while preserving clear contracts.

## 8. Target roles, navigation and page map

### 8.1 Role lifecycle

| Role | Baseline status | Recommended architecture treatment | Approval |
|---|---|---|---|
| SUPERADMIN | Active candidate in reference | Global administration only through explicit privileged policies and audit | Role exists in reference; exact action set needs L00 policy |
| ADMIN | Active candidate in reference | Region-assigned administration; exact scope and approvals are policy-driven | TBD-OWNER for detailed grants |
| PETUGAS | Active candidate in reference | Field operations limited to approved assignment/region/records | TBD-OWNER for detailed grants and onboarding workflow |
| PETERNAK | Hidden/disabled in reference | Inactive / not provisionable until explicit activation | Must remain disabled pending Owner decision |

S02's security blueprint recommends trusted profile lookup by Auth UID and server-side role/status enforcement. It also treats PETERNAK as inactive and favors restrictive provisioning pending explicit Owner rules. See S02 report #7770268101 and S02 artifact branch/commit noted in Section 11.

### 8.2 Target page/route inventory (PROPOSED-TARGET)

Route names below are conceptual suggestions, not existing route implementations.

| Target route | Feature/page | Role visibility proposal | Server authorization requirement |
|---|---|---|---|
| `/login` | Login | Anonymous | Auth provider validates credentials; no operational data |
| `/app` | Role-aware dashboard | SUPERADMIN, ADMIN, PETUGAS | Profile and active role resolved server-side |
| `/app/livestock` | Livestock search/list | SUPERADMIN, ADMIN, PETUGAS | Scope/ownership filtered server-side |
| `/app/livestock/:animalId` | Animal details/history | Approved operational roles | Verify animal scope and linked records |
| `/app/ib` | IB list/search | Approved operational roles | Validate actor scope and animal relationship |
| `/app/ib/new` | Record new IB cycle | Approved operational roles | New event UUID; idempotency and domain validation |
| `/app/pkb` | PKB reminders and examination list | Approved roles by policy | Reminder and clinical result are distinct |
| `/app/pkb/:cycleId/examination` | Manual PKB result | Explicitly authorized examiner role | Record only an actual authorized examination |
| `/app/follow-ups` | Follow-up task list | Assigned operational roles | Task scope; cannot imply event occurrence |
| `/app/birth-events` | Birth reports/events | Approved operational roles | Human-observed event; confirmation separate |
| `/app/birth-events/:id/calves` | Calf and parentage list | Approved roles | Multiple calf records, unique individual IDs |
| `/app/reports` | Reports | Role/scope-dependent | Aggregation respects source-data authorization |
| `/app/admin/users` | User/staff management | SUPERADMIN; ADMIN only if Owner grants | Provision/update/offboard through trusted backend |
| `/app/admin/approvals` | Approval queue | Explicitly approved authority | Approval state changed only by authorized actor |
| `/app/admin/exceptions` | Repair/reconciliation | Explicitly approved authority | Audited resolution; no silent overwrite |
| `/app/admin/audit` | Audit viewer | Explicitly approved authority | Read-only and scope-protected |
| `/petugas` or `/app/petugas` | Dedicated Petugas entry/shell | PETUGAS | Same server-side policy as all other routes |
| `/peternak` | Future Peternak portal | None while inactive | Must not be provisionable/reachable before Owner activation |

Route structure and naming must be finalized by S05/L00. Do not confuse the proposed clean route map with the legacy `/petugas/` entry.

### 8.3 Navigation model

**PROPOSED-TARGET:** navigation should be generated from a single approved capability manifest, not manually duplicated across components. The manifest controls menu presentation only; backend policy is the enforcement point.

Conceptual groupings:
- **Operational:** Dashboard, Livestock, IB, PKB, Follow-up, Birth Events.
- **Information:** Reports.
- **Administration:** Users/Staff, Approvals, Exceptions/Repair, Audit.
- **Role-specific entry:** Petugas shell; future Peternak shell only after Owner activation.

Within the operational flow, retain entity context when navigating from an animal to its IB/PKB/birth records. Provide stable deep links and safe return navigation; do not rely solely on in-memory SPA state.

## 9. Deployment architecture for a stable client demo

### 9.1 Environment separation

**PROPOSED-TARGET:**

| Environment | Purpose | Data/Auth | Public access | Release rule |
|---|---|---|---|---|
| Development | Active engineering and local checks | Local or isolated synthetic fixtures only | No client promise | Branch-specific |
| QA/Staging | Integration, security, persistence and acceptance tests | Dedicated isolated Supabase project; synthetic data only | Restricted; not a client production URL | Explicit gate and approved test window |
| Client Demo | Stable, shareable demonstration | Dedicated demo backend/tenant with synthetic or explicitly sanitized demo data; isolated credentials | Stable URL, intended public/client access | Pinned immutable release; rollback path |
| Production (future/if separately approved) | Actual operations | Dedicated production project and real data | Controlled access | Separate Owner release authorization |

No environment may share operational tables or service credentials by convenience. Demo must not point at production data. Environment selection must be explicit and observable, not inferred from hostnames alone.

### 9.2 Stable URL design

**PROPOSED-TARGET:** recommend a stable custom domain/subdomain controlled by Owner (for example, `demo.<owner-domain>`) mapped to a dedicated Client Demo deployment. Exact domain is **TBD-OWNER**. If a custom domain is not yet available, use a stable provider alias pinned to the approved deployment, with a written rule preventing preview deployments from silently replacing it.

Release pipeline proposal:
1. Build from an immutable Git commit SHA.
2. CI checks: lint/typecheck/unit tests/build; dependency/security checks as selected by L00.
3. Deploy candidate to QA/Staging.
4. S06 gate: required test catalogue, negative authorization, persistence/read-back and responsive tests.
5. L00 release review with exact commit, deployment ID, environment and test evidence.
6. Promote/pin the approved artifact to the stable Client Demo URL.
7. Smoke-check anonymous URL reachability and public assets from an independent network path; authenticated synthetic tests only on isolated staging/dedicated demo identities under separate authorization.
8. Keep previous known-good deployment available for rollback; record release manifest and rollback owner.
9. Client demo account provisioning is admin-authorized, audited and isolated; no public self-assigned roles.

The provider choice (Vercel/Netlify/other), domain, DNS ownership, free-tier feasibility, build/runtime model, and backup/rollback design are **TBD-OWNER/L00**. Current metadata proves a Vercel project exists; it does not bind 8.0 target architecture to Vercel or establish production/demo target.

### 9.3 Deployment acceptance checklist

- Exact repository + branch + commit SHA + build artifact + deployment ID recorded.
- Environment and backend project ref explicitly identified and allowlisted.
- Secrets injected server-side; no service-role secret in browser bundle or repository.
- General and Petugas URLs resolve from independent anonymous contexts where intended.
- Deep-link, refresh, 404 handling and static assets verified.
- No cross-environment Auth or data leakage.
- QA evidence and release approval attached to the immutable release.
- Stable URL remains pinned until an approved promotion; preview PRs cannot overwrite it.
- Rollback procedure rehearsed in a non-production environment before release.

## 10. Reuse / redesign classification

### 10.1 Reusable as behavioral/domain reference (not automatic code reuse)

| Legacy element | Recommendation | Reason |
|---|---|---|
| Indonesian domain language and workflows | REUSE after S04 validation | User terminology and expected business concepts |
| IB → PKB → follow-up → birth workflow concepts | REUSE as business behavior under D01–D08 | Owner-approved invariants govern clean implementation |
| Main/Petugas role distinction | REUSE as UX concept | Reference shows separate Petugas entry; server policy must be redesigned |
| Page inventory (animals, IB, PKB, birth, reports, users, approvals, repair) | REUSE as discovery checklist | Helps avoid missing capabilities; not final 8.0 route contract |
| Location hierarchy/filter intent | REUSE concept; revalidate canonical catalogue | Source presence does not prove current data correctness |
| Visual language/layout references | S05 to assess selectively | Runtime screenshots unavailable in this audit |

### 10.2 Must be redesigned / re-proven

| Legacy element | Recommendation | Reason |
|---|---|---|
| Monolithic single-document HTML/SPA implementation | REDESIGN into modular feature architecture | Maintainability, route clarity, testability and isolation |
| Client-controlled role/navigation conditions | REDESIGN; server authorization is mandatory | UI hiding is not security |
| Signup/provisioning and account lifecycle | REDESIGN from trusted provisioning contract | S03 report identifies unsafe staging pattern; exact deployed code still needs review |
| Data schema and migration history | REDESIGN from D01–D08 and reconciled source provenance | Existing QA schema/ledger mismatch does not establish final 8.0 domain model |
| Frontend-to-Supabase direct privileged operations | REVIEW/REDESIGN to narrow trusted API boundary | Ensure authorization, atomicity, validation and idempotency |
| Auth/session state machine | REDESIGN/re-prove using S02 security contract | Missing profile, role/status, refresh and transient failure handling |
| Scheduler/reminder logic | REDESIGN as idempotent worker/domain service | Must not create clinical or unobserved real-world events |
| Audit and correction flows | REDESIGN as append-oriented traceable process | D08 requires history, actor, reason and privileged correction |
| SPA internal page IDs as sole navigation | REDESIGN into explicit route/deep-link contract | Browser refresh/history and client-shareability |
| Staging/preview hostname-based safety checks | REDESIGN to explicit environment config/allowlist | Avoid environment confusion and unintended backend use |

### 10.3 Code reuse rule

No legacy code component is approved for copy/paste by this architecture blueprint. S05 and the implementation owner may recommend isolated visual/component reuse only after source review, dependency/license review, security review and an explicit L00 acceptance. Behavioral reuse is safer than carrying legacy architecture forward.

## 11. Dependency map across S01–S06

| Workstream | WC03 artifact/evidence | S01 dependency | S01 handoff / acceptance |
|---|---|---|---|
| **S01 Architecture** | This document; source/deployment provenance and target system map | L00 Owner reference and architecture decisions; S02/S03/S04/S05/S06 evidence | Consolidated context, clean target architecture, unresolved decisions |
| **S02 Auth & Authorization** | `docs/KIBAR80_AUTH_SECURITY_BLUEPRINT_WC03.md`; branch `docs/s02-auth-security-blueprint-wc03`; commit `d74e73bca0faade1c6b591d40dcdc4ab6ec9c8d2`; blob `297f19d98dc8019366b0879be0dbd2c12a065ab7`; report #7770268101 | Auth boundary, role lifecycle, trusted profile, permission matrix | S02 must confirm policy contract and identify unresolved Owner grants/provisioning |
| **S03 Backend & Database** | Issue reports #7766279622 and #7771058254; staging ref `lziabmwnnpfzzleiujdz`; ledger and security findings | Authoritative schema/API/persistence, RLS/grants/ACL, migration source mapping | S03 to supply signed backend contract and resolved provenance/security blockers; no unsafe endpoint reuse |
| **S04 Business Rules** | `docs/KIBAR80_BUSINESS_RULES_BLUEPRINT_WC03.md`; branch `docs/s04-business-rules-blueprint-wc03`; commit `cce110a698e4e11cdd8d946525f0b6d8c9c2338c`; blob `df502579bb48f5031cb076676f99471184c74193`; report #7770412466 | Domain aggregates, state transitions, invariants, data relationships | S04 owns business vocabulary and TBD parameters; S01 maps into module/service boundaries |
| **S05 Frontend & UX** | WC03 UX blueprint not found in inspected Issue comments as of this report; WC02 UI source evidence remains historical | Page/route map, design system, navigation, responsive/client demo layout | S05 to confirm IA/routes, viewport matrix, accessibility, UI state contracts; runtime visuals remain unverified |
| **S06 QA & Acceptance** | `docs/KIBAR80_MASTER_QA_ACCEPTANCE_BLUEPRINT_WC03.md`; branch `docs/s06-master-qa-acceptance-wc03`; commit `be5b1092a1b7cbe59542e9b322bb62b1f5a6a54f`; blob `c327fcde3f47953a7973d22a73412b581ac637a3`; report #7770449903 | Acceptance gates, evidence format, runtime release criteria | S06 maps each architecture component/route/API to test IDs and maintains NOT RUN/BLOCKED until separately authorized |

### Cross-workstream sequencing

1. **L00/Owner → S01/S04/S02:** designate reference source and finalize owner decisions (roles, scope, workflow TBDs, stable URL/environment).
2. **S04 + S02 + S03:** freeze business invariants, role/action policy and backend/API/data contract. Resolve schema/provenance/security gaps before implementation.
3. **S01 + S05:** freeze route/module/navigation map and frontend-to-backend interface contracts.
4. **S03 + implementation owner:** implement backend/domain boundaries under a separate authorized task and isolated staging gate.
5. **S05 + implementation owner:** build frontend against the approved contract, not against guessed table structures or unsafe legacy endpoints.
6. **S06:** map all requirements to unit/integration/security/E2E tests; execute only after explicit staging scope and permission.
7. **L00:** architecture review, release gate and immutable client-demo promotion.

No staff should modify the same files or make unilateral decisions outside their mandate. The above sequencing is a dependency proposal, not task reassignment.

## 12. Architecture risk register

| ID | Risk | Evidence / status | Impact | Recommended mitigation / owner |
|---|---|---|---|---|
| AR-01 | Legacy app becomes accidental technical baseline | Legacy source is a monolithic SPA; target was explicitly clean rebuild | 8.0 inherits brittle structure and hidden coupling | Separate behavior from implementation; L00 approve target boundary; S01/S05 |
| AR-02 | Client demo uses wrong deployment/environment | Current Vercel target is null; public route reachability BLOCKED | Demo may target wrong environment or fail for clients | Explicit environment manifest and stable deployment pin; L00/DevOps |
| AR-03 | Auth role escalation via unsafe provisioning | S03 historical staging report: `verify_jwt=false`, requested role metadata and auto-approval concern | Unauthorized privileged access | Block reported path pending source and ACL review; server-controlled provisioning; S02/S03 |
| AR-04 | Migration ledger cannot reproduce clean setup | Four ledger entries reported; source mapping mismatch | Drift, failed recovery, unrepeatable environments | Exact SQL source/blob/commit reconciliation and clean install plan; S03 |
| AR-05 | UI route visibility mistaken for authorization | Legacy frontend includes role checks/hidden sections | Direct API/RPC/data exposure | Backend policy + RLS/grants + negative tests; S02/S03/S06 |
| AR-06 | Operational domain facts conflated | D01–D08 separate reminder/result/follow-up/birth/calves/identity | False clinical outcomes and corrupted genealogy | Separate domain entities/commands and invariants; S04/S03 |
| AR-07 | Scheduler duplicates or loses work | D01 reminder automation; catch-up/idempotency requirements TBD | Duplicate reminders or missed follow-ups | Idempotency key, job ledger, retry, deterministic catch-up and observability; S03/S04/S06 |
| AR-08 | Ownership leakage across farmers/regions | D05 verified ownership; role scope not final | Cross-tenant/cross-region disclosure | Explicit relationship model and server-side scope filters on every query; S02/S03 |
| AR-09 | Correction overwrites confirmed history | D08 correction restrictions | Loss of audit/operational traceability | Privileged correction command, before/after reason, append-only audit; S03/S04 |
| AR-10 | Multi-calf birth incorrectly modeled one-to-one | D07 allows multiple calves | Incomplete animal genealogy | Birth event parent + N calf records; S03/S04/S06 |
| AR-11 | Deployment READY mistaken for client acceptance | Vercel READY metadata only; anonymous access BLOCKED | False readiness claims | S06 deployment/route evidence and independent smoke check; L00 |
| AR-12 | PETERNAK enabled by accidental schema/UI exposure | Reference hidden/disabled; no activation approval in inspected artifacts | Unauthorized access / unclear product scope | Keep non-provisionable until explicit Owner activation and policy; L00/S02 |
| AR-13 | Unreviewed service-role or SECURITY DEFINER surface | S03 reports 10 SECURITY DEFINER functions and trigger ACL concern | Privilege escalation/data exfiltration | Inventory function owner, fixed search_path, EXECUTE grants and per-function negative tests; S03 |
| AR-14 | Audit and telemetry expose sensitive data | Target requirement, not runtime tested | Privacy/security incident | Sanitized logs; secret/token exclusion; retention/access policy; S02/S03 |
| AR-15 | Route design prevents refresh/deep-link stability | Legacy SPA IDs are not proven URL routes | Client navigation breaks on reload/share | Explicit router, hosting rewrites, route smoke tests; S05/S06 |

## 13. Decisions required from L00 / Owner

Status values: **PROPOSED** = S01 recommendation; **TBD-OWNER** = no decision inferred; **BLOCKED** = evidence gap preventing certification.

| Decision ID | Decision needed | S01 recommendation | Status / approving owner |
|---|---|---|---|
| AD-01 | Authoritative behavioral/structural reference pointer (URL, revision, artifacts) | Freeze one immutable reference manifest and list what behavior is normative | **TBD-OWNER**; Issue #38 owner reference pointer must be explicit |
| AD-02 | Clean rebuild technology/framework and modular monolith boundary | Choose after build/runtime constraints; preserve feature boundaries and typed contracts | **TBD-OWNER / L00** |
| AD-03 | Hosting provider and stable client demo domain | Use one pinned immutable deployment mapped to an Owner-controlled stable URL | **TBD-OWNER / L00** |
| AD-04 | Environment topology and Supabase project ownership | Dedicated isolated demo backend; no Production data; separate QA and demo identities | **TBD-OWNER / L00 + S03** |
| AD-05 | Exact role permissions, regional scope, approvals and offboarding | Server-enforced least privilege; SUPERADMIN/ADMIN/PETUGAS candidate roles; no PETERNAK until activated | **TBD-OWNER / L00 + S02** |
| AD-06 | Petugas registration/provisioning model | No public role self-assignment; privileged provisioning with pending/approved workflow | **PROPOSED; security blocker S02/S03** |
| AD-07 | PETERNAK activation and ownership | Remain inactive until explicit lifecycle/ownership decisions | **TBD-OWNER / L00** |
| AD-08 | Final API surface, RPC vs server endpoint, error envelope | Domain-oriented operations behind trusted application boundary; final endpoint names/fields to S03 | **TBD-OWNER / S03 + S02 + L00** |
| AD-09 | Canonical domain schema and migration provenance | Model D01–D08; reconcile every applied migration ledger entry to exact source blob | **BLOCKED / S03** |
| AD-10 | Scheduling intervals, timezone, catch-up, overdue and retry rules | Scheduler only creates reminders/tasks; use idempotent worker and auditable execution ledger | **TBD-OWNER / S04 + S03** |
| AD-11 | S05 route, responsive and design-system approval | Confirm information architecture, public vs authenticated routes, supported viewports | **PENDING S05 / L00** |
| AD-12 | Client-demo dataset/accounts and lifecycle | Synthetic/demo-only tenant; approved admin-provisioned roles; no real client data until separate decision | **TBD-OWNER / S02/S03/L00** |
| AD-13 | Backup, retention, rollback and incident recovery | Written backup + restore evidence before schema/data changes and client release | **TBD-OWNER / S03/L00** |
| AD-14 | Runtime QA authorization | Separate written test mandate with project ref, fixtures, operations, cleanup, time window and stop rules | **BLOCKED / L00 + S06** |

### Owner reference identification note

Issue #38 and the staff artifacts examined identify the reference commit `1afec92...` as the Owner-designated frontend source. The issue body also describes a separate requirement for Lead to reproduce the KIBAR Lite 7.1 authentication/login behavior as a gold standard. The exact immutable 7.1 source commit/tag/file set is **not identified by the S01 evidence examined here**; S02 independently reports that the exact 7.1 source reference is still missing. Therefore:
- use `1afec92...` as the designated structural/frontend reference only for the source facts explicitly listed in this document;
- do not claim that it is the authoritative 7.1 authentication reference;
- do not copy 7.1 authentication implementation until L00 provides the exact provenance and S02/S03 approve its security contract.

## 14. Required architecture acceptance gates before implementation/release

### Gate A — Reference and architecture freeze
- Owner designates immutable source/revision and defines its normative scope.
- L00 approves route/module map, stack choice, environment topology, domain boundaries and API contract.
- S04 confirms D01–D08 and resolves the parameter decisions required for the next build slice.

### Gate B — Security/backend readiness
- S02/S03 resolve Auth/profile provisioning, role/status, function provenance, grants/ACL, policies, ownership and server-side scope.
- Migration ledger maps exactly to tracked SQL source blobs/commits; clean install/reconciliation evidence is reproducible.
- Unsafe public registration/trigger path is not used.
- Backup/restore and rollback evidence are available before approved staging data/schema changes.

### Gate C — Frontend integration readiness
- S05 confirms route/page/menu matrix and responsive shell.
- Frontend uses approved API contract and typed error/state model.
- No direct browser use of privileged service credentials or unreviewed privileged RPCs.
- Deep-link/refresh and error/loading/empty states are specified.

### Gate D — QA and client demo release
- S06 maps every component/route/capability to requirements and test IDs.
- Tests run only against explicitly approved isolated environment and synthetic identities.
- Save/read-back/reopen/re-auth and negative authorization proof is captured for write workflows.
- Deployment is pinned to immutable SHA; public reachability and asset/render proof is collected independently.
- L00 approves release manifest and stable demo URL; rollback path exists.

All gates remain **NOT SATISFIED / NOT RUN** unless new evidence is recorded. This blueprint itself does not grant permission to execute any gate.

## 15. Artifact and evidence index

### S01 source and deployment evidence
- Reference commit: https://github.com/unto22unti29-sketch/kibar-lite/commit/1afec92eca0878a9a9cc16353babbc360757c4f3
- Main source: https://github.com/unto22unti29-sketch/kibar-lite/blob/1afec92eca0878a9a9cc16353babbc360757c4f3/index.html
- Petugas source: https://github.com/unto22unti29-sketch/kibar-lite/blob/1afec92eca0878a9a9cc16353babbc360757c4f3/petugas/index.html
- Vercel deployment URL: https://kibar-lite-n5ydxf0na-unto22unti29-4154.vercel.app/
- S01 reports: #7767638343, #7767881102, #7768563196, #7771925429.

### Related WC03 staff artifacts
- S02: https://github.com/unto22unti29-sketch/kibar-lite/blob/d74e73bca0faade1c6b591d40dcdc4ab6ec9c8d2/docs/KIBAR80_AUTH_SECURITY_BLUEPRINT_WC03.md
- S04: https://github.com/unto22unti29-sketch/kibar-lite/blob/cce110a698e4e11cdd8d946525f0b6d8c9c2338c/docs/KIBAR80_BUSINESS_RULES_BLUEPRINT_WC03.md
- S06: https://github.com/unto22unti29-sketch/kibar-lite/blob/be5b1092a1b7cbe59542e9b322bb62b1f5a6a54f/docs/KIBAR80_MASTER_QA_ACCEPTANCE_BLUEPRINT_WC03.md

### Issue #38 reports used
- S01 WC01: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7767638343
- S01 WC02: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7767881102
- S01 WC02 follow-up: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768563196
- S03 backend report: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7766279622
- S02 auth report: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7770268101
- S04 business report: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7770412466
- S06 QA report: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7770449903
- S03 latest staging report: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7771058254
- L00 WC03 follow-up mandate: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7771443034
- L00 six-staff KPI standard: https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7771701482

---

## 16. Final status and read-only attestation

**S01 WC03 architecture blueprint: DOCUMENTATION COMPLETE.**  
**Architecture approval: PENDING L00/Owner.**  
**Implementation readiness: BLOCKED by owner decisions and backend/security/provenance prerequisites.**  
**Runtime/deployment client acceptance: NOT VERIFIED / BLOCKED.**

Completed in this deliverable:
- Provenance mapping for repository, branch/ref, commit, source blobs and Vercel deployment metadata.
- Legacy entry point, page/module inventory, source role observations and frontend/backend reference map.
- Clean-rebuild target architecture, domain/service boundaries and proposed routes/navigation.
- Stable client-demo deployment topology and release gate proposal.
- Reuse vs redesign classification.
- S01–S06 dependency map.
- Architecture risk register and decisions requiring L00/Owner.
- Source/runtime/historical/inference/unknown/blocked classifications.

**READ-ONLY attestation:** S01 only read GitHub Issue #38, repository source/commit metadata, Vercel deployment metadata and already-published staff artifacts. No code was changed; no merge occurred; no login, transaction, SQL, migration, Auth, database/operational data, secret, configuration or deployment change was performed. A dedicated documentation branch and markdown file were created solely for this deliverable; no existing branch was modified. Existing blocked anonymous inspection was not repeated.
