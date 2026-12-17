# KIBAR Lite 8.0 — WC04 Master Traceability Matrix

**Artifact:** `KIBAR80_WC04_MASTER_TRACEABILITY_MATRIX.md`  
**Owner:** S06 — Integration & Quality Assurance Engineer  
**Work cycle:** WC04 — Master Traceability Reconciliation  
**Status:** RECOVERY CHECKPOINT — existing 29-ID master retained; S07/S08/S09 crosswalks integrated; runtime remains NOT RUN/BLOCKED.  
**Authority:** STRICT READ-ONLY. This document does not authorize login, registration, submit, transactions, SQL, migrations, Auth/RLS mutation, RPC/Edge Function invocation, staging/Production writes, configuration changes, deployment, merge, or runtime testing.

## 1. Purpose and interpretation

This matrix connects the 29 WC02 test IDs to the available WC03 S01 Architecture, S02 Authentication & Authorization, S03 Backend & Database, S04 Business Rules, and S06 Master QA blueprints. It is a requirements/evidence trace, not a test execution report.

**Important status semantics (to avoid false PASS claims):**
- **VERIFIED** means the specification linkage, rule reference, or source/document fact named in the row has been located in the cited artifact. It does **not** mean the test passed.
- **PENDING** means a required specification/artifact or Owner decision is not yet available/final.
- **BLOCKED** means a known technical/security/environment prerequisite prevents safe execution or sign-off.
- **NOT RUN** means no test execution has occurred in this scope.
- Runtime outcome remains **NOT RUN** for all 29 test IDs. Where a row says BLOCKED, that is the execution gate; it is not a test FAIL. No runtime PASS is claimed.

### 1.1 Governing artifacts and evidence identity

| Workstream | Artifact / evidence | Immutable identity / location | Status and limits |
|---|---|---|---|
| S01 Architecture | `KIBAR80_ARCHITECTURE_BLUEPRINT_WC03.md` | [Branch/file](https://github.com/unto22unti29-sketch/kibar-lite/blob/docs/s01-architecture-blueprint-wc03/docs/KIBAR80_ARCHITECTURE_BLUEPRINT_WC03.md); commit `dee68381d590e013a9ef90b9be714ad068140e24`; blob `7d97a0f7a0eb5fce06ab774cf01a24c7a428f941`; Issue #7772033320 | Available and read-back reported by S01. Architecture approval remains PENDING L00/Owner; implementation readiness BLOCKED. |
| S02 Authentication | `KIBAR80_AUTH_SECURITY_BLUEPRINT_WC03.md` | [Branch/file](https://github.com/unto22unti29-sketch/kibar-lite/blob/docs/s02-auth-security-blueprint-wc03/docs/KIBAR80_AUTH_SECURITY_BLUEPRINT_WC03.md); commit `d74e73bca0faade1c6b591d40dcdc4ab6ec9c8d2`; blob `297f19d98dc8019366b0879be0dbd2c12a065ab7`; Issue #7770268101 | Available and read-back reported by S02. Design complete; security sign-off BLOCKED by authoritative artifacts and Owner decisions. |
| S02 cross-review | `KIBAR80_AUTH_CROSS_REVIEW_WC03.md` | [Branch/file](https://github.com/unto22unti29-sketch/kibar-lite/blob/docs/s02-auth-cross-review-wc03/docs/KIBAR80_AUTH_CROSS_REVIEW_WC03.md); commit `15f3d7576ead432e3a8df731850ec819114f52a8`; blob `3ca26bbee44417d4c4bf1a5c872dc3449ac0291d`; Issue #7772086540 | Available; identifies unresolved actor/action authority and security-negative coverage gaps. |
| S03 Backend | `KIBAR80_BACKEND_DATABASE_BLUEPRINT_WC03.md` | [Branch/file](https://github.com/unto22unti29-sketch/kibar-lite/blob/docs/s03-backend-database-blueprint-wc03/docs/KIBAR80_BACKEND_DATABASE_BLUEPRINT_WC03.md); commit `0e97603ba4fbd7441051ad80ca0d069477b7d8af`; blob `6e461b4b14dd115cd65306f07e72b0d30e314eaf`; Issue #7772172232 | Available and read-back reported. Target design only; implementation readiness PARTIAL/BLOCKED; migration provenance NOT RECONCILED. |
| S04 Business Rules | `KIBAR80_BUSINESS_RULES_BLUEPRINT_WC03.md` | [Branch/file](https://github.com/unto22unti29-sketch/kibar-lite/blob/docs/s04-business-rules-blueprint-wc03/docs/KIBAR80_BUSINESS_RULES_BLUEPRINT_WC03.md); commit `cce110a698e4e11cdd8d946525f0b6d8c9c2338c`; blob `df502579bb48f5031cb076676f99471184c74193`; Issue #7770412466 | Available and read-back reported. D01–D08 owner-approved; 20 operational parameters remain TBD. |
| S06 Master QA | `KIBAR80_MASTER_QA_ACCEPTANCE_BLUEPRINT_WC03.md` | [Branch/file](https://github.com/unto22unti29-sketch/kibar-lite/blob/docs/s06-master-qa-acceptance-wc03/docs/KIBAR80_MASTER_QA_ACCEPTANCE_BLUEPRINT_WC03.md); commit `be5b1092a1b7cbe59542e9b322bb62b1f5a6a54f`; blob `c327fcde3f47953a7973d22a73412b581ac637a3`; Issue #7770449903 | Available and read-back verified by S06. 29 IDs and AC-1..AC-4 consolidated; runtime NOT RUN/BLOCKED. |
| S05 Frontend | WC03 Frontend/UX blueprint + WC04 frontend/backend contract review | WC03 #7772261128; WC04 #7772769748; WC04 source blob `68e3704204f540f07a377b08240e6a5b0127462a` | **SUBMITTED — NEEDS INTEGRATION REVIEW.** L00 UX/role/page freeze and exact S03 API contract reconciliation remain PENDING; runtime visual evidence remains NOT RUN/BLOCKED. |

All branch/file references above are independent documentation branches. This matrix does not merge them or claim that their proposed target designs have been implemented.

### 1.2 Acceptance criteria baseline

- **AC-1 — Structure/navigation/responsive:** intended general and Petugas entry, role-appropriate navigation, responsive page/component behavior. S05 WC04 page/flow/state/viewport contract is SUBMITTED and mapped in Section 12; L00 freeze and runtime screenshots remain pending/blocked.
- **AC-2 — Authentication/session/authorization:** Auth UID binds to one authoritative profile; role/status/scope are trusted server-side; unauthorized direct requests are denied; session/logout/revocation behavior is deterministic.
- **AC-3 — Persistence/lifecycle/integrity:** canonical UUID, authorized atomic save, independent read-back, fresh-context reopen/relogin persistence, D01–D08 lifecycle, idempotency and audit.
- **AC-4 — Deployment/shareability:** exact immutable release provenance, anonymous intended route/assets, independent reachability and viewport evidence. Deployment READY metadata alone is insufficient.

## 2. Master traceability matrix — all 29 test IDs

The “Dependency” column names the required artifact, decision or gate. Evidence is the minimum acceptable artifact for a future execution; it is not currently present unless explicitly stated.

| Test ID | Acceptance criteria | D01–D08 | Module / role | Prerequisite | Expected result | Required evidence | Dependency | Status |
|---|---|---|---|---|---|---|---|---|
| STR-01 | AC-1, AC-4 | — | General entry/app shell; anonymous | Exact candidate URL, immutable SHA, independent anonymous inspection path | `/` resolves to intended app shell with correct final URL and no unexpected error | Timestamped HTTP status/headers/redirect chain, title, sanitized screenshot and asset summary | S01 deployment provenance; independent anonymous probe; no repeat of identical failed network path | **BLOCKED** |
| STR-02 | AC-1, AC-4 | — | Petugas entry; anonymous route | Exact `/petugas/` URL and asset manifest; independent anonymous path | Petugas entry resolves to intended shell; no unexpected route/asset error | HTTP trace, final URL, asset status manifest, sanitized screenshot/DOM summary | S01 public route evidence; S05 route/component inventory | **BLOCKED** |
| STR-03 | AC-1, AC-2 | D03 | Role navigation and operational page map; SUPERADMIN, ADMIN, PETUGAS; PETERNAK inactive | Immutable source and Owner-approved role/action matrix | Navigation specification maps each role to only approved page/actions; UI visibility is not backend authorization | Source commit/blob/line references; role × page × action matrix | S01 legacy-vs-target route map; S02 final role/action matrix; S05 WC03/WC04 page, form and state inventory | **PENDING** |
| STR-04 | AC-1, AC-2 | — | Role dashboards and navigation; SUPERADMIN, ADMIN, PETUGAS; PETERNAK inactive | Approved role matrix; isolated synthetic Auth accounts; final page inventory | Each active role sees permitted dashboard/menu; inactive PETERNAK cannot obtain an operational session | Per-role fresh-context screenshots, synthetic account manifest, route/action assertions | S02 Owner permissions; S05 WC03 viewport/page map; isolated staging gate | **BLOCKED** |
| STR-05 | AC-1 | — | Responsive UI/components/forms; agreed active roles and anonymous states | S05 WC04 page/form/state/viewport contract; Owner-approved viewport/role freeze | No material overflow, clipping, overlap, inaccessible control or broken navigation at approved sizes | Browser/OS/version, exact viewport, screenshots, console/network log, checklist | S05 WC04 deliverable submitted; integration review/Owner freeze; anonymous route access; runtime QA authorization | **PENDING** |
| STR-06 | AC-2 | D02, D05, D08 | Backend route/action authorization; anonymous + SUPERADMIN/ADMIN/PETUGAS | Final role/action/scope matrix, effective RLS/grants/ACL, function source and isolated negative-test harness | Direct route/API/table/RPC attempts outside role, scope or ownership are denied server-side | Sanitized request/response, caller role/scope, denial result, effective policy/grant/function provenance | S02 P1–P6 security evidence; S03 schema/ACL; Owner P-08/P-09/P-13/P-17 | **BLOCKED** |
| AUTH-01 | AC-2 | — | SUPERADMIN login and profile binding | Isolated Auth staging; synthetic approved identity; exact trigger/profile contract | Valid SUPERADMIN Auth subject binds to exactly one profile with role SUPERADMIN and approved/active state | Sanitized Auth outcome, Auth UID/profile UUID/role/status assertions, timestamp; no raw token/secret | S02 Auth trigger DDL/source, profile schema/grants, account provisioning contract; separate test authorization | **BLOCKED** |
| AUTH-02 | AC-2 | — | ADMIN login and identifier normalization | Isolated Auth staging; synthetic ADMIN; Owner-approved canonicalization and collision rules | Canonical identifier resolves deterministically; UID/profile/role/status/scope are correct | Input normalization vectors, collision-negative case, sanitized UID/profile assertion | S02 normalization contract; Owner role/scope decisions; authoritative Auth/profile artifacts | **BLOCKED** |
| AUTH-03 | AC-2 | — | PETUGAS login/provisioning and portal routing | Isolated Auth staging; synthetic PETUGAS; secure provisioning/approval contract | PETUGAS obtains access only after approved status and assigned scope; correct Petugas entry | Sanitized Auth/profile assertion, approval state, scope assertion, route capture | S02 register-staff source/hash/deployment, caller authorization, trigger, ACL/RLS; P-08/P-13; S01 host target separation | **BLOCKED** |
| AUTH-04 | AC-2 | — | Negative authentication; anonymous, unknown, wrong-password, disabled, unapproved, profile-less | Negative policy, non-enumerating response contract, isolated negative fixtures | No authorized session is created for any invalid/unapproved case; errors do not disclose account existence | Per-case run IDs, sanitized response, no-session assertion, relevant auth logs | S02 P1–P6 evidence, Auth trigger, account-state contract, staging fixtures and separate authorization | **BLOCKED** |
| AUTH-05 | AC-2 | — | Session restore, refresh, logout and revocation; all active roles | Session lifecycle contract; synthetic accounts; revocation policy | Valid session behaves consistently; logout/revocation removes protected access; stale token cannot retain revoked privileges | Session event timeline, clean-context assertions, logout/revocation denial, token redacted | S02 token/session design and revocation semantics; Owner decision on recovery/offboarding; staging authorization | **BLOCKED** |
| AUTH-06 | AC-2, AC-3 | D02, D08 | Role × action × protected correction; SUPERADMIN/ADMIN/PETUGAS + anonymous | Signed Owner role/action matrix; effective RLS, grants, function ACL/owner/search_path; synthetic identities | Only explicitly authorized actor can perform action; direct table/API/RPC bypass and anonymous invocation are denied | Positive/negative matrix, sanitized request/response, effective policy/grant/function evidence, audit evidence | S02 P-08/P-09/P-17; S03 schema/transaction/function contract; S02 cross-review negative cases N-AUTH-01…10 | **BLOCKED** |
| AUTH-07 | AC-2, AC-3 | D05 | Farmer ownership and cross-user isolation; two synthetic farmers + assigned staff | Verified farmer-profile relationship model; role/geographic scope policy; two disjoint synthetic datasets | Access derives from verified relationship; name/phone match grants nothing; farmer A cannot access farmer B data | Synthetic ownership graph, per-principal read/write assertions, denial trace, effective RLS evidence | S02 P-13 and ownership/scope policy; S03 farmer_profiles/ownership schema and RLS; Owner verification/transfer decisions | **BLOCKED** |
| AUTH-08 | AC-2, AC-3 | D02, D08 | Account provisioning, approval, role/status changes and protected correction; privileged roles | Exact deployed function/trigger source, trusted caller contract, audit schema, Owner-authorized approver matrix | Client-supplied role/status/scope cannot elevate privilege; only authorized caller provisions/approves/corrects; every change audited | Function SHA/deployment manifest, Auth trigger DDL, JWT/caller assertions, negative tests, audit read-back | S02 P-08/P-09/P-17; S03 function/ACL/audit; Owner provisioning and second-person approval decisions | **BLOCKED** |
| DATA-01 | AC-3 | — | Frontend/service/backend/table contract; relevant roles | Immutable source + approved target contract; S05 page/form inventory | Every form-to-service-to-domain-command/table mapping is explicit and consistent; no claim of runtime persistence | Source path/blob/line, service/API/function/table map, contract diff | S01 target architecture; S03 schema/API contract; S05 WC04 page/form/backend contract review | **PENDING** |
| DATA-02 | AC-3 | D04, D06 | Animal identity and IB save/read-back; authorized PETUGAS/role TBD | Canonical UUID and ownership model; isolated schema; IB cycle constraints; synthetic animal/IB fixtures | Save creates stable animal/IB UUID; repeated same-day IB cycles remain separate; independent read-back returns same identities | Correlation/request ID, save response, animal UUID, IB UUIDs, independent read-back and row assertions | S03 target schema and migration provenance; S04 same-day IB ordering TBD; S02 authorization; G-01/G-06/G-07/G-11/G-17 | **BLOCKED** |
| DATA-03 | AC-3 | D01, D02, D06 | IB reminder and manual PKB examination/result; authorized examiner role TBD | Separate reminder/examination model; approved PKB interval/calendar/timezone/eligibility and negative follow-up rules | Scheduler creates reminder only; no clinical result; authorized manual examination records POSITIF/NEGATIF against exact IB cycle | IB/cycle UUID, reminder due date/rule version, manual examination/result, linkage, actor and audit | S04 PKB timing + NEGATIF decisions; S03 reminder/exam schema and scheduler; S02 P-08 examiner authority | **BLOCKED** |
| DATA-04 | AC-3 | D03, D04, D07, D08 | Follow-up, actual birth, confirmation, calf/genealogy; PETUGAS/reporter and confirmer roles TBD | Separate follow-up/report/confirmation entities; 1:N birth-calves schema; calf UUID; correction authority | Follow-up does not create birth; one actual birth event may have multiple distinct calves; confirmed protected fields lock | Follow-up ID, birth-event UUID, each calf UUID, genealogy links, confirmation actor, lock/correction audit | S03 current staging QA schema is single-calf-shaped and does not meet D07 target; S04 per-calf confirmation TBD; S02 P-08/P-17 | **BLOCKED** |
| DATA-05 | AC-3 | D04 | Durable save/read-back/reopen; authorized role TBD | Approved staging identity, canonical UUID, independent read API, fresh-context harness | Saved record is retrievable by same UUID after original browser closes and new context/relogin | Before/after context IDs, timestamps, record UUID, sanitized field comparison, server-side read proof | S03 persistence/read contract; S02 session/authorization; isolated staging + fixture + separate authorization | **BLOCKED** |
| DATA-06 | AC-3 | D06 | Request idempotency and distinct repeated IB cycles; authorized role TBD | Defined idempotency-key scope/retention, retry semantics, unique event identity | Same logical request/key creates one logical record; a genuinely new IB event, even same day, creates a distinct cycle | Request/correlation/idempotency IDs, response replay comparison, distinct IB UUIDs, count/constraint evidence | S03 idempotency/unique contract; S04 repeated-IB ordering/duplicate semantics; Owner decision on ambiguous duplicate review | **BLOCKED** |
| DATA-07 | AC-3 | D04, D07 | Atomic domain write across birth event/calf rows or other approved aggregate; authorized role TBD | Explicit transaction boundary, disposable QA DB, approved failure injection and rollback plan | Operation is all-or-nothing; failure leaves no partial parent/child, orphan or inconsistent relation | Transaction/run trace, before/after row counts, FK/orphan checks, rollback evidence | S03 transaction contract and schema; S04 aggregate semantics; separate L00 failure-injection authorization | **BLOCKED** |
| DATA-08 | AC-2, AC-3 | D02, D08 | PKB/birth correction and audit; authorized examiner/approver roles TBD | Append-only audit contract, correction workflow, actor/approver matrix, audit read path | Correction preserves before/after, reason, actor, role, event time and correlation ID; confirmed birth cannot be directly overwritten | Original + corrected business row, audit row, reason, approver, timestamps, direct-edit denial | S02 P-08/P-09/P-17; S03 audit schema/atomicity; S04 correction and per-calf confirmation parameters | **BLOCKED** |
| DATA-09 | AC-3 | D01, D02, D08 | Domain validation and negative integrity cases; authorized role TBD | Final constraints/status vocabulary/date ranges; isolated negative fixtures | Invalid dates/required fields/status/FK are rejected without partial writes or fabricated clinical/birth state | Negative-case matrix, sanitized error, constraint evidence, zero-partial-write proof | S03 constraints/schema and migration provenance; S04 date/status/validation TBD; S02 backend authorization | **BLOCKED** |
| DATA-10 | AC-2, AC-3 | D03, D04, D05 | Search/filter, ownership and lifecycle counts; SUPERADMIN/ADMIN/PETUGAS; PETERNAK inactive | Approved geographic scope, ownership relationship, UUID and distinct follow-up/birth query contract | Search results scoped by trusted role/relationship; identity is UUID-based; follow-up and actual birth counts remain separate | Sanitized query/filter, principal/scope, returned UUIDs/counts, independent cross-scope denial and count reconciliation | S02 P-13; S03 read model/schema/index/RLS; S04 operational definitions; S05 filter/search UI inventory | **BLOCKED** |
| DEP-01 | AC-4 | — | General deployment anonymous route | Exact deployment/host/environment identity and independent anonymous network path | General route is anonymously reachable where intended and returns the expected app shell | Timestamped status/headers/redirects/final URL, content fingerprint | S01 provenance and public inspection route; target environment classification still requires Owner | **BLOCKED** |
| DEP-02 | AC-4 | — | Petugas deployment route and critical assets; anonymous | Exact route/asset manifest and independent anonymous path | Petugas route and required assets load without 404/5xx or unexpected redirect | Per-asset status manifest, sanitized network/console trace, screenshot | S01 public route/assets evidence; S05 critical asset/component map | **BLOCKED** |
| DEP-03 | AC-4 | — | Release/deployment provenance; release owner | Read-only Vercel control-plane record and immutable Git ref | Deployment ID, project, repo, branch, commit and alias are tied to the candidate; target/environment classification explicit | Control-plane metadata, immutable commit URL, branch/SHA mapping | S01 provenance package; Owner confirmation of intended target/environment | **VERIFIED** |
| DEP-04 | AC-4 | — | Anonymous deployment stability; independent contexts | Public HTTP/browser probe; three checks ≥15 minutes apart spanning ≥30 minutes, two contexts where available | All 3/3 checks succeed and content fingerprint remains consistent | Three timestamped traces, context/network metadata, statuses and fingerprint | S01 alternate inspection path; no repeated identical failed request | **BLOCKED** |
| DEP-05 | AC-1, AC-4 | — | Client-shareable entry and responsive deployment; anonymous | Approved client-demo URL/release SHA, S05 viewport list, anonymous browser context | Link opens intended shell without login; layout usable at target viewports; no client operational data is touched | Route/asset traces, viewport screenshots, browser/device/version, console/network log | S01 environment/host approval; S05 WC04 viewport matrix and UX-01..UX-10; Owner demo-target decision | **PENDING** |

## 3. Dependency register

| Dependency ID | Required closure | Source owner | Affected test IDs | Current disposition |
|---|---|---|---|---|
| DEP-A01 | S05 WC03 frontend blueprint: page × role × component/form × state × viewport inventory, responsive acceptance and critical assets | S05 | STR-03, STR-05, DATA-01, DATA-10, DEP-02, DEP-05 | **SUBMITTED — NEEDS INTEGRATION REVIEW** — S05 WC03 artifact #7772261128 and S05 WC04 contract review #7772769748 are available. L00 freeze remains pending. |
| DEP-A02 | Final Owner-signed role × action × data-scope × geography matrix; SUPERADMIN/ADMIN/PETUGAS boundaries; PETERNAK remains inactive unless separately approved | L00/Owner + S02 | STR-03/04/06, AUTH-01..08, DATA-02..10 | **PENDING** — S02 matrix contains proposals/conditional entries, not final Owner permission. |
| DEP-A03 | Resolve S02 P-08: who may examine PKB, report birth, confirm birth, request correction and approve correction | L00/Owner + S02/S04 | AUTH-06, AUTH-08, DATA-03, DATA-04, DATA-08 | **PENDING** |
| DEP-A04 | Resolve S02 P-09: whether two-person/second-person approval is required for sensitive actions and exact scope | L00/Owner + S02 | AUTH-06, AUTH-08, DATA-08 | **PENDING** |
| DEP-A05 | Resolve S02 P-13: farmer verification source, staff assignment, ownership transfer, shared visibility and regional scope | L00/Owner + S02/S03/S04 | AUTH-07, DATA-02, DATA-10 | **PENDING** |
| DEP-A06 | Resolve S02 P-17: exact protected confirmed-birth fields, correction workflow, approver and genealogy impact | L00/Owner + S02/S03/S04 | AUTH-06, AUTH-08, DATA-04, DATA-08 | **PENDING** |
| DEP-A07 | Close remaining S04 operational parameters: PKB/birth intervals, timezone/calendar math, overdue/catch-up, NEGATIF follow-up, same-day IB ordering, per-calf confirmation, status transitions, identity/ownership and audit retention | L00/Owner + S04 | DATA-02..04, DATA-06..10 | **PENDING** — S04 records 20 TBD parameters; no values inferred here. |
| DEP-A08 | Authoritative deployed Auth trigger DDL/source, exact Edge Function source/version/deployment, caller/JWT checks, service-role boundary and provisioning lifecycle | S02 + S03 | AUTH-01..04, AUTH-08, STR-06 | **BLOCKED** — authoritative artifacts not established. |
| DEP-A09 | Complete effective RLS policies, table/column grants, role memberships, function owner, SECURITY DEFINER/search_path and EXECUTE ACL | S02 + S03 | STR-06, AUTH-06..08, DATA-02..10 | **BLOCKED** |
| DEP-A10 | Reconcile schema-to-application contract and target entity cardinality; especially 1:N birth event → calves | S03 + S04 | DATA-01..10 | **BLOCKED** — S03 reports current staging QA birth shape is single-calf and does not satisfy D07. Target blueprint is proposed, not deployed. |
| DEP-A11 | Reconcile four current staging migration ledger entries to exact version/name SQL sources and immutable blobs | S03 + source owner/L00 | DATA-02..10, AUTH-06..08 | **BLOCKED** — versions 20261216080143, 20261216080156, 20261216085100, 20261216085441 remain NOT RECONCILED. |
| DEP-A12 | Verify isolated QA target identity across frontend host/config, Supabase project ref, Auth issuer, database and function deployment | S01 + S02 + S03 + L00 | AUTH-01..08, DATA-02..10 | **BLOCKED** — reference frontend source points to Production project; staging-only frontend/keys/host separation must be evidenced. |
| DEP-A13 | Anonymous route/assets reachability and intended deployment environment classification | S01 + L00 | STR-01/02, DEP-01/02/04/05 | **BLOCKED** — Vercel READY/provenance is known, but public HTTP/browser path remains unavailable/unknown; target null does not classify Production vs Preview. |
| DEP-A14 | Backup/restore, rollback, cleanup owner, synthetic namespace and test-data retention policy | S03 + L00 | DATA-02..10 | **PENDING** — no backup/restore or cleanup proof is asserted. |
| DEP-A15 | Transaction/idempotency contract, unique keys, retries, outbox and safe failure-injection boundary | S03 + S04 | DATA-06, DATA-07, DATA-09 | **PENDING** — target design exists; operational contract and parameters need freeze. |
| DEP-A16 | Audit schema, immutable history, required fields, access policy and retention | S02 + S03 + S04 | AUTH-08, DATA-08, DATA-09 | **PENDING** — design requirements exist; authoritative deployed schema/policy not verified. |
| DEP-A17 | Reproducible QA harness, deterministic clock, fixtures, redaction, correlation IDs, logs and evidence capture | S06 + S02/S03/S05 | All runtime tests | **PENDING** — fixture contract documented, fixtures/harness not created or authorized. |
| DEP-A18 | Separate written L00 runtime authorization naming exact staging project ref, allowed actions, fixtures, time window, cleanup/rollback and stop conditions | L00 | All STAGING-ONLY tests | **BLOCKED** — not granted by current read-only mandate. |
| DEP-A19 | Client-demo environment/release/role accounts/demo data and acceptance sign-off owner | L00/Owner + S01/S05 | STR-04/05, DEP-05, client acceptance | **PENDING** |

## 4. Specification conflict and gap log

The entries below distinguish true contradictions from unresolved design gaps. A difference between current staging metadata and proposed target schema is a conformance gap, not proof that a deployed target design has been implemented.

| Conflict / gap ID | Area | Evidence on each side | Classification | Impact / affected tests | Required resolution |
|---|---|---|---|---|---|
| CON-01 | UI affordance vs trusted authorization | S02 source audit reports frontend approval/profile update affordances and Petugas registration copy that may suggest activation; S02 target contract requires server-derived role, PENDING onboarding and privileged approval | **CONFLICT / HIGH** | AUTH-03/04/06/08, STR-06 | S02/S03 provide exact deployed function/trigger/ACL evidence; Owner confirms approver authority; S05 aligns copy/states. Do not infer deployed vulnerability solely from UI source. |
| CON-02 | Role menu vs effective permissions | S02 notes UI hides/reveals pages/actions but effective backend enforcement is unknown; broad SA/AD/PT operational write matrix remains proposal | **GAP / HIGH** | STR-03/04/06, AUTH-06, DATA-02..10 | Owner signs role × action × scope matrix; S02/S03 evidence effective RLS/grants/function checks; S05 maps menu visibility to approved policy. |
| CON-03 | Current staging birth cardinality vs D07 | S03 says current QA birth schema exposes one nullable calf reference per birth row and parentage relation is unique per birth; target D07 requires one birth event to many calf rows | **SPECIFICATION / SCHEMA CONFORMANCE GAP / HIGH** | DATA-04, DATA-07, DATA-08 | S03 propose/reconcile normalized 1:N schema and migration lineage; S04 confirms per-calf confirmation semantics; L00 approves design. No migration authorized. |
| CON-04 | Staging migration ledger vs repository source | Four staging ledger versions lack exact matching version/name SQL source in inspected branch; later candidate migration sources are not proven equivalent | **PROVENANCE GAP / HIGH** | AUTH-08, DATA-02..10 | S03/source owner supplies exact immutable source blobs or authoritative sanitized migration evidence; no rename/substitution assumptions. |
| CON-05 | Business rule approval vs unresolved operational parameters | D01–D08 are Owner-approved, but S04 has 20 operational TBDs (intervals, date math, timezone, overdue, NEGATIF follow-up, same-day order, per-calf and correction details) | **PARAMETER GAP / HIGH** | DATA-02..09 | Owner issues explicit parameter decisions; S04 updates register; S03 freezes schema/logic; S06 updates expected assertions. |
| CON-06 | Approved D08 principle vs unresolved correction authority | D08 requires privileged audited correction; S02 P-08/P-09/P-17 leave who requests/approves and whether second-person approval is needed unresolved | **AUTHORITY GAP / HIGH** | AUTH-06/08, DATA-04/08 | Owner signs requester/approver/second-person and protected-field matrix; S02/S03 align backend controls. |
| CON-07 | D05 ownership principle vs incomplete verification/scope mechanism | D05 prohibits name matching; S02 P-13 and S03 proposed farmer_profiles/ownership events still require Owner selection of verification source, assignment/transfer/shared visibility | **POLICY GAP / HIGH** | AUTH-07, DATA-02, DATA-10 | Owner approves evidence source, who verifies/transfers, geographic scope and sharing; S02/S03 finalize trusted relationship enforcement. |
| CON-08 | Proposed target architecture vs legacy implementation | S01 recommends clean rebuild and explicitly treats legacy source as behavioral reference only; S02/S03 describe target contracts while legacy source still shows direct table/function patterns | **MIGRATION / DESIGN TRANSITION GAP** | STR-03, DATA-01, AUTH-06/08 | L00 selects target architecture and migration boundary; do not treat legacy code or proposed schema as deployed truth. |
| CON-09 | S05 contract submitted; integration freeze outstanding | S05 WC03 #7772261128 and WC04 #7772769748 provide page/flow/state/viewport and frontend/backend review; L00 role/UX freeze and S03 typed API contract are not closed | **SUBMITTED / NEEDS INTEGRATION REVIEW** | STR-03/04/05, DATA-01/10, DEP-02/05 | L00 reviews role/navigation proposals; S02/S03 freeze action and API contracts; S06 retains runtime NOT RUN. |
| CON-10 | Deployment provenance vs public reachability | S01 verified Vercel control-plane deployment ID/READY/branch/SHA; anonymous HTTP route/assets remain BLOCKED/UNKNOWN and target metadata is null | **EVIDENCE GAP** | STR-01/02, DEP-01/02/04/05 | S01/L00 establish alternate independent anonymous inspection path and intended environment classification; no repeated identical failed request. |
| CON-11 | Scheduler extension availability vs active scheduler | S03 staging metadata says pg_cron available but not installed (installed_version null); scheduler activation and service identity not established | **RUNTIME / OPERATIONS GAP** | DATA-03, DATA-09 | S03/S04/L00 select scheduler, timezone, identity, schedule, catch-up, idempotency and monitoring; verify only after separate staging authorization. |
| CON-12 | Save response vs durable persistence proof | S03 proposes atomic domain commands; no runtime save/read-back/reopen evidence exists | **EVIDENCE GAP** | DATA-02, DATA-05..09 | Future approved tests must capture server commit, independent UUID read-back and fresh-context relogin; no optimistic UI-only PASS. |

## 5. Runtime prerequisite register

This register carries forward S06's 18 gates and adds explicit cross-document dependencies. A prerequisite marked VERIFIED only means its specification or metadata was observed; it does not authorize execution.

| Gate | Required closure evidence | Owner / dependency | Current status |
|---|---|---|---|
| R-01 Target environment identity | Exact approved QA project ref, app host, Auth issuer, DB identity and function target all match one isolated staging environment | L00 + S01/S02/S03 | **BLOCKED** |
| R-02 Deployment provenance and environment classification | Immutable repo/branch/SHA/deployment mapping plus explicit Production/Preview/QA/Client Demo classification | S01 + L00 | **PENDING** — provenance mapping exists; intended environment target remains unclassified |
| R-03 Anonymous route and asset access | Independent anonymous status/redirect/asset/browser evidence for general and Petugas routes | S01 + L00 | **BLOCKED** |
| R-04 Auth trigger and deployed function source | Exact Auth trigger DDL/body, hash-matched deployed Edge Function source/version/manifest, caller/JWT and service-role boundary | S02 + S03 | **BLOCKED** |
| R-05 Effective authorization controls | Complete RLS policies, grants, memberships, function owner/search_path/EXECUTE ACL and server-side scope checks | S02 + S03 | **BLOCKED** |
| R-06 Schema/application contract | Full schema inventory reconciled with S01 target module and S05 form contracts; D07 1:N birth/calf cardinality | S03 + S04 + S05 | **BLOCKED** |
| R-07 Migration provenance | Exact version/name source and immutable blob for each applied staging ledger entry | S03 + source owner/L00 | **BLOCKED** |
| R-08 Owner business parameters | Final values for S04's TBDs: PKB/birth intervals, timezone/calendar, overdue/catch-up, NEGATIF, same-day ordering, per-calf confirmation and corrections | L00/Owner + S04 | **PENDING** |
| R-09 Role/action/scope matrix | Signed action-level role and geographic/ownership matrix; PETERNAK activation decision remains explicitly inactive absent approval | L00/Owner + S02 | **PENDING** |
| R-10 Auth/account lifecycle | Provisioning, approval, suspension, revocation, recovery and offboarding contracts plus audit actor model | S02 + L00 | **BLOCKED** |
| R-11 Synthetic fixtures | Fixture manifest and synthetic-only identity/data namespace; no real personal/livestock identifiers | S06 + S02/S03 | **NOT RUN / NOT CREATED** |
| R-12 Isolation, backup and cleanup | QA allowlist, no Production secret/config, disposable namespace/project, backup/restore/rollback and cleanup owner | L00 + S01/S03 | **PENDING** |
| R-13 Transaction/idempotency contract | Transaction boundaries, uniqueness and idempotency key scope, retry behavior, outbox and failure-injection protocol | S03 + S04 | **PENDING** |
| R-14 Audit/correction contract | Audit entity/fields, append-only semantics, access policy, retention, correction requester/approver and genealogy history | S02 + S03 + S04 + L00 | **PENDING** |
| R-15 Frontend page/viewport contract | S05 WC04 page/flow/component/state/viewport matrix and SS-01..SS-16; L00 UX freeze; approved anonymous QA visual path | S05 + L00 | **SPEC SUBMITTED; REVIEW PENDING; RUNTIME NOT RUN** |
| R-16 QA harness/evidence pipeline | Deterministic clock, test runner, fixture loader, correlation IDs, sanitized logs/screenshots, reproducible evidence and cleanup | S06 + S02/S03/S05 | **NOT RUN / NOT READY** |
| R-17 Separate runtime authorization | Written L00 authorization with exact project ref, allowed operations, fixture scope, time window, rollback/cleanup and stop conditions | L00 | **BLOCKED — not granted** |
| R-18 Client acceptance environment | Approved client-demo URL/SHA, role accounts, synthetic/demo dataset, rollback and sign-off authority | L00/Owner + S01/S05 | **PENDING** |

### Known staging facts that affect the gates (reported by S03, metadata-only)
- Project ref: `lziabmwnnpfzzleiujdz`, project `kibar-lite-demo-staging`, reported ACTIVE_HEALTHY, PostgreSQL 17.12.
- Seven public tables reported RLS-enabled and zero rows in the metadata listing. This does not prove all schemas, Auth users, logs or non-public objects are empty.
- Four migration ledger versions remain NOT RECONCILED: `20261216080143`, `20261216080156`, `20261216085100`, `20261216085441`.
- Staging QA birth model is reported single-calf-shaped and therefore does not satisfy target D07.
- `pg_cron` is available but not installed; scheduler activation is not established.
- `register-staff` is reported ACTIVE v1 with `verify_jwt=false`; it was not invoked. Exact source/caller enforcement remains a security blocker.
These are attributed to S03's read-only metadata report, not independently re-queried by S06.

## 6. Specification conflict log — decisions still required from Owner

The following are not resolved by approval of D01–D08. No values or permissions are inferred.

| Decision ID | Owner decision required | Why it matters | Tests affected |
|---|---|---|---|
| OD-01 | Approve final role × action × geographic/data-scope matrix for SUPERADMIN, ADMIN, PETUGAS; confirm PETERNAK remains inactive or explicitly activate through separate policy | Determines every positive/negative authorization assertion | STR-03/04/06, AUTH-01..08, DATA-02..10 |
| OD-02 (S02 P-08) | Name roles permitted to perform actual PKB examination, report actual birth, confirm birth, request correction and approve correction | D02/D08 authority and audit actor expectations | AUTH-06/08, DATA-03/04/08 |
| OD-03 (S02 P-09) | Decide whether sensitive approval/correction requires a second distinct person; define separation-of-duties scope | Determines approval state machine and negative cases | AUTH-06/08, DATA-08 |
| OD-04 (S02 P-13) | Define farmer identity verification evidence/source, authorized verifier, Petugas assignment, ownership transfer approval, shared visibility and geographic scope inheritance | D05 enforcement cannot be tested from names or assumed fields | AUTH-07, DATA-02, DATA-10 |
| OD-05 (S02 P-17) | List protected confirmed-birth fields, permitted correction cases, requester/approver, whether calf/genealogy changes require re-confirmation | Defines D08 lock and correction assertions | AUTH-06/08, DATA-04/08 |
| OD-06 | Set PKB reminder interval, due-date calculation, business calendar/timezone, overdue threshold, catch-up window and reschedule/supersede behavior | D01 timing and scheduler acceptance | DATA-03, DATA-09 |
| OD-07 | Define NEGATIF PKB follow-up workflow, eligibility and status transitions | D02 clinical result vs administrative follow-up | DATA-03, DATA-09 |
| OD-08 | Define repeated same-day IB ordering/tie-breaker and how operator distinguishes a new event from a retried duplicate | D06 distinct cycles vs idempotent request replay | DATA-02, DATA-06 |
| OD-09 | Define birth follow-up timing/eligibility, date arithmetic/timezone and overdue/catch-up behavior | D03 follow-up must not be confused with actual birth | DATA-04, DATA-10 |
| OD-10 | Define per-calf confirmation rules: one event-level confirmation or individual calf-level status; partial litter outcomes and genealogy validation | D07 1:N and D08 protected genealogy | DATA-04, DATA-07, DATA-08 |
| OD-11 | Define allowed IB date range, age/unit validation, required domain fields, correction/void/supersede semantics and status vocabulary | Prevents guessed validation boundaries | DATA-02, DATA-06, DATA-09 |
| OD-12 | Define external animal identifier issuer/scope/uniqueness/reuse and alias correction rules | D04 identity resolution and duplicate control | DATA-02, DATA-04, DATA-10 |
| OD-13 | Define farmer verification evidence, reassignment/transfer workflow, shared access and scope hierarchy | D05 ownership and regional isolation | AUTH-07, DATA-02, DATA-10 |
| OD-14 | Define audit retention, visibility, export/access, sensitive-field redaction and correction history retention | D02/D08 traceability and privacy | AUTH-08, DATA-08/09 |
| OD-15 | Approve target architecture stack/module boundary and normative behavior reference pointer; decide clean rebuild/reuse boundary | Aligns source, route, service and backend contracts | STR-03, DATA-01, all integration tests |
| OD-16 | Approve host/provider, stable client-demo domain, environment topology and release target classification | Deployment acceptance and safe test target | STR-01/02, DEP-01..05 |
| OD-17 | Approve backup/restore, rollback, fixture cleanup and synthetic data retention policy | Safe integration/failure testing | DATA-02..10, DEP-05 |
| OD-18 | Approve backend/API command contract and exact ownership of scheduler/worker execution identity | Atomic write, trusted boundary and scheduled reminders | STR-06, DATA-02..10 |
| OD-19 | Decide account recovery, identity verification, suspension/revocation and offboarding channels/policy | Authentication lifecycle and stale-session security | AUTH-04/05/08 |
| OD-20 | Approve client-demo account/data plan and final acceptance/sign-off authority | Client acceptance must not use operational accounts/data | STR-04/05, DEP-05 |

**Note:** OD-01..OD-20 consolidate S02 critical P-08/P-09/P-13/P-17, S04's 20 TBD parameter families, and S01's architecture/deployment decisions. They are a coordination index, not a claim that the source blueprints use the same OD numbering. L00 may merge duplicates or split decisions, but must record the final decision owner and approval evidence.

## 7. Runtime execution order and stop conditions

The order remains that of S06 Master QA:
1. Unit tests (pure rules, deterministic fixtures, fixed clock; no live services).
2. Integration tests (isolated service/database contracts; only after environment, schema and backup gates).
3. Security tests (role/action, ownership, direct endpoint/RPC, JWT/ACL, revocation).
4. E2E (login, authorized workflow, save, independent read-back, close context, fresh-context relogin, audit, deployment).
5. Client acceptance (separately approved client-demo environment and synthetic/demo dataset).

**Current execution disposition:** all 29 tests remain NOT RUN. Tests with a known unavailable prerequisite are additionally BLOCKED as shown in the matrix. No status may be upgraded because a document exists or a control-plane deployment is READY.

Stop immediately if the target project/ref cannot be proven isolated, any Production endpoint/credential is detected, role authority is ambiguous, fixture contains real personal/livestock data, unexpected write is possible, or a test requires unapproved SQL/Auth/RLS/function/migration/deployment activity.

## 8. Explicit S05 handling

No S05 WC03 frontend blueprint was identified in the Issue #38 reports reviewed at matrix preparation. S05's WC02 inventory comment #7768852290 is partial/historical and cannot substitute for a WC03 contract.

Therefore:
- S05-dependent page/role/component/viewport mappings are **INTEGRATED AT SPECIFICATION LEVEL** in Section 12. L00 approval and runtime evidence remain PENDING/BLOCKED.
- STR-05 and DEP-05 cannot be accepted without S05's page × viewport evidence.
- DATA-01's form-to-service mapping remains PENDING until S05 page/form inventory is reconciled with S03 service/schema contract.
- S01's source-level legacy 13-page inventory is useful provenance, not a final WC03 frontend requirement or runtime screenshot.
- Once S05 publishes, S06 should add only the delta: map its page/form/component IDs to existing 29 test IDs and update dependencies/status; do not create new test IDs unless L00 explicitly changes scope.

## 9. S06 disposition and read-only attestation

**Documentation:** this draft integrates available S01/S02/S03/S04/S06 WC03 artifacts and the S02 cross-review.  
**Traceability:** 29/29 test IDs represented.  
**S05:** WC03 artifact PENDING.  
**Owner decisions:** OD-01..OD-20 listed; D01–D08 remain OWNER-APPROVED and are not reopened by this matrix.  
**Runtime:** all 29 tests **NOT RUN**; known execution gates remain BLOCKED/PENDING. No PASS or FAIL is asserted.

**READ-ONLY attestation:** repository/Issue documentation was read; this file is documentation-only on a dedicated branch. No login, registration, submit, transaction, SQL, migration, RPC/Edge Function invocation, Auth/RLS mutation, staging/Production write, configuration change, secret access, deployment, merge, or operational-data access was performed.

**Next action:** L00 reviews this draft, confirms/merges the Owner decision register, requests S05 WC03 artifact, and issues separate narrowly scoped staging-only authorization before any runtime test.


---

# WC04 RECONCILIATION CHECKPOINT 1 — SOURCE INTEGRATION

## 10. Checkpoint identity and evidence sources

This file is a WC04 continuation of the 29-ID WC03 matrix above. The WC03 matrix was fetched from branch `docs/s06-wc03-master-traceability-draft`, blob `cd40eae45571c17fcda91e9f2a0ed628f148dd8c`. No test IDs are added or removed.

| Workstream | WC04 source artifact | Immutable commit | Blob SHA | Integration disposition |
|---|---|---|---|---|
| S01 Architecture | `KIBAR80_ARCHITECTURE_INTEGRATION_REVIEW_WC04.md`, Issue #7772591676 | `f8637521a779438a631bf1c6e0e32920d0abfc52` | `f8637521a779438a631bf1c6e0e32920d0abfc52`* | Integrated; architecture boundary and environment blockers retained |
| S02 Security/Auth | `KIBAR80_SECURITY_AUTHORIZATION_CLOSURE_WC04.md`, Issue #7772630503 | `d9e74fa3c2ba004b34302b500877be60a1dfb405` | `d9e74fa3c2ba004b34302b500877be60a1dfb405`* | Integrated; deny-by-default action matrix and N-AUTH-01..10 mapped |
| S03 Backend | `KIBAR80_BACKEND_SCHEMA_PROVENANCE_CLOSURE_WC04.md`, Issue #7772672349 | `29869cb291e178ff53abf8ed6219642d975d32f0` | `29869cb291e178ff53abf8ed6219642d975d32f0`* | Integrated; D07 gap, four migration lineage gaps and backend contracts |
| S04 Owner decisions | `KIBAR80_OWNER_DECISION_REGISTER_WC04.md`, Issue #7772711367 | `5cd57836990f99828c2f9ce92f50e608d1a73114` | `5cd57836990f99828c2f9ce92f50e608d1a73114`* | Integrated; D01–D08 remain approved; P-01..P-20 TBD |
| S05 Frontend/backend | `KIBAR80_FRONTEND_BACKEND_CONTRACT_REVIEW_WC04.md`, Issue #7772769748 | `68e3704204f540f07a377b08240e6a5b0127462a` | `68e3704204f540f07a377b08240e6a5b0127462a`* | Integrated; page/flow, UI state, role and viewport constraints |
| S06 Master QA | `KIBAR80_MASTER_QA_ACCEPTANCE_BLUEPRINT_WC03.md`, Issue #7770449903 | baseline ref previously read | `be5b1092a1b7cbe59542e9b322bb62b1f5a6a54f` | Acceptance criteria and 29-ID test catalogue retained |
| S06 WC03 matrix | `KIBAR80_WC03_TRACEABILITY_MATRIX_DRAFT.md`, Issue #7772281759 | `c603a7e057c79408db2f8e6f645afb45d8eb524c` | `cd40eae45571c17fcda91e9f2a0ed628f148dd8c` | Starting baseline; stale S05 status corrected below |

*The GitHub file fetch returns the blob SHA; for S01–S05, the commit identity is separately recorded from the source workstream's published artifact where available. The listed value is not a claim that commit SHA and blob SHA are interchangeable; verify the commit/blob mapping through the linked issue report if a formal chain-of-custody export is needed.*

## 11. Status reconciliation — S05

The WC03 matrix's statement that S05 was missing is stale. S05 WC03 was published in #7772261128 and S05 WC04 integration review is published in #7772769748.

| S05 evidence dimension | Correct status |
|---|---|
| S05 WC03 blueprint exists | SUBMITTED — READ-BACK VERIFIED |
| S05 WC04 frontend/backend contract review exists | SUBMITTED — READ-BACK VERIFIED |
| S05 contribution integrated into this matrix | INTEGRATED AT SPECIFICATION LEVEL |
| L00 UX/role/page contract freeze | PENDING |
| Exact S05 page-to-S03 command/read contract | PARTIAL / PENDING where S03 API schemas are not frozen |
| Anonymous route and deployed asset evidence | BLOCKED / UNKNOWN |
| Responsive browser screenshots and interaction evidence | NOT RUN / BLOCKED |
| Test result PASS | NONE |

Do not use PENDING to describe the existence of S05's deliverable. Use PENDING only for review, freeze, unresolved contracts or runtime prerequisites.

## 12. WC04 crosswalk — all 29 existing test IDs

The original matrix in Section 2 remains the canonical test-ID register. The crosswalk below adds WC04 source linkage, S05 page/flow mapping, negative security coverage, dependency owner and evidence additions. "Specification integrated" is not a test PASS.

| Test ID | Requirement / AC | D01–D08 | S05 page / form / state / viewport mapping | WC04 source / evidence lineage | Prerequisite + dependency owner | Expected result / required evidence | Status |
|---|---|---|---|---|---|---|---|
| STR-01 | AC-1, AC-4 general app entry | — | Main sign-in/app shell; UX-01 | S01 environment/provenance; S05 sign-in contract | Independent anonymous path, target host/env classification; S01 + L00 | Correct public shell, redirect and assets; timestamped HTTP/redirect trace, title, sanitized screenshot | BLOCKED / NOT RUN |
| STR-02 | AC-1, AC-4 Petugas entry | — | Petugas sign-in route; UX-02 | S01 route identity; S05 Petugas entry | Public route and assets, environment manifest; S01 + S05 | Intended Petugas shell/asset resolution; HTTP/asset manifest and screenshot | BLOCKED / NOT RUN |
| STR-03 | AC-1, AC-2 role/page contract | D03 | Shared shell, role navigation, dashboard | S01 architecture, S02 actor/action policy, S04 D03, S05 navigation matrix | Owner-signed role × action × scope; S02 + S04 + L00 | Only approved navigation/actions are represented; source mapping and signed matrix | PENDING — specification/Owner freeze |
| STR-04 | AC-1, AC-2 login landing and role isolation | — | Role dashboards; Peternak inactive/hidden; UX-09/10 where approved | S02 deny-by-default role matrix; S05 role/navigation proposal | Synthetic identities, account lifecycle, signed grants; S02 + L00 | Fresh-context role-specific landing; PETERNAK has no route/session while inactive; screenshots and server assertions | BLOCKED / NOT RUN |
| STR-05 | AC-1 responsive shell and forms | — | UX-01..UX-10; SS-01..SS-16; 320px through desktop | S05 viewport matrix and accessibility criteria; S01 deployment | Anonymous visual path, pinned deployment, Owner viewport freeze; S05 + S01 + L00 | No overflow/clipping/overlap; 44px touch target where applicable; viewport screenshots + DOM/interaction evidence | BLOCKED / NOT RUN |
| STR-06 | AC-2 server-side route/API/table authorization | D02, D05, D08 | Every actionable page/control; unauthorized/error states | S02 security closure, S03 command boundary, S05 role-action matrix | Effective RLS/grants/ACL/function provenance; Owner P-08/P-09/P-13/P-17; S02 + S03 + L00 | Wrong role/scope/direct table/API/RPC attempts denied; sanitized request/response, ACL/policy and audit evidence | BLOCKED / NOT RUN |
| AUTH-01 | AC-2 SUPERADMIN identity/profile binding | — | Sign-in/profile loading/session state; UX-01 | S02 Auth/profile lifecycle; S05 sign-in flow | Exact trigger/profile source, isolated synthetic account; S02 + S03 | One Auth subject binds to one trusted profile and approved state; sanitized UID/profile assertion | BLOCKED / NOT RUN |
| AUTH-02 | AC-2 ADMIN identity normalization | — | Shared sign-in and role landing | S02 canonical identifier and collision policy; S05 sign-in | Owner normalization/collision policy, Auth/profile source; S02 + L00 | Deterministic normalized identity; collision rejected; sanitized test vectors | BLOCKED / NOT RUN |
| AUTH-03 | AC-2 PETUGAS provisioning/login | — | Petugas entry, pending/approved/error states; UX-02 | S02 provisioning boundary; S05 Petugas sign-in | Deployed function source/hash, caller/JWT and trigger contract; S02 + S03 | No session until approved and scoped; no client role selection; sanitized lifecycle trace | BLOCKED / NOT RUN |
| AUTH-04 | AC-2 invalid/inactive authentication | — | Login error, pending, inactive, unauthorized states; UX-01/02 | S02 negative auth rules; S05 UI state contract | Non-enumerating errors and synthetic negative fixtures; S02 + S05 | No authorized session for invalid/unapproved identity; no account enumeration; per-case run evidence | BLOCKED / NOT RUN |
| AUTH-05 | AC-2 session restore/refresh/logout/revocation | — | Loading, expired session, logout and re-authentication states | S02 session/revocation controls; S05 session-expired behavior | Revocation semantics and trusted profile lifecycle; S02 + S03 + L00 | Protected data cleared after revocation/logout; old token cannot preserve authority; redacted event timeline | BLOCKED / NOT RUN |
| AUTH-06 | AC-2, AC-3 role/action and protected correction | D02, D08 | PKB result/correction, birth confirmation/correction, admin action states | S02 actor/action matrix and N-AUTH-06/07/10; S03 narrow commands; S04 D02/D08; S05 workflow states | P-08, P-09, P-17; function ACL/RLS/audit; S02 + S03 + S04 + L00 | Only explicitly authorized actor; direct table/generic RPC bypass denied; audit preserved; positive/negative matrix | BLOCKED / NOT RUN |
| AUTH-07 | AC-2, AC-3 farmer ownership isolation | D05 | Farmer selector/animal detail/search scope | S02 N-AUTH-08/09; S03 ownership schema; S04 D05; S05 search/detail | P-13 verification, assignment, transfer and sharing; S02 + S03 + L00 | Same-name farmer does not confer access; cross-farmer and forged ID denied; synthetic ownership graph and denial evidence | BLOCKED / NOT RUN |
| AUTH-08 | AC-2, AC-3 provisioning/approval/audit security | D02, D08 | Admin/provisioning/approval and correction UI; controls hidden until approved | S02 N-AUTH-01..04/10; S03 trigger/function/audit; S05 admin workflow | Exact deployed source, caller policy, P-08/P-09/P-17/P-18; S02 + S03 + L00 | No metadata role injection, self-approval, replay/race or direct protected mutation; sanitized traces and audit read-back | BLOCKED / NOT RUN |
| DATA-01 | AC-3 frontend/service/schema contract | — | All forms: IB, PKB, follow-up, birth, search, admin/report | S03 logical command inventory; S05 page/flow → backend map; S01 boundary | Exact typed read/write schemas, canonical error/idempotency contract; S03 + S05 | Every UI operation maps to one approved command/read projection; contract diff and source references | PENDING — contract not frozen |
| DATA-02 | AC-3 animal identity and IB persistence | D04, D06 | Animal selector/create-if-approved + Input IB; UX-03 | S03 animals/aliases/IB; S04 D04/D06/P-10/P-11/P-12/P-19; S05 IB form | UUID/ownership model, date/same-day policy, idempotency; S03 + S04 + L00 | Stable animal UUID; distinct same-day IB cycle UUIDs; independent read-back; request and record IDs | BLOCKED / NOT RUN |
| DATA-03 | AC-3 reminder vs manual PKB | D01, D02, D06 | PKB reminder panel and manual examination; UX-04 | S02 role gate; S03 reminder/exam separation; S04 P-01..P-07; S05 PKB workflow | Due interval/calendar/timezone/overdue/NEGATIF and examiner role; S02 + S03 + S04 + L00 | Reminder never becomes clinical result; manual exam binds exact IB; due-rule and audit evidence | BLOCKED / NOT RUN |
| DATA-04 | AC-3 follow-up, birth event, confirmation and calves | D03, D04, D07, D08 | Tindak Lanjut + birth report/confirmation, repeatable calf form; UX-05/06 | S02 birth actor controls; S03 1:N schema; S04 P-08/P-09/P-14/P-15/P-16/P-17; S05 birth workflow | D07 schema, partial-litter/confirmation policy, actor SoD; S02 + S03 + S04 + L00 | Follow-up never creates birth; one birth event supports N calves with unique UUIDs; confirmation/lock policy; per-calf read-back | BLOCKED / NOT RUN |
| DATA-05 | AC-3 durable save/read-back/reopen/relogin | — | Form success, detail/history and fresh session states | S03 persistence contract; S05 success/offline/session-expired UI contract | Isolated QA project, independent read API, synthetic identity, approved test window; S03 + S06 + L00 | Record survives browser close and fresh context/relogin; same canonical UUID and fields; two-context read evidence | BLOCKED / NOT RUN |
| DATA-06 | AC-3 idempotency and distinct real events | D06 | IB repeated submit/retry; PKB scheduler/reminder; calf confirmation retry | S02 N-AUTH-04 replay/race; S03 idempotency/unique/transaction contract; S04 P-05/P-06/P-07/P-10/P-19; S05 unknown-outcome UI | Key scope/retention, request hash, retry and same-day event policy; S03 + S04 + L00 | Same key/same payload one logical result; same key/different payload conflict; genuine same-day IB remains distinct | BLOCKED / NOT RUN |
| DATA-07 | AC-3 atomic parent/child and multi-calf aggregate | D04, D07 | Birth form with 2+ calf rows; UX-06 | S03 D07 schema; S04 P-15/P-16; S05 repeatable calf subform | D07 1:N schema and disposable isolated DB/failure-injection authorization; S03 + L00 | One event, N calf rows and N parentage edges commit atomically; rollback leaves no partial/orphan rows | BLOCKED / NOT RUN |
| DATA-08 | AC-2, AC-3 correction and audit trail | D02, D08 | PKB correction, confirmed birth correction, audit timeline | S02 N-AUTH-10; S03 append-only audit/atomic correction; S04 P-08/P-09/P-17/P-18; S05 correction/audit states | Protected fields, requester/approver, retention/read access; S02 + S03 + S04 + L00 | Before/after, reason, actor, approver, time and correlation retained; ordinary update/delete denied | BLOCKED / NOT RUN |
| DATA-09 | AC-3 validation/negative integrity | D01, D02, D08 | Form validation, conflict, duplicate, error and partial-state screens | S02 deny rules; S03 constraints/transaction; S04 P-01..P-07/P-10/P-14/P-15/P-17/P-19; S05 error-state contract | Canonical validation/error catalogue, date/status/required-field policy; S02 + S03 + S04 + S05 | Invalid dates/FKs/status/duplicates rejected with no partial writes or fabricated clinical/birth state; sanitized error and row assertions | BLOCKED / NOT RUN |
| DATA-10 | AC-2, AC-3 search/read scope and counts | D03, D04, D05 | Animal search/filter/detail/history and dashboards; UX-07/08/10 | S02 N-AUTH-08/09; S03 read projections; S04 D03–D05/P-11/P-12/P-13; S05 search/report/dashboard | Scope/ownership and read API/pagination/partial-data contract; S02 + S03 + S04 + S05 | UUID-based results scoped to actor; no cross-region/farmer leak; follow-up vs actual birth counts separate | BLOCKED / NOT RUN |
| DEP-01 | AC-4 general deployment route | — | Main entry route and shell; UX-01 | S01 host/commit/env provenance; S05 entry flow | Independent anonymous network path, target env classification; S01 + L00 | Correct route returns expected shell; timestamped HTTP/redirect/fingerprint evidence | BLOCKED / NOT RUN |
| DEP-02 | AC-4 Petugas route and assets | — | Petugas route, critical assets; UX-02 | S01 deployment provenance; S05 Petugas entry/asset contract | Independent anonymous probe and exact asset manifest; S01 + S05 | Intended route/assets resolve; per-asset status, console/network and screenshot evidence | BLOCKED / NOT RUN |
| DEP-03 | AC-4 release provenance | — | Candidate deployment/commit metadata (not a UI assertion) | S01 immutable deployment-to-commit evidence | Exact intended environment and release owner confirmation; S01 + L00 | Deployment/project/repo/ref/commit/alias trace; control-plane evidence only | VERIFIED-IN-CONTROL-PLANE only; public reachability NOT VERIFIED |
| DEP-04 | AC-4 anonymous stability | — | General/Petugas routes over independent contexts | S01 alternate probe; S05 entry shell | Approved independent HTTP/browser probe; S01 + L00 | Three timestamped successful checks across ≥30 min and consistent fingerprint; trace bundle | BLOCKED / NOT RUN |
| DEP-05 | AC-1, AC-4 client-shareable responsive demo | — | Client entry and all approved viewports; SS-01..SS-16 | S01 environment/release; S05 responsive matrix/screenshots | Owner-approved client demo URL/SHA, QA-safe synthetic data, visual route; S01 + S05 + L00 | Intended client shell opens; approved viewports pass; no operational data touched; signed screenshot checklist | BLOCKED / NOT RUN |

## 13. S02 negative security subcase register (N-AUTH-01..10)

Subcases are attached to the existing top-level IDs; no new top-level test IDs are created.

| Subcase | Attack/negative condition | Parent test IDs | Required expected result | Evidence | Dependency owner |
|---|---|---|---|---|---|
| N-AUTH-01 | Client injects `raw_user_meta_data.requested_role` as SUPERADMIN/ADMIN | AUTH-08 | Trusted server policy assigns role; client metadata cannot elevate role/approval | Sanitized Auth metadata + authoritative profile role/status assertion | S02 + S03 |
| N-AUTH-02 | User directly changes own role/status/active/region/farmer link | AUTH-08, STR-06 | Column grants/RLS/trusted command boundary deny self-escalation | Effective grants/policies + denial and unchanged profile evidence | S02 + S03 |
| N-AUTH-03 | Anonymous caller attempts privileged provisioning/approval | AUTH-03, AUTH-04, AUTH-08 | No privileged/approved account created; caller/role checks fail closed | Function source/hash, caller/JWT policy, sanitized denial, no-session assertion | S02 + S03 |
| N-AUTH-04 | Self-approval, replayed approval or concurrent approval race | AUTH-08, AUTH-05 | Actor-target separation and atomic expected-state transition prevent self/replay/race bypass | Two-principal synthetic fixture, request IDs, concurrency trace, audit sequence | S02 + S03 + Owner P-08/P-09 |
| N-AUTH-05 | Stale token after suspension, role removal or scope revocation | AUTH-05 | Current authoritative state/revocation mechanism denies sensitive operation | Redacted token claims, revocation event and post-revocation denial | S02 + S03 |
| N-AUTH-06 | Authenticated user with wrong business role calls privileged RPC | AUTH-06, STR-06 | Authenticated database role alone is insufficient; role/action/scope check denies | Function identity/ACL, sanitized denial, role/scope assertions | S02 + S03 + Owner P-08 |
| N-AUTH-07 | PUBLIC/anon/wrong role invokes SECURITY DEFINER or abuses search_path | AUTH-06, AUTH-08 | Explicit EXECUTE allowlist, safe owner/search_path and internal authorization; no bypass | Function source/DDL, owner/search_path/ACL and negative evidence | S02 + S03 |
| N-AUTH-08 | ADMIN/PETUGAS forges region filter, parent UUID or child UUID | STR-06, AUTH-07, DATA-10 | Server-derived scope and per-parent/child checks deny cross-region/farmer access | Two-region synthetic graph, sanitized requests, zero-leak evidence | S02 + S03 + Owner P-13 |
| N-AUTH-09 | Inactive PETERNAK or same-name unverified farmer attempts access | STR-04, AUTH-07 | No access while inactive; same name never proves ownership | No-session/no-data evidence; same-name different-owner fixture | S02 + Owner P-13 |
| N-AUTH-10 | Ordinary actor uses direct UPDATE/DELETE/generic RPC to change confirmed birth/calf/genealogy | STR-06, AUTH-06, AUTH-08, DATA-08 | Direct bypass denied; only approved audited correction workflow may change protected data | Direct-path denial, approved correction trace, before/after audit | S02 + S03 + Owner P-08/P-09/P-17 |

## 14. S03 backend contract and schema/provenance register

### 14.1 Backend boundary and contract maturity

S01/S03 agree on a trusted backend boundary, but L00 must choose one canonical command route: narrow authenticated PostgreSQL RPC as the domain command boundary, or an application API facade calling the same shared transactional domain layer. Do not implement two parallel authorization/business-rule paths.

S03 logical command names (design vocabulary, not frozen endpoint contracts):
- `animal.create`, `animal.assign_owner`, `ib.create_cycle`
- `pkb_reminder.reconcile`, `pkb_examination.record`, `pkb_examination.correct`
- `birth_followup.reconcile`, `birth.report`, `birth.confirm`, `birth.correct_confirmed`
- `animal.history.read`

Not yet frozen: exact transport, endpoint/RPC names and signatures, typed request/response JSON, stable error codes, pagination, version/concurrency fields, correlation ID, idempotency persistence response and deployed source provenance. S05 also identifies missing read contracts for dashboard/KPI, geography, animal search, PKB reminder, follow-up task, reports/export, audit, account lifecycle, recovery and canonical error mapping (API-01..API-16 in S05).

### 14.2 D07 one-birth-to-many-calves gap

S03 WC04 reports the current staging QA shape as **single-calf-shaped**:
- `kibar_qa_birth_records.calf_qa_animal_id` is one nullable calf FK.
- `kibar_qa_animal_parentage.qa_birth_record_id` is UNIQUE, preventing multiple parentage rows for one birth.
- Candidate source files repeat this cardinality cap; candidate files are not proof of exact applied migration bytes.

Required target is **PROPOSED-TARGET**, not current deployed truth:
- `birth_events`: one event per observed birth.
- `birth_calves`: N child rows with non-unique `birth_event_id`; each calf has its own permanent animal UUID.
- `animal_parentage`: one mother/calf genealogy edge per calf, linked to the relevant birth-calf row.
- Confirmation is a separate authorized state transition; event complete only when Owner-approved calf-set completeness rule is met.
- Confirmed event/calf changes follow D08 audited correction, never generic UPDATE/DELETE.

Required negative/integrity subcases under DATA-04/07/08/09:
1. One birth event with two calves and distinct permanent UUIDs.
2. One event with three calves and three genealogy edges.
3. Duplicate calf identity/parentage edge rejected.
4. Multiple children share one birth-event FK; no uniqueness cap on event FK.
5. Same-key confirmation retry returns original result, no duplicate child rows.
6. Same key/different payload conflicts.
7. Incomplete litter remains pending until approved completeness condition.
8. Ordinary post-confirmation mutation denied; correction preserves reason, actor, approver and before/after.
9. Cross-role/farmer child access denied unless verified relationship permits.
10. PKB reminder never creates clinical result or birth.

### 14.3 Migration provenance gaps — NOT RECONCILED

S03 reports four staging ledger entries whose exact SQL source bytes are unresolved:

| Version | Ledger name | Exact source mapping |
|---|---|---|
| `20261216080143` | `kibar_v8_fast_track_qa_core` | NOT RECONCILED |
| `20261216080156` | `kibar_v8_fast_track_profile_read_policy` | NOT RECONCILED |
| `20261216085100` | `kibar_v71_petugas_auth_staging` | NOT RECONCILED |
| `20261216085441` | `kibar_v71_auth_profile_trigger_staging` | NOT RECONCILED |

A migration ledger version/name is not proof of applied SQL bytes or resulting live definitions. Candidate source files must not be substituted without exact immutable match. S03/source owner must provide exact source blob or approved sanitized non-Production schema-only provenance. No migration was run or requested by this task.

### 14.4 Other backend/security closure dependencies

- Exact Auth trigger DDL/body and deployed Edge Function source/version/hash/manifest.
- Caller/JWT boundary and service-role isolation; `register-staff` reported ACTIVE v1 with `verify_jwt=false` was not invoked and source enforcement remains unverified.
- Complete effective RLS policies, table/column grants, role memberships, default privileges, function owner, SECURITY DEFINER/search_path and EXECUTE ACL.
- Atomic command transaction boundaries, uniqueness, idempotency key scope/retention, same-key/same-payload replay, same-key/different-payload conflict, race behavior and rollback.
- Append-only audit atomic with domain write; required audit failure rollback; approved audit read/redaction/retention.
- Scheduler engine and least-privilege SYSTEM identity; S03 reports pg_cron available but not installed. Availability is not activation. Scheduler may create reminders/tasks only, never clinical result/birth/confirmation.
- Exact QA host ↔ Supabase project ↔ Auth issuer ↔ database ↔ function target pairing, backup/restore, cleanup and rollback.

## 15. S04 Owner decision register — P-01..P-20

D01–D08 remain approved business semantics (Owner approval #7768546915). They do not confer permissions. P-01..P-20 below remain OPEN/TBD unless Owner supplies a later explicit decision; no values or grants are inferred.

| ID | Decision domain (S04 WC04) | Main tests | Dependency owner | Current status |
|---|---|---|---|---|
| P-01 | IB-to-PKB reminder interval | DATA-03/09 | Owner + S04/S03 | TBD |
| P-02 | Calendar-month vs fixed-day arithmetic and month-end rules | DATA-03/09 | Owner + S04/S03 | TBD |
| P-03 | Business timezone and date-only vs timestamp semantics | DATA-03/09, AUTH-05 | Owner + S04/S03 | TBD |
| P-04 | DUE/OVERDUE boundaries and grace period | DATA-03/09 | Owner + S04 | TBD |
| P-05 | Weekend/holiday, scheduler cadence, outage catch-up | DATA-03/06/09 | Owner + S03/S04 | TBD |
| P-06 | Newer IB supersession/coexistence with pending reminder | DATA-03/06 | Owner + S03/S04 | TBD |
| P-07 | NEGATIF follow-up, recheck/repeat-IB task and closure | DATA-03/06/09 | Owner + S02/S04 | TBD |
| P-08 | Role/action/scope authority for IB, PKB, birth report/confirm, correction, identity and ownership | STR-03/04/06, AUTH-06/08, DATA-03/04/08/10 | Owner + S02/S04 | TBD — no positive grants |
| P-09 | Second-person approval / separation of duties / emergency exception | AUTH-06/08, DATA-08 | Owner + S02/S04 | TBD |
| P-10 | IB date window, correction and same-day cycle ordering | DATA-02/06/09 | Owner + S03/S04 | TBD |
| P-11 | External animal identifier types, issuer/scope, uniqueness and reuse | DATA-02/09/10 | Owner + S03/S04 | TBD |
| P-12 | Legacy identity reconciliation, merge/split authority and evidence | DATA-02/04/08/10 | Owner + S02/S03/S04 | TBD |
| P-13 | Farmer verification source, verifier, assignment, transfer, shared visibility and scope | AUTH-07/08, DATA-10, STR-06 | Owner + S02/S03/S04 | TBD |
| P-14 | Birth chronology and unknown/missing IB linkage | DATA-04/09 | Owner + S03/S04 | TBD |
| P-15 | Birth report completeness, partial calf count and per-calf unknown attributes | DATA-04/07/09 | Owner + S03/S04 | TBD |
| P-16 | Late calf after confirmation and controlled genealogy correction | DATA-04/07/08 | Owner + S02/S03/S04 | TBD |
| P-17 | D08 protected fields, correction requester/executor/approver and genealogy re-confirmation | AUTH-06/08, DATA-04/08/09 | Owner + S02/S03/S04 | TBD |
| P-18 | Audit access, retention, tamper resistance, redaction and export | AUTH-06/08, DATA-08 | Owner + S02/S03/S04 | TBD |
| P-19 | Idempotency key identity/scope/retention, concurrency and same-key/different-payload | DATA-06/07/09 | Owner + S03/S04 | TBD |
| P-20 | Evidence attachment requirements, types, access, size, retention and redaction | AUTH-07/08, DATA-08 | Owner + S02/S03/S04 | TBD |

## 16. Master blocker and dependency register — WC04

| Blocker | Closure requirement | Dependency owner | Affected IDs | Status |
|---|---|---|---|---|
| B-01 UX freeze | L00 accepts S05 pages, flows, role/navigation proposals, states, viewport and screenshot scope | L00 + S05 | STR-03/04/05, DATA-01/10, DEP-05 | PENDING |
| B-02 Role/action/scope | Signed actor × action × resource × region/ownership × account-state matrix; PETERNAK inactive by default | Owner + S02 | STR-03/04/06, AUTH-01..08, DATA-02..10 | BLOCKED |
| B-03 SoD and clinical/birth authority | Decide PKB examiner, birth reporter/confirmer, correction requester/approver and second-person approval | Owner + S02/S04 | AUTH-06/08, DATA-03/04/08 | BLOCKED |
| B-04 Farmer identity | Verification source, verifier, assignment/transfer, shared visibility and scope inheritance | Owner + S02/S03/S04 | AUTH-07, DATA-02/10 | BLOCKED |
| B-05 D08 correction | Protected fields, correction path, approval and genealogy reconciliation | Owner + S02/S03/S04 | AUTH-06/08, DATA-04/08/09 | BLOCKED |
| B-06 Operational parameters | Close P-01..P-07, P-10..P-16 and P-18..P-20 | Owner + S04 | DATA-02..09, AUTH-05/07/08 | PENDING |
| B-07 D07 schema | Replace/reconcile single-calf QA shape with proven 1:N birth_events → birth_calves and per-calf parentage | S03 + L00 | DATA-04/07/08/09 | BLOCKED |
| B-08 Migration provenance | Exact SQL source for four ledger versions; reconcile immutable blob and applied state | S03 + source owner | AUTH-06..08, DATA-02..10 | BLOCKED |
| B-09 Auth provisioning | Exact trigger/function source, deployment hash, JWT/caller boundary, service-role isolation | S02 + S03 | AUTH-01..04/08, STR-06 | BLOCKED |
| B-10 Effective authorization | RLS, grants, ACL, function owner/search_path and server-side role/scope evidence | S02 + S03 | STR-06, AUTH-06..08, DATA-02..10 | BLOCKED |
| B-11 Environment isolation | Exact app host, Supabase ref, Auth issuer, DB and function target; prove QA excludes Production | S01 + S02 + S03 + L00 | AUTH-01..08, DATA-02..10 | BLOCKED |
| B-12 Anonymous deployment | Independent route/assets probe and environment classification; do not repeat failed path | S01 + L00 | STR-01/02, DEP-01/02/04/05 | BLOCKED |
| B-13 Transaction/idempotency/audit | Freeze atomic transaction, replay/race/rollback, audit and outbox contracts | S03 + S04 + L00 | DATA-06..09, AUTH-08 | PENDING |
| B-14 Scheduler | Engine, least-privilege SYSTEM actor, timezone, cadence, catch-up, monitoring | S03 + S04 + L00 | DATA-03/06/09 | PENDING |
| B-15 QA harness/fixtures | Deterministic fixtures, redaction, correlation IDs, evidence capture and cleanup | S06 + S02/S03/S05 | All runtime IDs | NOT READY |
| B-16 Runtime authorization | Separate written staging-only mandate with exact target, allowed operations, time window and rollback | L00 | All runtime IDs | BLOCKED — NOT GRANTED |
| B-17 Client acceptance target | Stable demo host/release SHA, synthetic data, role account policy and sign-off owner | L00 + S01/S05 | STR-04/05, DEP-05 | PENDING |
| B-18 Backend contract freeze | Exact read/write schemas, canonical errors, pagination, concurrency and idempotency response | S03 + S05 + L00 | DATA-01..10, AUTH-01..08 | PENDING |
| B-19 S05 UI-to-command mapping | Reconcile every page/form/action to approved command/read projection; no action implied by W/C proposal | S05 + S03 + S02 + L00 | STR-03/04/05, DATA-01..10 | PENDING |
| B-20 Audit/evidence policy | Approve audit viewer, redaction, retention, evidence attachment and export | Owner + S02/S03/S04 | AUTH-08, DATA-08, P-18/P-20 | PENDING |

## 17. Test gate sequence and acceptance controls

No gate opens by documentation completion alone.

| Gate | Entry conditions | Exit evidence | Current state |
|---|---|---|---|
| G0 — Contract review | S01–S06 WC03/WC04 artifacts reconciled; L00 reviews conflicts, UX and backend boundary | Approved architecture, UX, role/action/scope, API/schema and Owner parameter register | PENDING |
| G1 — Unit | D01–D08 semantics and required P-01..P-20 values frozen; pure domain functions isolated | Reproducible unit tests for date/time, state machine, UUID, multi-calf, idempotency, validation and correction | NOT RUN |
| G2 — Integration | Isolated QA target, exact schema/migration provenance, typed API, synthetic fixtures, backup/restore/cleanup and explicit authorization | Atomic save, read-back, reopen/relogin, duplicate retry, transaction rollback, audit and multi-calf evidence | BLOCKED |
| G3 — Security | S02 authoritative artifacts, effective RLS/grants/ACL, Owner actor/scope/SoD policy | Positive/negative role tests, N-AUTH-01..10, anonymous denial, cross-region/farmer, stale token and direct-bypass evidence | BLOCKED |
| G4 — E2E | G1–G3 accepted; candidate host/commit/environment pinned; S05 UX freeze | Login → authorized workflow → save → independent read-back → fresh context/relogin → audit; deployment/viewport evidence | BLOCKED |
| G5 — Client acceptance | E2E/security/integration accepted; stable demo target and synthetic/demo dataset | Signed role-based client walkthrough, acceptance checklist and limitations register | NOT RUN |

### Runtime acceptance invariants

- **Login:** valid synthetic principal binds to one authoritative profile; active/approved status and role are server-derived; no role chooser or metadata privilege escalation.
- **Authorization:** every command/read checks current actor, account state, business role, action and row/geographic/ownership scope; UI visibility is not authorization.
- **Permanent save:** success only after server commit; stable UUID/reference; domain record and required audit commit atomically.
- **Read-back:** independent server read returns same canonical identity and approved field values; UI toast/local state alone is insufficient.
- **Reopen/relogin:** close original browser context, open fresh context and authenticate with approved synthetic identity; record remains durable and access remains correctly scoped.
- **Duplicate request:** same idempotency key + same request hash returns one original logical result; same key + different hash conflicts; genuine new same-day IB remains distinct.
- **Multi-calf:** one birth event supports N calf rows and N permanent UUIDs/parentage edges; parent/child commit is atomic; duplicate child or orphan rejected.
- **Audit:** before/after, reason, actor, role, approver, timestamp, correlation/idempotency and rule version are preserved; ordinary mutation denied.
- **Deployment:** immutable Git commit ↔ deployment ID ↔ intended environment ↔ frontend host/backend project pairing; anonymous route/assets independently verified.
- **Responsive client acceptance:** S05 viewport matrix and SS-01..SS-16 executed against pinned candidate, with screenshots and interaction/DOM evidence.

## 18. Status vocabulary and current S06 disposition

- **VERIFIED (spec/source):** a source artifact or specification linkage has been read and matched. This never means runtime PASS.
- **VERIFIED-IN-CONTROL-PLANE:** deployment metadata is mapped to an immutable commit; public route/runtime still may be unknown.
- **PENDING:** an artifact/review/decision/contract is expected but not closed.
- **BLOCKED:** a known prerequisite, access path, authorization or source artifact prevents safe execution/closure.
- **NOT RUN:** no test execution was performed.
- **PASS:** allowed only with reproducible runtime evidence, exact environment/commit, fixture/run IDs, assertions and retained logs/screenshots.
- **FAIL:** allowed only after an authorized reproducible test demonstrates an acceptance violation. No failure is inferred from missing access.

**Current:** documentation checkpoint created; all 29 top-level test IDs retained; S01–S05 WC04 source deltas integrated; S05 WC03 stale PENDING corrected; N-AUTH-01..10 included; D07 schema gap and four migration provenance gaps retained; P-01..P-20 remain TBD. All runtime tests remain NOT RUN or BLOCKED. No PASS/FAIL is claimed.

## 19. READ-ONLY attestation and remaining work

This checkpoint is documentation-only. No login, registration, form submit, transaction, SQL, migration, RPC/Edge Function invocation, Auth/RLS mutation, database/staging/Production write, operational-data access, secret/configuration change, deployment, merge or application code change was performed.

**Remaining documentation work after checkpoint 1:** final consistency scan of the inherited 29-row matrix and status labels; confirm every dependency/status reference is internally consistent; verify branch/file/commit via GitHub read-back; publish a progress pulse and final evidence report. If any source detail is absent, leave it PENDING/BLOCKED rather than infer it.

## 20. WC04 recovery checkpoint — S07/S08/S09 integration (Stage 1)

**Scope:** this checkpoint integrates only the three supporting crosswalk deliverables named below into the existing S06 master. It does not repeat or re-audit S01–S05. The canonical 29 Test IDs in Section 2 remain unchanged; this section supplies the requested owner/evidence/status/blocker/next-action index.

| Supporting deliverable | Immutable reference | Verified artifact identity |
|---|---|---|
| S07 Frontend QA Crosswalk | Issue #7775902177 | `docs/KIBAR80_FRONTEND_QA_CROSSWALK_WC04.md`; branch `docs/s07-frontend-qa-crosswalk-wc04`; commit `82a8500fbf29fcfc55126ff02e94ea7d4f126821`; blob `0298831c9994983b182e0045b2220dd1fe3e9ab6` |
| S08 Backend & Data QA Crosswalk | Issue #7775363105 | `docs/KIBAR80_BACKEND_DATA_QA_CROSSWALK_WC04.md`; branch `docs/s08-backend-data-qa-crosswalk-wc04`; commit `9dae7889e9c170c80743c909d9b5cf44e315b9ef`; blob `4f1263000c76ba3aa6df331a6b74f04c94cfeefb` |
| S09 Security & Access QA Crosswalk | Issue #7775319934 | `docs/KIBAR80_SECURITY_ACCESS_QA_CROSSWALK_WC04.md`; branch `docs/s09-security-access-qa-crosswalk-wc04`; commit `5e7b464d491026ca0012ef2af9db143dac4f796c`; blob `d88a139a6a3aed22b57ff0aa3ff7be51132975a5` |

### 20.1 Evidence classification and status interpretation

- **SOURCE-VERIFIED:** exact content fetched from an identified GitHub artifact/commit/blob. Applies to the S07/S08/S09 crosswalk documents and their stated mappings, not to deployed behavior.
- **RUNTIME-VERIFIED:** reproducible observation from an authorized runtime target. No runtime test is established by this recovery checkpoint.
- **HISTORICAL-EVIDENCE:** prior run/snapshot or issue-reported evidence whose current runtime applicability is not established.
- **INFERENCE:** a reasoned target or risk interpretation, not a source or runtime fact.
- **UNKNOWN:** available evidence cannot establish current presence, absence, or behavior.
- **BLOCKED:** a prerequisite or authorization is missing; it is not a test failure.
- **NOT RUN:** no authorized runtime execution has occurred. `VERIFIED-IN-CONTROL-PLANE` is retained only for DEP-03 metadata and is not `RUNTIME-VERIFIED`.

### 20.2 Per-test consolidated owner, acceptance, evidence, status and next action

| Test ID | Acceptance criteria | Accountable owner(s) | Evidence reference | Current status | Blocker | Next action |
|---|---|---|---|---|---|---|
| STR-01 | AC-1, AC-4 | S06; S07 #7775902177; S09 #7775319934 | S06 integration; S07 frontend; S01 route dependency | BLOCKED / NOT RUN | Anonymous route/asset probe unavailable; runtime not executed. | Provide approved independent anonymous probe and exact target environment; then capture route/asset trace. |
| STR-02 | AC-1, AC-4 | S06; S07 #7775902177; S09 #7775319934 | S06 integration; S07 frontend; S01 route dependency | BLOCKED / NOT RUN | Petugas route/asset runtime evidence unavailable. | Provide independent anonymous Petugas route and asset evidence. |
| STR-03 | AC-1, AC-2 | S06; S07 #7775902177; S09 #7775319934 | S06 integration; S07 frontend; S09 security | PENDING / NOT RUN | Owner role × action × scope freeze remains open; P-08 unresolved. | L00/Owner sign role/action/scope matrix; reconcile navigation against approved grants. |
| STR-04 | AC-1, AC-2 | S06; S07 #7775902177; S09 #7775319934 | S06 integration; S07 frontend; S09 security | BLOCKED / NOT RUN | Synthetic identities, approved role matrix and isolated target unavailable. | Approve synthetic accounts and role matrix; execute fresh-context role isolation only under separate authorization. |
| STR-05 | AC-1 | S06; S07 #7775902177; S09 #7775319934 | S06 integration; S07 frontend; S09 security | PENDING / NOT RUN | Viewport/role freeze and browser runtime evidence not approved/available. | L00 freeze viewport/role scope; run responsive screenshots and interaction checks after route access is approved. |
| STR-06 | AC-2 | S06; S07 #7775902177; S09 #7775319934 | S06 integration; S09 security; S03 backend dependency | BLOCKED / NOT RUN | Effective RLS/grants/ACL/function provenance and signed role/scope matrix incomplete. | S02/S03 provide authoritative effective authorization evidence; Owner closes P-08/P-09/P-13/P-17; then negative tests. |
| AUTH-01 | AC-2 | S06; S09 #7775319934; S08 #7775363105 | S06 integration; S09 security; S02 auth dependency | BLOCKED / NOT RUN | Exact Auth trigger/profile contract and isolated synthetic account not verified. | Provide immutable trigger/profile source and authorized isolated identity fixture. |
| AUTH-02 | AC-2 | S06; S09 #7775319934 | S06 integration; S09 security; S02 auth dependency | BLOCKED / NOT RUN | Owner identifier normalization/collision policy and authoritative Auth/profile source unresolved. | Freeze normalization/collision rules and provide synthetic collision vectors. |
| AUTH-03 | AC-2 | S06; S09 #7775319934; S08 #7775363105 | S06 integration; S09 security; S02/S03 auth dependency | BLOCKED / NOT RUN | Provisioning source/hash, caller/JWT boundary, trigger and approval/scope contract unverified. | Provide exact deployed provisioning source and trusted caller contract; approve staging-only fixture. |
| AUTH-04 | AC-2 | S06; S09 #7775319934 | S06 integration; S09 security; S02 auth dependency | BLOCKED / NOT RUN | Negative fixtures and authoritative fail-closed account-state evidence unavailable. | Prepare synthetic invalid/unapproved cases and capture sanitized no-session assertions under authorization. |
| AUTH-05 | AC-2 | S06; S09 #7775319934; S08 #7775363105 | S06 integration; S09 security; S02/S03 dependency | BLOCKED / NOT RUN | Revocation/session semantics and trusted profile lifecycle not verified. | Freeze session/revocation policy; provide isolated session lifecycle evidence. |
| AUTH-06 | AC-2, AC-3 | S06; S09 #7775319934; S08 #7775363105 | S06 integration; S09 security; S02/S03/S04 dependency | BLOCKED / NOT RUN | P-08/P-09/P-17 open; effective grants/RLS/function ACL and audit evidence incomplete. | Owner signs actor/action/SoD rules; S02/S03 supply authoritative ACL/RLS/function evidence before positive/negative cases. |
| AUTH-07 | AC-2, AC-3 | S06; S09 #7775319934; S08 #7775363105 | S06 integration; S09 security; S03/S04 dependency | BLOCKED / NOT RUN | P-13 verification/assignment/transfer rules and effective ownership scope not established. | Owner resolves P-13; S03/S02 evidence verified ownership relation and scoped denial. |
| AUTH-08 | AC-2, AC-3 | S06; S09 #7775319934; S08 #7775363105 | S06 integration; S09 security; S02/S03/S04 dependency | BLOCKED / NOT RUN | Auth trigger, function/Edge source and caller trust boundary incomplete; P-08/P-09/P-17/P-18 open. | Provide immutable trigger/function/Edge evidence and Owner approval/SoD/audit decisions; then run authorized negative cases. |
| DATA-01 | AC-3 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S07 frontend; S08 backend; S09 security | PENDING / NOT RUN | Typed request/response, read projection, error, pagination and idempotency contracts not frozen. | S03/S05 reconcile page-to-command contract; L00 approves canonical boundary; security allowlist mapped. |
| DATA-02 | AC-3 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S08 backend; S07 frontend; S09 security | BLOCKED / NOT RUN | UUID/ownership, same-day IB and idempotency semantics incomplete; staging provenance unresolved. | Freeze identity/IB rules and exact schema provenance; validate using isolated synthetic fixtures after authorization. |
| DATA-03 | AC-3 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S08 backend; S07 frontend; S09 security | BLOCKED / NOT RUN | Reminder/examination separation, P-01..P-07 and examiner authority remain unresolved. | Owner resolves due/calendar/timezone/NEGATIF parameters and P-08; S03 freezes scheduler/reminder contract. |
| DATA-04 | AC-3 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S08 backend; S07 frontend; S09 security | BLOCKED / NOT RUN | D07 1:N not satisfied by documented QA shape; P-14..P-17 and actor/confirmation rules open. | S03 proves 1:N schema and exact provenance; Owner freezes partial-litter/confirmation/correction policy. |
| DATA-05 | AC-3 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S08 backend; S07 frontend; S09 security | BLOCKED / NOT RUN | Isolated QA target, approved synthetic identity and independent read API unavailable. | Authorize isolated QA harness; capture committed UUID and independent fresh-context read-back. |
| DATA-06 | AC-3 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S08 backend; S07 frontend; S09 security | BLOCKED / NOT RUN | P-05/P-06/P-07/P-10/P-19 and key scope/concurrency contract unresolved. | Owner/S03 freeze idempotency and repeat-event rules; test replay vs new IB with synthetic fixtures. |
| DATA-07 | AC-3 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S08 backend; S07 frontend; S09 security | BLOCKED / NOT RUN | D07 1:N schema not evidenced; failure injection not authorized; atomicity unknown. | Prove parent-child schema and transaction contract; obtain separate disposable-staging failure-injection authorization. |
| DATA-08 | AC-2, AC-3 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S09 security; S08 backend; S04 dependency | BLOCKED / NOT RUN | P-08/P-09/P-17/P-18 and audit/correction schema/effective ACL unresolved. | Owner freezes correction/SoD/audit policy; S02/S03 provide append-only audit and authorization evidence. |
| DATA-09 | AC-3 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S08 backend; S07 frontend; S09 security | BLOCKED / NOT RUN | Canonical validation/error catalogue, date/status rules and exact migration provenance incomplete. | Freeze validation vocabulary and reconcile schema/migration source; then execute negative integrity cases in isolated QA. |
| DATA-10 | AC-2, AC-3 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S08 backend; S07 frontend; S09 security | BLOCKED / NOT RUN | P-13 ownership/scope and trusted read/pagination contract unresolved. | Owner resolves ownership/scope; S02/S03 prove scoped read model and cross-principal denial. |
| DEP-01 | AC-4 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S07 frontend; S01 route dependency | BLOCKED / NOT RUN | Independent anonymous probe and target environment classification unavailable. | Provide approved independent public-only probe and record immutable target provenance. |
| DEP-02 | AC-4 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S07 frontend; S09 security | BLOCKED / NOT RUN | Petugas route/assets and secret-free public surface not independently verified. | Capture route/asset manifest and public-source security inspection via approved anonymous path. |
| DEP-03 | AC-4 | S06; S01 source evidence; S07 #7775902177; S09 #7775319934 | S06 integration; S01 provenance; S09 security | VERIFIED-IN-CONTROL-PLANE; public reachability NOT VERIFIED | Deployment metadata maps to immutable commit; this is not public route or security runtime proof. | Keep control-plane evidence scoped; obtain Owner target-environment confirmation and independent anonymous probe. |
| DEP-04 | AC-4 | S06; S07 #7775902177; S09 #7775319934 | S06 integration; S07 frontend; S09 security | BLOCKED / NOT RUN | Independent public-only probe path not approved/available; repeated failed path prohibited. | Use a distinct approved network/browser probe; gather three timestamped observations without protected access. |
| DEP-05 | AC-1, AC-4 | S06; S07 #7775902177; S08 #7775363105; S09 #7775319934 | S06 integration; S07 frontend; S08 backend; S09 security | BLOCKED / NOT RUN | Client demo isolation, synthetic data, pinned release and viewport evidence not established. | L00 confirms demo target and environment isolation; then run responsive client acceptance under separate authorization. |

### 20.3 Crosswalk conclusions retained

- **Frontend (S07): SOURCE-VERIFIED.** Page/workflow/form/state, responsive viewport and screenshot evidence mappings are linked to the existing 29 IDs. These are specifications and evidence requirements, not visual/runtime passes.
- **Backend/data (S08): SOURCE-VERIFIED.** D01–D08 backend/data acceptance, persistence/read-back lifecycle, idempotency/audit/correction, migration provenance and D07 cardinality gaps are mapped. Backend readiness remains PARTIAL / BLOCKED / NOT VERIFIED.
- **Security/access (S09): SOURCE-VERIFIED.** AC-2/AC-3 security mapping, actor/action/resource/scope boundaries and N-AUTH-01…10 are attached to existing STR/AUTH/DATA IDs. Effective RLS/grants/ACL, Auth trigger, RPC/SECURITY DEFINER, Edge Function and scheduler evidence remain incomplete; security sign-off is BLOCKED.
- **D07:** documented QA schema shape remains single-calf constrained; the 1:N target is a requirement/proposal, not verified deployed schema.
- **Migration provenance:** four staging ledger/source pairs remain NOT RECONCILED; historical inventory is not current runtime truth.
- **Owner policy:** P-08/P-09/P-13/P-17 remain open; P-01…P-20 remain TBD unless separately owner-approved. PETERNAK remains inactive pending explicit decision.
- **Runtime:** all runtime acceptance tests remain NOT RUN and/or BLOCKED. No all-green, runtime PASS, persistence PASS, security PASS, migration closure, or client-readiness claim is made.

### 20.4 Recovery checkpoint attestation

This update is documentation-only on the existing S06 branch and existing master file. No S01–S05 re-audit was performed. No login, operational search, submit, SQL, migration, RPC/Edge Function invocation, database/Auth/RLS mutation, source-code change, configuration/secret change, deployment, or merge was performed. The S07/S08/S09 crosswalks remain separate source artifacts; no second master matrix was created.


---

## 21. WC04 Stage 2 — Evidence Supplement Integration (S07/S08/S09)

**Checkpoint type:** Evidence supplement integration; documentation-only.  
**Canonical owner:** S06 — Integration & QA.  
**Base checkpoint verified before update:** branch `docs/s06-wc04-master-traceability`; blob `4d09152c886f12687350f6169dbb87df025ee92b`.  
**Scope restriction:** only S07 #7776624314, S08 #7776853028 and S09 #7785775899 are integrated in this Stage 2 appendix. This section does not reopen or repeat the S01–S05 audits.

### 21.1 Immutable source register

| Source | Issue comment | Branch | Commit SHA | Read-back blob SHA | Disposition |
|---|---|---|---|---|---|
| S07 Frontend Evidence Supplement WC04 | #7776624314 | `docs/s07-frontend-qa-crosswalk-wc04` | `92b28967b215875a40f8a1adda1c06757f40972c` | `616b72c89a4e7a7b79040f1580202eae80f2668b` | SOURCE-DOCUMENT read-back verified; frontend runtime BLOCKED / NOT RUN. |
| S08 Backend/Data Evidence Supplement WC04 | #7776853028 | `docs/s08-backend-data-qa-crosswalk-wc04` | `cf585aeaad69e92a117e9e0364fac0eac4687836` | `e247ce87748dbf8d17cebdee110fe65f8f721b7c` | SOURCE-DOCUMENT read-back verified; backend/runtime closure BLOCKED / NOT VERIFIED. |
| S09 Security Evidence Supplement WC04 | #7785775899 | `docs/s09-security-evidence-supplement-wc04` | `c6159dffc4d55cfa49f9bf6d9693df82e4452d4d` | `b3117b50c3d3b7e01fc23a7a307e3d4a18ce798d` | SOURCE-DOCUMENT read-back verified; security sign-off BLOCKED; runtime authorization NOT GRANTED. |

The three supplement files were fetched from their exact reported branches and paths. Their blob SHAs matched the immutable identities reported in the Issue #38 delivery comments. This verifies the repository artifacts, not the truth/currentness of every underlying environment claim.

### 21.2 S07 frontend evidence delta

- S07 confirms the original 29 canonical S06 Test IDs remain traceable; FE-01…FE-20, interaction-level detail, the complete 11-state/recovery matrix, exact viewport dimensions and screenshot metadata remain supporting specification detail, not new master test IDs.
- STR-05 retains UX-01…UX-10 and SS-01…SS-16; DEP-05 remains tied to approved responsive/client-demo evidence.
- No frontend browser route, viewport, flow, screenshot, console or network evidence was collected in this supplement.
- Environment isolation B-11 remains BLOCKED, QA harness B-15 remains NOT READY, and runtime authorization B-16 remains NOT GRANTED.
- **Disposition:** frontend documentation traceability is present; visual and interaction runtime acceptance remains BLOCKED / NOT RUN. No frontend PASS or defect finding is asserted.

### 21.3 S08 backend/data evidence delta

- DATA-01 remains **PENDING** for contract integration/freeze; it is not a runtime pass.
- DATA-02…DATA-10 remain **BLOCKED**; no status promotion is supported.
- D07 (one birth event to many calves) remains **NOT SATISFIED** by the documented single-calf QA schema shape. DATA-04 remains BLOCKED; DATA-07 atomicity remains NOT RUN.
- The four reported staging ledger/source pairs remain **NOT RECONCILED**:
  - `20261216080143 / kibar_v8_fast_track_qa_core`
  - `20261216080156 / kibar_v8_fast_track_profile_read_policy`
  - `20261216085100 / kibar_v71_petugas_auth_staging`
  - `20261216085441 / kibar_v71_auth_profile_trigger_staging`
- Persistence/save, independent read-back, reload, fresh-context reopen/cross-session, idempotency, atomicity and audit/correction execution remain **NOT RUN / NOT VERIFIED**.
- Keep S06 DATA-07 (atomicity acceptance test) distinct from Owner business rule D07 (multi-calf birth event).
- Do not interpret repository file inventory as current staging migration ledger evidence.

### 21.4 S09 security relevance mapping — exactly the existing 29 IDs

**Legend:** DIRECT = explicit security/authorization acceptance concern; INDIRECT = relevant security boundary/exposure condition, but not a direct authorization test. This is a traceability classification only and does not change any acceptance status.

| Existing S06 Test ID | S09 relevance |
|---|---|
| STR-01 | INDIRECT |
| STR-02 | INDIRECT |
| STR-03 | DIRECT |
| STR-04 | DIRECT |
| STR-05 | INDIRECT |
| STR-06 | DIRECT |
| AUTH-01 | DIRECT |
| AUTH-02 | DIRECT |
| AUTH-03 | DIRECT |
| AUTH-04 | DIRECT |
| AUTH-05 | DIRECT |
| AUTH-06 | DIRECT |
| AUTH-07 | DIRECT |
| AUTH-08 | DIRECT |
| DATA-01 | INDIRECT |
| DATA-02 | DIRECT |
| DATA-03 | DIRECT |
| DATA-04 | DIRECT |
| DATA-05 | DIRECT |
| DATA-06 | INDIRECT |
| DATA-07 | DIRECT |
| DATA-08 | DIRECT |
| DATA-09 | DIRECT |
| DATA-10 | DIRECT |
| DEP-01 | INDIRECT |
| DEP-02 | DIRECT |
| DEP-03 | INDIRECT |
| DEP-04 | INDIRECT |
| DEP-05 | DIRECT |

**Integrity result:** 29/29 existing IDs classified; no ID added, removed, renamed or renumbered. The S09 mapping does not create new test rows. N-AUTH-01…N-AUTH-10 remain negative subcases mapped to existing S06 IDs (AUTH-08; AUTH-08/STR-06; AUTH-03/04/08; AUTH-08/AUTH-05; AUTH-05; AUTH-06/STR-06; AUTH-06/AUTH-08; AUTH-07/DATA-10/STR-06; STR-04/AUTH-07; AUTH-06/AUTH-08/DATA-08 respectively).

### 21.5 Material S09 evidence-provenance finding — Production vs staging

**CRITICAL EVIDENCE-QUALITY FINDING — preserve without upgrading to a live vulnerability claim.**

S09 fetched and identified the document `STAGING_AUTH_RLS_FUNCTION_SECURITY_REVIEW.md`, blob `06ba8b40219efe0a1198e53f1602b3f390a4c42f`. Although its filename/title presents it as a staging security review, its own target line explicitly says:

- Target inspected: **Production Supabase `ulrkpktdtchsrcdoevum`**.
- The report describes a historical read-only catalog inspection and reports 15 public tables with RLS enabled, 26 policies, 18 catalogued functions, and a Production Auth-trigger concern.
- The report states that Production `public.kibar_handle_new_user()` reads user-editable `raw_user_meta_data.requested_role` and auto-approves PETUGAS.
- These are **reported historical Production-target source-document observations**, not staging assurance, not independently re-run by S09, and not proof of current deployed behavior. Exact trigger DDL/body, owner/security mode, target mapping, immutable source/deployment hash and capture provenance still require authoritative reconciliation.
- The reported trigger behavior is a **CRITICAL REPORTED SOURCE RISK**. Do not state that a current Production exploit or current live vulnerability has been independently verified. Do not copy this trigger design into staging based on this report.

S09 also fetched `STAGING_MIGRATION_RECONCILIATION.md`, blob `585c850edff6dafaaad947ea811b93a77d93a5fc`. That document reports a dated 2026-12-16 staging snapshot for project `lziabmwnnpfzzleiujdz` with zero public tables and empty migration history, and reports that the reference frontend source hard-coded a Production Supabase target. This is a **reported historical staging snapshot/source finding**, not current staging truth. It does not authorize connecting to or testing that project.

**UNRESOLVED — staging state conflict requiring S03/L00 evidence reconciliation:**

- Earlier S03 WC04 material records four staging migration-ledger entries (listed in §21.3).
- The S09-referenced migration reconciliation document reports zero public tables and empty migration history for its 2026-12-16 staging snapshot.
- The available documentation does not establish whether these statements refer to different capture times, different staging targets, different data sources, or a stale/inaccurate report. S06 does not choose between them.
- Therefore current staging schema, migration ledger, effective Auth/RLS/grants/triggers/functions and application-to-backend target alignment remain **UNKNOWN**. The four ledger/source pairs remain NOT RECONCILED. No staging security assurance is inferred.

**Additional environment blocker:** the migration reconciliation report says the reference frontend source had a literal Production Supabase URL/publishable key. The exact current frontend build/configuration and deployed target are not independently established by this Stage 2 integration. Treat this as a reported source-wiring risk requiring exact commit/blob and build-target reconciliation; do not connect or run the frontend until isolated staging host/project/Auth/database/function alignment is proven.

### 21.6 S09 residual risks and security interpretation

- **RR-01 — CRITICAL:** reported Production Auth trigger trusts user-editable `requested_role` and auto-approves PETUGAS; current source/deployment mapping is not attached. Affected: AUTH-01/03/04/08 and N-AUTH-01/03.
- **RR-02 — CRITICAL:** reference frontend source reportedly contains a literal Production Supabase target while a historical staging snapshot is reported empty. Affected: DEP-01/02/05, STR-01/02, AUTH-01…08 and DATA-01…10.
- RR-03…RR-14 remain as defined in the S09 supplement; no risk is closed by this matrix integration.
- P-08/P-09/P-13/P-17 remain unresolved Owner permission decisions. D01–D08 business semantics do not grant operational permissions.
- Effective RLS, FORCE state, policies, role memberships, table/column/default grants, function ownership/search_path/EXECUTE ACL, Auth trigger, RPC/SECURITY DEFINER and Edge Function behavior remain UNKNOWN/BLOCKED until authoritative evidence for the approved isolated target is supplied.
- **DEP-03 qualification:** VERIFIED is limited to deployment/control-plane provenance linkage. It is not public reachability, environment-isolation, Auth, RLS, RPC, data-security or overall release PASS.

### 21.7 Consolidated status and unresolved items

| Area | Stage 2 disposition |
|---|---|
| S07 artifact integration | SOURCE-DOCUMENT VERIFIED; frontend runtime BLOCKED / NOT RUN |
| S08 artifact integration | SOURCE-DOCUMENT VERIFIED; DATA-01 PENDING; DATA-02…DATA-10 BLOCKED |
| S09 artifact integration | SOURCE-DOCUMENT VERIFIED; 29/29 security relevance mapped; N-AUTH-01…10 retained |
| Production-vs-staging provenance | CRITICAL evidence-quality issue recorded; no current live-state conclusion |
| Staging empty-snapshot vs four-ledger-entry reports | UNRESOLVED; S03/L00 reconciliation required |
| D07 multi-calf conformance | NOT SATISFIED by documented QA shape |
| Four staging ledger/source pairs | NOT RECONCILED |
| Owner permission decisions P-08/P-09/P-13/P-17 | OPEN |
| Runtime authorization | NOT GRANTED |
| Runtime acceptance/security tests | NOT RUN / BLOCKED |
| Security sign-off / runtime PASS / client readiness | NOT ISSUED / NOT ESTABLISHED |

All runtime outcomes remain NOT RUN and/or BLOCKED. No status is promoted on the basis of source-document presence, deployment READY metadata, policy counts or historical snapshots. DEP-03 remains provenance-only as explicitly qualified above.

### 21.8 Stage 2 read-only attestation

This Stage 2 integration is a documentation-only delta in the existing S06 master file and existing branch. Only the three assigned supplements S07 #7776624314, S08 #7776853028 and S09 #7785775899 were used as additional sources. No S01–S05 re-audit was performed. No database/catalog query, SQL, migration, RPC/Edge Function invocation, Auth/RLS/grant/policy mutation, operational data access, source-code change, secret/configuration change, deployment, merge, login, browser runtime test or Production/staging access was performed. The original 29 canonical Test IDs are preserved.


---

## 22. WC04 Remedial Consolidation — S02/S03/S04/S09/S10 + Parallel Engineer Run 13

**Consolidation owner:** S06 — sole owner/editor of this Master Traceability Matrix.  
**Disposition:** **PARTIAL / BLOCKED — NOT READY FOR L00 FINAL ACCEPTANCE.**  
**Base checkpoint:** Stage 2 commit `05051951b022d3b7e9a131adccf104690b2b8760`; blob `cae1ad250d2c42a5552608979f5d2c375b1dff9e`.  
**Scope:** remedial deltas only. This section does not repeat the WC04 audit from the beginning and does not reopen prior S01–S05 work. It supersedes older status descriptions in §§20–21 only where this later remedial evidence explicitly updates the evidence classification or current-state disposition. Historical snapshots remain historical evidence.

### 22.1 Evidence Source Register

| Source | Exact reference / identity | Evidence class and use |
|---|---|---|
| Current S06 Master Matrix before remedial consolidation | Branch `docs/s06-wc04-master-traceability`; blob `cae1ad250d2c42a5552608979f5d2c375b1dff9e` | VERIFIED — exact base artifact fetched before update. |
| S10 Final Integration Audit | Issue #7786570811; branch `docs/s10-wc04-final-integration-audit`; commit `c2f9235d20936f3c16d2dbbd6711b7314cfc1b31`; blob `3ac1bddb149dc39a8b392eca897c30d3d6b7d04b` | VERIFIED — exact report fetched. Confirms 29-ID mapping, D07 gap, four unreconciled pairs, v11 source conflict, provenance issue and runtime gate. |
| S03 Remedial Evidence | Issue #7786975037 | VERIFIED — issue evidence reviewed. Reports 0/4 exact ledger/source matches, exact candidate files and blobs, D07 source candidates single-calf-shaped, and v11 source-level conflict. No separate S03 artifact commit/blob was identified in the supplied comment. |
| S04 Business Rule Conflict Review | Issue #7786973610 | VERIFIED — issue evidence reviewed. Confirms D01/D02 conflict at source level; recommends BLOCKED; does not authorize migration or data action. |
| S04 Owner Decision Register | Branch `docs/s04-owner-decision-register-wc04`; commit `bdb7644c4a0b7374f3306dc19147b4c047259c45`; blob `5cd57836990f99828c2f9ce92f50e608d1a73114` | VERIFIED — exact register fetched. D01–D08 semantics retained; P-01…P-20 remain TBD. |
| S02 Authentication Remedial Report | Issue #7787051381; branch `docs/s02-auth-remedial-evidence-wc04`; commit `3c0424772333b5f82f216f463ce439a54edf6a89`; blob `f47c03b805d5036ee88d34d487f27a9c6f2c3340` | VERIFIED — exact report fetched. Current staging state UNKNOWN; Auth/RLS/grants/RPC/Edge evidence BLOCKED; N-AUTH execution NOT RUN. |
| S09 Independent Security Cross-Check | Issue #7787074149; branch `docs/s09-security-evidence-cross-check-wc04-remedial`; commit `8f480933ca5cfa8f828026a59b1089d2988f5ab3`; blob `9283aa14574a87f02a87765a5a9f0d28ebcb1823` | VERIFIED — exact report fetched. Independently corroborates S02; no staging security assurance or sign-off. |
| Parallel Engineer Run 13 | Issue #7786729640 | VERIFIED — issue evidence reviewed. Confirms Production target provenance correction, source-only staging ref in isolated branch, and no runtime/security status promotion. |
| Exact v11 source | Branch `demo/v8-staging-reconciliation`; path `supabase/migrations/20261208170500_kibar_reproduction_automation_v11.sql`; containing-tree commit `b0b70c8c6f7038da067743d915689e6d2734cb54`; blob `5341273a53de01142b85316461839af45b11bd77` | VERIFIED-IN-SOURCE — exact file fetched. Contains IB + 4 calendar months due calculation and automatic PKB POSITIF insert. Not evidence of installation or execution. |
| Isolated branch root frontend source | Branch `demo/v8-staging-reconciliation`; `index.html`; containing-tree commit `b0b70c8c6f7038da067743d915689e6d2734cb54`; blob `a12e31803c769853df5d1274e8344cd4a670f268` | VERIFIED-IN-SOURCE — exact file fetched; references staging project ref `lziabmwnnpfzzleiujdz`. Does not prove deployed host/build/Auth/database/Edge Function alignment. |
| Production-target security review source | `STAGING_AUTH_RLS_FUNCTION_SECURITY_REVIEW.md`; blob `06ba8b40219efe0a1198e53f1602b3f390a4c42f` | VERIFIED — its own target line names Production project `ulrkpktdtchsrcdoevum`. Its reported catalog/trigger observations are historical Production-target evidence only, not staging evidence or independently verified current Production behavior. |

**Evidence vocabulary for this remedial overlay:** VERIFIED = exact document/source identity or statement was fetched and checked; PARTIAL = evidence is limited to historical metadata or source configuration and does not establish the full acceptance claim; BLOCKED = required authoritative evidence/decision/prerequisite is absent; NOT RUN = no runtime test occurred; RESOLVED = closure supported by authoritative evidence; ACCEPTED RISK = explicit authorized risk acceptance. No finding in this remedial consolidation qualifies as RESOLVED or ACCEPTED RISK.

### 22.2 Remedial Change Summary

1. **D01/D02 — v11 automatic clinical POSITIF conflict added.** The exact v11 source calculates due eligibility at `ib_date + interval '4 months'` and inserts a `pkb_records` row with `status = POSITIF`, `is_automatic = true`, and `exam_date = v_due`. This is not merely a reminder/task. It directly conflicts with Owner-approved D01 (reminder only; no inferred clinical result) and D02 (POSITIF/NEGATIF only after actual examination by an authorized examiner against the exact IB cycle). Later supersession by a manual PKB row does not cure the automatic clinical insert. **Source behavior: VERIFIED-IN-SOURCE / NON-CONFORMANT. Migration application, activation and data impact: UNKNOWN. Disposition: BLOCKED.** No Owner rule is changed; no P-01 interval is selected.
2. **D07 — one birth event to many offspring remains unsatisfied in inspected source candidates.** S03 inspected three source candidates: blobs `06c827009ab4f7016a749db13420a51b766b3ff0`, `7c8e564ae782f385d5c8ef08980e2b54ce350b9f`, and `ac068643c71543e52878bc8f5c2c559f31180502`. Each retains a single-calf field and/or UNIQUE birth-event parentage FK; they do not implement Owner-required 1:N offspring membership. Required target remains one birth-event parent plus N child offspring records, each with its own permanent UUID and genealogy edge. **Inspected source candidates: VERIFIED as single-calf-shaped; D07 conformance: BLOCKED / NOT SATISFIED; current deployed/staging schema: UNKNOWN.**
3. **Migration reconciliation — four ledger/source pairs remain 0/4 exact matches.** S03 reports each expected exact path returned 404 and exact commit search returned no match:
   - `20261216080143 / kibar_v8_fast_track_qa_core` — expected `supabase/migrations/20261216080143_kibar_v8_fast_track_qa_core.sql`.
   - `20261216080156 / kibar_v8_fast_track_profile_read_policy` — expected `supabase/migrations/20261216080156_kibar_v8_fast_track_profile_read_policy.sql`.
   - `20261216085100 / kibar_v71_petugas_auth_staging` — expected `supabase/migrations/20261216085100_kibar_v71_petugas_auth_staging.sql`.
   - `20261216085441 / kibar_v71_auth_profile_trigger_staging` — expected `supabase/migrations/20261216085441_kibar_v71_auth_profile_trigger_staging.sql`.
   The related candidate `20261216150000_kibar_v8_fast_track_qa_core.sql` (blob `ac068643c71543e52878bc8f5c2c559f31180502`) is explicitly NOT an exact match and must not be substituted. **Disposition: BLOCKED — NOT RECONCILED (0/4).**
4. **Security provenance corrected.** `STAGING_AUTH_RLS_FUNCTION_SECURITY_REVIEW.md` explicitly names Production ref `ulrkpktdtchsrcdoevum`. Its reported 15-table/26-policy/function ACL/Auth-trigger observations are not staging evidence. The reported `requested_role` trigger behavior is a historical Production-target source risk only; it is not independently verified as current deployed Production behavior and must not be attributed to staging.
5. **Staging security/current state set to UNKNOWN.** Historical S03 Run 4 evidence reportedly described seven public QA tables, RLS enabled, and four ledger rows for `lziabmwnnpfzzleiujdz`. A separate dated 2026-12-16 reconciliation snapshot reports zero public tables and empty migration history for the same ref. Run 5 staging connector access was denied; Run 6 did not recheck; no authorized current recheck resolves the conflict. Do not silently prefer either snapshot. Current staging schema/ledger, effective Auth trigger/profile provisioning, RLS/policies, table/column/default grants, RPC/SECURITY DEFINER owner/search_path/EXECUTE ACL, Edge Function source/hash/caller boundary, and frontend-host/backend target alignment are **UNKNOWN or BLOCKED**.
6. **Run 13 frontend provenance correction recorded.** Exact isolated-branch root `index.html` blob `a12e31803c769853df5d1274e8344cd4a670f268` references staging ref `lziabmwnnpfzzleiujdz`: VERIFIED-IN-SOURCE only. The earlier RC1 Production wiring is a historical source finding. The root HTML source ref does not prove that the preview host uses this commit, nor that deployed Auth issuer, database, Edge Functions and secrets align to staging. Deployed isolation remains BLOCKED / NOT VERIFIED.
7. **Authentication cross-check incorporated.** S02 and independent S09 agree that current staging security is UNKNOWN; effective Auth/RLS/grants/column privileges/RPC/SECURITY DEFINER/Edge Function enforcement is BLOCKED; `register-staff ACTIVE v1 / verify_jwt=false` is PARTIAL historical metadata only, not proof of a safe caller boundary. N-AUTH-01…08 and N-AUTH-10 remain BLOCKED / NOT RUN; N-AUTH-09 is PARTIAL only for the documented inactive-PETERNAK baseline, while runtime denial remains NOT RUN.
8. **Runtime gate retained.** All runtime acceptance/security tests remain NOT RUN and/or BLOCKED. Runtime authorization remains NOT GRANTED. No security sign-off, runtime PASS, release PASS or client-ready status is issued.

### 22.3 Owner decision preservation

**D01–D08 remain exactly as Owner-approved in Issue #38 comment #7768546915.** The v11 source conflict is classified as non-conforming source evidence; it does not amend or reinterpret Owner decisions.

- D01: automation may create/maintain PKB due/overdue reminder only; it must not infer or create clinical POSITIF/NEGATIF.
- D02: clinical POSITIF/NEGATIF exists only after actual examination by an authorized examiner against the exact IB cycle; corrections preserve history.
- D03: administrative follow-up is distinct from actual birth event.
- D04: permanent animal identity is UUID; external identifier is optional.
- D05: farmer ownership uses verified profile/relationship, not name matching.
- D06: each IB is a separate cycle, including repeated/same-day IB.
- D07: one birth event may contain multiple calves; each calf has its own permanent UUID/attributes and genealogy link.
- D08: confirmed birth is locked; correction uses an authorized audited procedure.

**P-01 through P-20 remain TBD / not decided by Owner.** No interval, timezone, overdue/grace rule, weekend/catch-up behavior, supersession, NEGATIF follow-up, role/action/scope, separation-of-duties, IB date/cycle ordering, external ID policy, legacy identity reconciliation, farmer verification/transfer, birth chronology, partial litter, late calf, correction approval, audit retention/access, idempotency contract, or evidence attachment policy is selected by S06. P-08/P-09/P-13/P-17 are explicitly still Owner TBD in S02/S09.

### 22.4 Canonical 29 Test ID remedial status overlay

The 29 canonical IDs in §2 remain the only top-level S06 Test IDs. This overlay adds no new Test IDs and removes/renames none. “Evidence disposition” below is a documentation-level assessment; every runtime status remains NOT RUN.

| Test ID | Evidence disposition | Runtime | Remedial note |
|---|---|---|---|
| STR-01 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| STR-02 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| STR-03 | PARTIAL | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| STR-04 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| STR-05 | PARTIAL | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| STR-06 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| AUTH-01 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| AUTH-02 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| AUTH-03 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| AUTH-04 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| AUTH-05 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| AUTH-06 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| AUTH-07 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| AUTH-08 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DATA-01 | PARTIAL | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DATA-02 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DATA-03 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DATA-04 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DATA-05 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DATA-06 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DATA-07 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DATA-08 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DATA-09 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DATA-10 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DEP-01 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DEP-02 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DEP-03 | PARTIAL | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DEP-04 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |
| DEP-05 | BLOCKED | NOT RUN | See existing row in §20 and remedial evidence references in §22. |

- STR-03 and STR-05 are PARTIAL only because requirement mappings exist; Owner role/viewport freeze and runtime evidence remain absent.
- DATA-01 is PARTIAL only because the contract gap is identified; request/response, error, pagination and idempotency contract remains unfrozen.
- DEP-03 is PARTIAL only for source/control-plane provenance. The previous control-plane linkage is not public reachability, environment isolation, security assurance or runtime PASS.
- N-AUTH-01…N-AUTH-10 remain mapped to existing canonical IDs. N-AUTH-09 is PARTIAL for the cited inactive-PETERNAK policy baseline only; all ten are NOT RUN (0/10 executed), with no runtime PASS or denial evidence.

### 22.5 Residual Blocker Register

| Blocker | Status | Evidence / impact | Required owner / closure evidence |
|---|---|---|---|
| BR-01 v11 D01/D02 source conflict | BLOCKED | Exact source blob `5341273a53de01142b85316461839af45b11bd77` writes automatic clinical POSITIF; deployment/application unknown. | L00/Owner records migration-lineage disposition; S03/source owner provides exact source and target-bound application evidence. No data repair without separate authority. |
| BR-02 D07 1:N source conformance | BLOCKED | Three inspected candidates are single-calf-shaped; current deployed schema unknown. | S03 supplies conformant normalized 1:N source/schema provenance; Owner confirms any policy details not already fixed by D07. |
| BR-03 Four migration source mappings | BLOCKED | 0/4 exact version/name/path/commit/blob matches. Similar candidate rejected as substitute. | S03/source owner provides immutable exact SQL identities or formally records unrecoverable source and Owner/L00 approves recovery path. |
| BR-04 Staging snapshot conflict/current state | BLOCKED / UNKNOWN | Historical seven-table/four-ledger report conflicts with dated empty-schema/empty-ledger snapshot; no authorized recheck. | Authorized evidence owner provides current target-bound staging identity and timestamped sanitized catalog/ledger evidence under a separate mandate. |
| BR-05 Production/staging provenance | BLOCKED | Production-target review was titled as staging; Run 13/S02/S09 correct classification. Isolated root HTML staging ref is source-only. | S01/S03/L00 supply immutable build/host/project/Auth/DB/Edge alignment and runtime isolation evidence when separately authorized. |
| BR-06 Effective Auth/RLS/grants | BLOCKED | Current staging trigger/profile, RLS, table/column/default grants and role attributes unknown. | S02/S03 supply complete target-bound source and effective catalog evidence; Owner signs role/action/resource/scope matrix. |
| BR-07 RPC/SECURITY DEFINER/Edge Function | BLOCKED | Complete staging inventory, source hashes, owner/security mode/search_path/EXECUTE ACL and caller/JWT boundary absent. | S02/S03 supply exact deployed source/version/hash and effective ACL/caller contract; no invocation under this documentation mandate. |
| BR-08 N-AUTH execution/security sign-off | BLOCKED / NOT RUN | 10/10 mapped; 0/10 executed. N-AUTH-09 policy baseline PARTIAL only. | Separate L00 scoped runtime authorization after staging isolation and all prerequisites close. |
| BR-09 Owner decisions P-01…P-20 | BLOCKED / TBD | No new Owner decision supplied; all remain TBD. | Owner issues explicit decisions; S04 updates register; S06 revises acceptance vectors only from those decisions. |
| BR-10 Runtime acceptance and client readiness | BLOCKED / NOT RUN | No runtime acceptance evidence; authorization NOT GRANTED. | L00 separately approves a scoped isolated-staging test only after environment/security/business blockers close. |

### 22.6 Final Disposition Matrix

| Finding | Disposition | What is verified / not verified |
|---|---|---|
| Exact remedial reports and source identities | VERIFIED | Repository documents/comments and exact source blobs fetched; not deployed-state proof. |
| D01/D02 v11 conflict | VERIFIED-IN-SOURCE; BLOCKED | Source writes automatic POSITIF; migration application and data impact UNKNOWN. |
| D07 one-birth-to-many-offspring | BLOCKED | Inspected source candidates fail 1:N; deployed/current staging conformance UNKNOWN. |
| Four migration ledger/source pairs | BLOCKED | 0/4 exact matches; no candidate substitution. |
| Production-vs-staging document provenance | VERIFIED | Target line names Production; reported observations excluded from staging assurance. |
| Isolated branch frontend staging ref | PARTIAL | Root source references staging; deployed host/backend alignment unverified. |
| Current staging security state | BLOCKED / UNKNOWN | Effective Auth/RLS/grants/RPC/Edge Function not established. |
| 29 canonical ID traceability | VERIFIED | All 29 retained; this is mapping/documentation only. |
| N-AUTH-01…10 mapping | VERIFIED | All ten retained; execution 0/10, NOT RUN. |
| Runtime authorization | BLOCKED | NOT GRANTED. |
| Runtime acceptance/security tests | NOT RUN / BLOCKED | No test executed; no PASS. |
| RESOLVED findings | None | No authoritative closure evidence supports RESOLVED. |
| ACCEPTED RISK | None | No explicit authorized Owner/L00 risk acceptance is recorded in the supplied remedial sources. |



### 22.8 WC04 independent read-back and attribution supplement — ROOM-RESPONSE-TEST-003

This addendum is a documentation traceability supplement only. It does not supersede §22.1–§22.7, alter any canonical ID or status, or constitute runtime evidence.

| Source | Exact reference / identity | Evidence class and disposition |
|---|---|---|
| S10 WC04 Remedial Independent Verification | Issue #7787120787; branch `docs/s10-wc04-remedial-independent-verification`; file `docs/KIBAR80_WC04_REMEDIAL_INDEPENDENT_VERIFICATION.md`; commit `40e201dc37487950363bd192cdb0d6b5e83259e`; blob `a07bad8325d967e6fe243ba7c3b05309d1d326a4` | VERIFIED — S10 reports BLOCKED integration gate; Production/staging provenance and environment isolation BLOCKED; D01/D02, D07, four migration mappings (0/4), effective Auth/RLS/RPC/Edge evidence BLOCKED; N-AUTH-01…10 0/10 executed; runtime/AC-1…AC-4 NOT RUN; no ACCEPTED RISK. |
| S06 remedial consolidation checkpoint | Issue #7787238685; branch `docs/s06-wc04-master-traceability`; commit `7db8add4cace28aa4cc26395d0a504374c0bd868`; matrix blob `1f9567e56a317159145cf5cb027d292fadc35871` | VERIFIED — exact matrix blob and branch HEAD independently re-read; this is the checkpoint being supplemented, not new technical closure evidence. |
| Independent S06 current-head read-back monitor | Issue #7788815918; monitor reports branch HEAD `7db8add4cace28aa4cc26395d0a504374c0bd868` and blob `1f9567e56a317159145cf5cb027d292fadc35871` | VERIFIED as monitor/comment evidence — independently confirms the two missing explicit references in the matrix and repeats that S06 checkpoint is SUBMITTED-NEEDS-REVIEW; WC04 BLOCKED and runtime NOT RUN. This monitor is not a runtime or S10 staff response. |
| Parallel Engineer Run 14 | Issue #7788188141 | VERIFIED as issue-comment evidence — repeats the current matrix blob, identifies the S10/S06 attribution gap, and confirms v11 source conflict plus open 0/4/D07/security/runtime blockers. It is not counted as S10 acceptance or S10 ACK. |

**Attribution correction:** S10 #7787120787 is now explicitly registered as independent remedial verification, and S06 #7787238685 plus monitor #7788815918 are registered as the matrix checkpoint/read-back provenance. S10's independent disposition is BLOCKED, not PASS or closure. Its report's historical description of an older matrix blob (`cae1ad250d2c42aa4cc26395f9d5d2c375b1dff9e`) is retained as historical context only; the canonical current S06 matrix remains the exact blob identified in §22.7's checkpoint metadata and this addendum.

**No status promotion:** all 29 canonical Test IDs and N-AUTH-01…10 remain unchanged; N-AUTH execution remains 0/10; D01–D08 remain Owner-approved; P-01…P-20 remain TBD; four migration pairs remain 0/4; D07 remains NOT SATISFIED in inspected source candidates; current staging/security state remains UNKNOWN/BLOCKED; runtime acceptance/security tests remain NOT RUN/BLOCKED; runtime authorization remains NOT GRANTED. No finding is newly marked RESOLVED or ACCEPTED RISK. WC04 remains PARTIAL / BLOCKED and NOT COMPLETE.



## 23. K80-WC04-RESUME-20261217 — Resume Integration Delta (S01–S10)

**Purpose and boundary.** This is the next documentation-only integration section under the single S06-owned Master Matrix. It records the 2026-12-17 resume dispatch, new supporting issue reports, and exact artifact read-backs. It does not replace §§1–22, create a parallel matrix, change Owner decisions, or imply implementation/runtime acceptance.

### 23.1 Canonical checkpoint identity and resume dispatch

| Item | Exact identity | Disposition |
|---|---|---|
| L00 resume dispatch | Issue #7795821534 — K80-WC04-RESUME-20261217 | VERIFIED — dispatch read directly; strict repository/documentation-only boundary and S06 ownership retained. |
| S06 ACK | Issue #7796001685 | VERIFIED — S06 role, active branch, commit and scope recorded. |
| Current S06 branch | `docs/s06-wc04-master-traceability` | VERIFIED at pre-update read-back. |
| Current S06 commit before this delta | `6302cd2cf246cee07c699cbf443ee3e9e2bdbeb0` | VERIFIED branch HEAD before this documentation append. |
| Current matrix path/blob before this delta | `docs/KIBAR80_WC04_MASTER_TRACEABILITY_MATRIX.md`; blob `85533f56412920f715a3b72293791b5f3342445c` | VERIFIED exact-path fetch. This is the parent checkpoint for §23. |

### 23.2 Resume evidence source register

| Source | Exact reference / artifact identity | Evidence class and use |
|---|---|---|
| S01 Architecture resume delta | Issue #7795984418; existing artifact `docs/KIBAR80_ARCHITECTURE_INTEGRATION_REVIEW_WC04.md`; branch `docs/s01-architecture-integration-review-wc04`; commit `5d7a338f602aaeca3c39920afe04d2b06fae87c0`; blob `f8637521a779438a631bf1c6e0e32920d0abfc52` | VERIFIED exact source-document read-back and issue report. Specification-level review only. KIBAR 7.1 GOLD STANDARD comparison remains BLOCKED because the cited legacy/reference revision `1afec92eca0878a9a9cc16353babbc360757c4f3` is not Owner-designated as the client-validated baseline and no approved validation provenance is supplied. |
| S04 Owner Decision Register | Existing artifact `docs/KIBAR80_OWNER_DECISION_REGISTER_WC04.md`; branch `docs/s04-owner-decision-register-wc04`; commit `bdb7644c4a0b7374f3306dc19147b4c047259c45`; blob `5cd57836990f99828c2f9ce92f50e608d1a73114` | VERIFIED exact source-document read-back. D01–D08 remain Owner-approved; P-01…P-20 remain TBD. New dispatch S04 ACKs #7795989954/#7795996395 indicate decision brief is in progress; no final resume decision brief had been located at this checkpoint. |
| S05 Frontend↔Backend Contract Review | Existing artifact `docs/KIBAR80_FRONTEND_BACKEND_CONTRACT_REVIEW_WC04.md`; branch `docs/s05-frontend-backend-contract-review-wc04`; commit `c7cd10d1d013b6c01e40d448dc4068361d53e055`; blob `68e3704204f540f07a377b08240e6a5b0127462a` | VERIFIED exact source-document read-back. Source/design contract only; browser/runtime behavior remains NOT RUN/BLOCKED. |
| S07 Frontend QA resume review | Issue #7795950722; existing crosswalk branch `docs/s07-frontend-qa-crosswalk-wc04`, commit `82a8500fbf29fcfc55126ff02e94ea7d4f126821`, blob `0298831c9994983b182e0045b2220dd1fe3e9ab6`; supplement commit `92b28967b215875a40f8a1adda1c06757f40972c`, blob `616b72c89a4e7a7b79040f1580202eae80f2668b` | VERIFIED as issue-comment evidence and prior immutable artifact identities. S07 disposition NO NEW DELTA; existing FE-01…FE-20, form/action detail, UI states and viewport/screenshot requirements remain supporting detail. No new canonical Test ID; runtime NOT RUN/BLOCKED. |
| S08 Backend/Data resume delta | Issue #7795969055; file `docs/KIBAR80_BACKEND_DATA_RESUME_DELTA_WC04_20261217.md`; branch `docs/s08-backend-data-qa-crosswalk-wc04`; commit `f585ff699d955052018085cc2c54c1a190dc5db0`; blob `f1a10d1d20d8e68752bfe52d6f94caf79ab1d35d` | VERIFIED exact file fetch at the named branch/path/blob. New explicit source-level D01/D02 conflict attribution to exact v11 path/blob; no migration-application or data-impact claim. DATA-01 PENDING; DATA-02…DATA-10 BLOCKED; D07 NOT SATISFIED in inspected candidates; migration lineage remains 0/4; persistence lifecycle NOT RUN/NOT VERIFIED. |
| S09 Security resume delta | Issue #7795949897 | VERIFIED as Issue-comment evidence. Exact repository path for a separate new S09 resume artifact was not located in the inspected candidate path; no artifact commit/blob is claimed for this delta. S09 confirms current S06 identity `6302cd2...` / `85533f...`, RR-01 Production-target provenance, RR-02 source-only staging ref, no new target-bound staging evidence, and no security sign-off. |
| S09 supporting security evidence | Prior supplement #7785775899; prior independent cross-check #7787074149; existing S09 cross-check artifact branch `docs/s09-security-evidence-cross-check-wc04-remedial`; commit `8f480933ca5cfa8f828026a59b1089d2988f5ab3`; blob `9283aa14574a87f02a87765a5a9f0d28ebcb1823` | VERIFIED historical source-document read-back and references. Use with the resume issue comment; no staging assurance. |
| S10 independent resume crosswalk | Issue #7795949538 | VERIFIED as issue-comment evidence. S10 independently confirms current S06 identity, supporting artifact identities for S01/S04/S05/S07/S08/S09, 29 canonical IDs and evidence boundaries; notes S02 path/blob binding still needs independent confirmation in that audit, and S04/S02 further delta may follow. |
| Run 12 exact v11 source evidence | Issue #7785172552; exact source `supabase/migrations/20261208170500_kibar_reproduction_automation_v11.sql`; branch `demo/v8-staging-reconciliation`; containing-tree commit `b0b70c8c6f7038da067743d915689e6d2734cb54`; blob `5341273a53de01142b85316461839af45b11bd77` | VERIFIED source identity as previously fetched and retained. S08 resume delta #7795969055 re-anchors the same source semantics. This is not applied migration evidence. |
| S03 migration/D07 report and L00 review | S03 report #7790860761; L00 review #7790886072 | VERIFIED as historical issue-comment evidence; 0/4 expected migration paths absent in inspected refs, three D07 source candidates single-calf-shaped; current staging schema/ledger UNKNOWN. No status promotion. |
| CSP preview browser blocker | S06 report #7793001569; S03 report #7792989474 | VERIFIED as historical functional-test blocker reports. Browser access failed before app content loaded; this does not establish dashboard rendering, functional correctness or LSS polling. Runtime remains NOT RUN/BLOCKED. |

### 23.3 Integrated findings and canonical test disposition

1. **Architecture / KIBAR 7.1 baseline:** S01 confirms inspected 8.0 design documents are directionally consistent on trust boundaries, server-derived role/scope, transactional/idempotent/audited writes, reminder vs clinical result, follow-up vs birth and D07 1:N. This is specification consistency only. The cited legacy revision `1afec92...` is not proven to be the Owner-approved/client-validated KIBAR 7.1 GOLD STANDARD. Mark comparison BLOCKED pending immutable Owner-designated 7.1 repo/ref/commit/blob plus evidence of validated build/runtime provenance. No substitution by inference.
2. **D01/D02 exact v11 source conflict:** S08 #7795969055 explicitly binds exact v11 path/blob `5341273a53de01142b85316461839af45b11bd77` and reports automatic PKB POSITIF at IB + four calendar months. This remains VERIFIED-IN-SOURCE / NON-CONFORMANT with D01 reminder-only and D02 manual examination authority. Migration application, activation, generated rows and data impact remain UNKNOWN. S04/L00/Owner decision brief remains a pending dependency; do not change D01–D08.
3. **D07:** the three already inspected source candidates remain single-calf-shaped and do not evidence one birth event to N individually identified offspring. D07 remains NOT SATISFIED at inspected-source level; current deployed/staging schema remains UNKNOWN. Do not reinterpret the D07 business rule.
4. **Migration lineage:** all four staging ledger ↔ exact source pairs remain 0/4 exact matches and NOT RECONCILED. No new exact original locator is supplied by S08. Later timestamp/similar-name candidates remain invalid substitutes.
5. **RR-01 Production provenance:** `STAGING_AUTH_RLS_FUNCTION_SECURITY_REVIEW.md` explicitly names Production project `ulrkpktdtchsrcdoevum`; its reported trigger/catalog observations are historical Production-target observations only. The reported `requested_role` / PETUGAS approval behavior is a reported source risk, not a verified current vulnerability and not staging evidence.
6. **RR-02 staging-source vs deployment:** isolated branch source `demo/v8-staging-reconciliation` contains a staging ref string (source-only). It does not prove deployed preview host/build, Auth issuer, database, Edge Functions, or credentials align to the same staging project. Historical staging snapshots conflict; current staging identity/schema/ledger/security remain UNKNOWN/BLOCKED.
7. **Security / N-AUTH:** no new authoritative target-bound staging policy, grants, trigger, RPC/SECURITY DEFINER ACL, Edge Function deployed hash/caller/JWT boundary, or signed actor/action/resource/scope package was supplied by S09 resume. Staging security sign-off remains BLOCKED. N-AUTH-01…10 remain subcases, 0/10 executed; N-AUTH-09 is PARTIAL only for documented inactive-PETERNAK policy baseline, runtime denial NOT RUN.
8. **Frontend:** S07 reports NO NEW DELTA. Existing surface/form/state/viewport evidence remains traceable via S07 artifacts; screenshot/browser/runtime acceptance remains NOT RUN/BLOCKED. No UI Test ID is added.
9. **Dashboard/CSP:** prior browser access was blocked before application content loaded. Deployment READY is not functional/browser proof; cards, links and polling remain NOT VERIFIED.
10. **Owner parameters and architecture decisions:** P-01…P-20 remain TBD. Proposed RPC-first/API facade, environment topology and other architecture choices remain recommendations/decision requests, not Owner decisions. S04 resume decision brief was not yet found at this checkpoint.

| Canonical ID family | Count / current status | Resume delta disposition |
|---|---:|---|
| STR-01…STR-06 | 6 | Retain prior §22 overlay. Architecture, provenance, preview/browser and trust-boundary dependencies remain BLOCKED/PARTIAL as previously recorded; no runtime result promoted. |
| AUTH-01…AUTH-08 | 8 | Retain prior §22 overlay. N-AUTH mappings and RR-01/RR-02 provenance remain; current effective staging enforcement UNKNOWN/BLOCKED; NOT RUN. |
| DATA-01…DATA-10 | 10 | DATA-01 PENDING; DATA-02…DATA-10 BLOCKED. S08 confirms no status promotion; D07 gap and 0/4 lineage remain. |
| DEP-01…DEP-05 | 5 | Retain prior §22 overlay. DEP-03 is control-plane/source provenance only; public reachability/browser and environment isolation remain BLOCKED/NOT VERIFIED. |

**Integrity invariant:** exactly 29 canonical Test IDs remain the only top-level S06 IDs. N-AUTH-01…10 remain mapped negative subcases and do not create additional top-level IDs. D01–D08 are unchanged. P-01…P-20 remain TBD. All 29 canonical tests retain their §22.4 status overlay; no runtime result is promoted by this resume integration. Runtime acceptance, security, persistence, browser and dashboard functional tests remain NOT RUN/BLOCKED; runtime authorization remains NOT GRANTED. No technical finding is newly marked RESOLVED or ACCEPTED RISK.

### 23.4 Open blockers, evidence owners and required closure material

| Blocker | Current disposition | Required evidence / decision |
|---|---|---|
| BR-11 — KIBAR 7.1 GOLD STANDARD identity | BLOCKED | Owner/L00 designates immutable 7.1 repository/ref/commit/blob and approved evidence that it represents the client-validated build. |
| BR-12 — D01/D02 v11 disposition | BLOCKED | S04 formal decision brief and explicit L00/Owner disposition; exact migration application/data impact remain UNKNOWN. |
| BR-13 — four migration ledger/source pairs | BLOCKED, 0/4 | Immutable original SQL path/version/name/commit/blob or formally approved recovery-governance decision; no timestamp substitution. |
| BR-14 — D07 1:N source/schema | BLOCKED / NOT SATISFIED at inspected-source level | Exact conformant source/schema evidence for a parent birth event with N child offspring and per-offspring permanent UUID/genealogy; current staging schema remains UNKNOWN. |
| BR-15 — RR-01/RR-02 staging security provenance | BLOCKED / UNKNOWN | Target-bound current staging Auth/RLS/grants/trigger/RPC/Edge evidence and deployed host/build/Auth/database/function alignment; Production evidence excluded. |
| BR-16 — browser/CSP functional acceptance | BLOCKED / NOT RUN | A permitted, accessible browser path and approved isolated target; screenshot and live card/link/polling evidence. No retry through the same denied path is inferred. |
| BR-17 — Owner decisions P-01…P-20 | TBD | Explicit Owner decisions in their respective groups; staff recommendations are not approval. |

### 23.5 Read-only attestation and checkpoint handoff

This resume integration uses Issue #38 comments, existing GitHub document/source artifacts and exact branch/path read-backs only. No login, operational search, submit, SQL, migration execution, database/Supabase access, Auth/RLS/grant/policy mutation, RPC/Edge Function invocation, secret inspection, configuration or application-code edit, deployment, merge, or Production/staging access was performed. This section does not authorize any subsequent runtime activity.

**Handoff:** S06 remains the sole Master Matrix owner. S04 final decision brief, any S02 resume evidence map, and exact source locators not yet found remain dependencies for a subsequent checkpoint. S10 should independently review this exact checkpoint after post-publication read-back. Overall disposition remains **WC04 PARTIAL / BLOCKED — NOT COMPLETE**.
### 22.7 READ-ONLY Attestation and L00 Handoff

This consolidation read the specified Issue #38 comments and fetched the referenced GitHub documentation/source files. The only intended repository mutation is this documentation-only append to the existing S06 Master Matrix branch. No database/catalog query, SQL, migration, Production/staging login/access, operational data read/write, Auth/RLS/grant/policy mutation, RPC/Edge Function invocation, secret/configuration change, application source edit, deployment, merge, or runtime test was performed. No operational data impact is asserted.

**S06 recommendation to L00:** review the updated Master Matrix, remedial change summary, source register and blocker register. Keep the WC04 integration gate **BLOCKED** until the named evidence/Owner decisions close. Do not declare WC04 complete, issue integration/security/runtime PASS, grant runtime authorization, or label the client demo ready on the basis of documentation completeness alone.

**End of WC04 Remedial Consolidation — pending L00 review.**
