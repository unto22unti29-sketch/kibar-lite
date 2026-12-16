# KIBAR Lite 8.0 — Frontend QA Crosswalk WC04

**Staff:** S07 — Frontend QA Engineer  
**Work cycle:** WC04 Support  
**Reporting:** L00 — Project Commander  
**Branch:** `docs/s07-frontend-qa-crosswalk-wc04`  
**Authority:** STRICT READ-ONLY  
**Runtime disposition:** NOT RUN

## 1. Purpose and authority

This document maps the submitted S05 WC04 frontend/backend contract review to the canonical S06 WC04 Master Traceability Matrix. It is a frontend crosswalk only. It does not replace, fork, renumber, or independently re-status S06's master matrix.

**Ownership**
- S05 (#7772769748): primary frontend page, workflow, form, state and responsive specification.
- S06 (#7775069471): sole owner of the 29-test master baseline, acceptance criteria, dependencies and master status.
- S07: maps frontend surfaces and required evidence to the existing IDs; reports frontend-specific gaps.
- L00: owns approvals, environment authorization and cross-staff prioritization.

**Evidence labels:** specification mapping is not runtime evidence. No login, production access, operational search, form submission, database action, deployment, source-code change, or runtime test was performed by S07. No PASS or FAIL is claimed.

## 2. Source baseline and reconciliation

| Source | Reference | Use in this crosswalk |
|---|---|---|
| S05 WC04 Frontend ↔ Backend Contract Integration Review | #7772769748; source blob `68e3704204f540f07a377b08240e6a5b0127462a` | Primary page/workflow, command boundary, UI states, responsive criteria, UX-01..UX-10, SS-01..SS-16 |
| S06 WC04 Master Traceability Matrix | #7775069471; source blob `50c7d728cda7bf70a510cd2acfdab954de208467` | Canonical 29 Test IDs and WC04 reconciled crosswalk |
| S06 WC03 QA Blueprint | #7770449903 | Historical QA framing; superseded where S06 WC04 explicitly reconciles it |
| S01 WC04 Architecture Integration Review | #7772591676 | Architecture/environment boundary and deployment evidence dependencies |

S06 WC04 explicitly corrects the stale WC03 note that S05 was missing: S05 WC03 and WC04 are submitted/read-back verified; specification integration is present. Runtime visual evidence remains NOT RUN/BLOCKED. This crosswalk therefore uses S06 WC04 as the current baseline and does not reopen that audit.

### Canonical test ID integrity

The canonical Section 2 baseline contains **29 IDs**:
- STR-01..STR-06 (6)
- AUTH-01..AUTH-08 (8)
- DATA-01..DATA-10 (10)
- DEP-01..DEP-05 (5)

Total: **29/29 preserved**. N-AUTH-01..10 are security subcases/dependencies, not new top-level Test IDs. UX-01..UX-10 and SS-01..SS-16 are S05 frontend evidence references, not new S06 Test IDs.

## 3. Frontend page and workflow inventory

The following inventory is derived from S05 WC04. “Target surface” means a specified frontend surface, not proof that the feature is deployed or enabled.

| ID | Page / surface | Main form, interaction or workflow | State / responsive focus | Existing S06 coverage |
|---|---|---|---|---|
| FE-01 | Main sign-in and shared app shell | Identifier/password entry, submit, profile resolution, role-neutral navigation | Loading, invalid credentials, unauthorized, expired session; UX-01 | STR-01, STR-03, STR-04, AUTH-01..05 |
| FE-02 | Petugas sign-in / entry route | Dedicated route, authentication, approved-profile landing | Loading, pending/unapproved, error; UX-02 | STR-02, AUTH-03, AUTH-04 |
| FE-03 | SUPERADMIN dashboard | Scope-aware KPI/task projection and navigation | Loading, empty, partial data, error; UX-10 | STR-04, DATA-10 |
| FE-04 | ADMIN dashboard | Assigned-region dashboard projection | Scope, freshness, partial panel failure; UX-10 | STR-04, DATA-10 |
| FE-05 | PETUGAS dashboard | Assigned operational task projection | Empty/loading/overdue/error; UX-10 | STR-04, DATA-10 |
| FE-06 | PETERNAK route/dashboard | Future farmer portal surface | Must remain inactive/hidden; no session or route grant assumed | STR-03, STR-04, STR-06, AUTH-06/07 |
| FE-07 | Geography selectors | District → village cascading selectors using stable IDs | Loading/empty/failed catalogue, parent-child reset; UX-03 | DATA-01, DATA-02, DATA-10 |
| FE-08 | Animal search and results | Search, filters, pagination, select canonical animal UUID | Loading, empty, partial, error, unauthorized; UX-07 | DATA-01, DATA-10, AUTH-07 |
| FE-09 | Animal detail and history | Read animal identity and linked IB/PKB/birth/genealogy panels | Per-panel loading/empty/error/partial state; UX-08 | DATA-05, DATA-10, AUTH-07 |
| FE-10 | Input IB | Select exact animal, verify farmer relationship, enter approved event fields, submit distinct IB cycle | Validation, duplicate/retry conflict, unknown outcome, success/read-back; UX-03 | DATA-01, DATA-02, DATA-06, DATA-09 |
| FE-11 | PKB reminder panel | Read reminder and due/rule metadata separately from examination result | Loading, empty, overdue, stale/partial, error; UX-04 | DATA-03, DATA-10 |
| FE-12 | Manual PKB examination | Select exact IB cycle, record actual examination date and POSITIF/NEGATIF result | Validation, unauthorized, conflict, success/read-back; UX-04 | AUTH-06, DATA-03, DATA-08, DATA-09 |
| FE-13 | Tindak Lanjut task list/detail | Read administrative follow-up task; any transition only if separately authorized and contracted | Loading, empty, due/overdue, stale, partial/error; UX-05 | DATA-03, DATA-04, DATA-10 |
| FE-14 | Birth report | Select exact mother UUID and IB cycle; record actual event and 1..N calf observations | Repeatable calf rows, validation, pending confirmation, conflict; UX-06 | DATA-04, DATA-07, DATA-09 |
| FE-15 | Birth confirmation | Review reported event/calf rows; separate authorized confirmation | Unauthorized, pending, conflict, success/read-back; UX-06 | AUTH-06, DATA-04, DATA-07, DATA-08 |
| FE-16 | Confirmed birth correction | Protected correction request with reason and approval, not inline overwrite/delete | Unauthorized, validation, conflict, audit result | AUTH-06, AUTH-08, DATA-08 |
| FE-17 | User/staff administration | Provisioning, approval, status/role changes, if explicitly specified and authorized | Loading, empty, validation, unauthorized, conflict, audit | AUTH-06, AUTH-08 |
| FE-18 | Farmer verification / ownership assignment | Verify relationship and assign/transfer ownership only under approved workflow | Empty, ambiguous match, conflict, unauthorized | AUTH-07, DATA-02, DATA-10 |
| FE-19 | Reports / export | Scoped report projection, field masking, export audit | Loading, empty, partial, error, unauthorized | DATA-01, DATA-10, STR-06 |
| FE-20 | Audit timeline / repair / spam / recovery surfaces | Restricted read projection or approved request workflow only | Unauthorized, empty, partial, error, conflict | STR-06, AUTH-06, AUTH-08, DATA-08 |

### Workflow invariants to preserve

1. Animal UUID and IB cycle UUID are distinct canonical identities. Names/phone numbers and client filters are not ownership or authorization proof.
2. Reminder/task projections are not clinical results or actual births. Manual PKB examination is a separate fact.
3. Follow-up completion must never create a birth event or calf record.
4. Birth reporting and birth confirmation are separate stages. The target supports one birth event to 1..N calves, but S06 records a current staging single-calf-shaped gap; frontend cannot claim deployed multi-calf support until backend schema/provenance and read-back close it.
5. Success is displayed only after server commit and canonical reference; independent read-back is required for acceptance.
6. Same idempotency key + same request hash must resolve to the original logical result; same key + different hash is a conflict. A genuinely new same-day IB event remains a distinct cycle.
7. No action control is treated as granted from a proposed menu or frontend visibility. S02/Owner authorization remains authoritative.
8. PETERNAK remains inactive. No portal activation, login, or access is implied.

## 4. Form and interaction → acceptance crosswalk

| Frontend interaction | Acceptance requirement | Existing S06 Test ID(s) | Required evidence (future authorized QA) |
|---|---|---|---|
| Sign-in submit and profile load | Trusted Auth subject resolves to one valid profile; no client-selected role; invalid/unapproved identity gets no session | STR-01, STR-02, STR-04, AUTH-01..04 | Sanitized Auth outcome, profile UUID/role/status assertion, route capture, no-session negative cases |
| Session restore, refresh, logout, expiry | Revoked/expired session cannot retain protected view; no automatic replay of a write under a new session | AUTH-05 | Redacted session timeline, protected-view clearing, stale-token denial |
| Role navigation and protected control visibility | Navigation is consistent with Owner-approved role/action/scope matrix; backend rechecks all commands | STR-03, STR-04, STR-06, AUTH-06, AUTH-08 | Signed matrix, role-specific fresh-context screenshots, server-side positive/negative authorization assertions |
| Geography cascade | Stable district/village IDs; child options reset on parent change; catalogue failure is not “empty” | DATA-01, DATA-02, DATA-10 | Read schema, parent-child fixture assertions, loading/empty/error captures |
| Animal search/filter/select | UUID-based result; scope enforced server-side; pagination and partial-panel failures are explicit | AUTH-07, DATA-01, DATA-10 | Sanitized query/result, principal/scope, UUID list, pagination cursor and cross-scope denial |
| Input IB submit | Required fields and approved date rules validated; distinct event identity; server-generated cycle UUID; no premature success | DATA-01, DATA-02, DATA-06, DATA-09 | Field/error vectors, request/correlation/idempotency IDs, response UUID and independent read-back |
| PKB reminder display | Reminder/due projection remains separate from manual result; no client-calculated authoritative due date | DATA-03, DATA-10 | Server due/rule metadata, reminder read projection, explicit distinction in UI |
| Manual PKB submit/correct | Exact IB cycle linked; authorized examiner/corrector; POSITIF/NEGATIF is manually recorded; audit retained | AUTH-06, DATA-03, DATA-08, DATA-09 | Actor/role, cycle UUID, result, response, audit read-back and negative unauthorized case |
| Follow-up task action | Task is administrative; transition command/state machine must be specified; no implied complete/reschedule/cancel | DATA-03, DATA-04, DATA-10 | Task projection, allowed transition contract, actor/scope, before/after and audit |
| Birth report with repeatable calf rows | Exact mother and IB cycle; one event supports 1..N calf observations; report remains pending confirmation | DATA-04, DATA-07, DATA-09 | Event UUID, each calf observation, request payload shape, staging schema and read-back |
| Birth confirmation | Confirmation is separate and privileged; policy defines event-level/per-calf confirmation and SoD | AUTH-06, AUTH-08, DATA-04, DATA-07, DATA-08 | Approved actor matrix, confirmation response, calf UUIDs, genealogy links and audit |
| Correction / audit view | Protected correction is reasoned and authorized; no direct overwrite/delete; only allowlisted audit projection exposed | STR-06, AUTH-06, AUTH-08, DATA-08 | Denial of direct mutation, correction request/approval, before/after and audit references |
| Dashboard/report/export | Server-provided scope, freshness and completeness; partial query failure not shown as zero; field mask and export audit | STR-04, STR-06, DATA-10 | Projection contract, scope assertions, partial failure test, export audit and masked sample |
| Repair/spam/recovery | No destructive action until exact operation, authorization and recovery semantics are approved | STR-06, AUTH-06, AUTH-08 | Explicit operation contract, least-privilege denial, audit/recovery evidence |

## 5. UI state and recovery acceptance

The state model below applies to all relevant pages/forms. A single toast or spinner is not sufficient evidence.

| State | Trigger / precondition | Required frontend behavior | Acceptance evidence |
|---|---|---|---|
| Loading | Read/write request pending | Visible progress/skeleton; preserve action context; prevent repeated taps | Screenshot + interaction/DOM evidence; no duplicate request |
| Empty | Authorized read succeeds with zero rows | Explicit no-records-in-this-scope message; distinct from failure | Successful response with zero rows and matching UI |
| Validation | Local field invalid or server validation response | Inline field error and summary; focus first invalid field; preserve safe input | Invalid vector, field mapping and no false success |
| Success | Server confirms committed write | Show canonical record/cycle/event reference and timestamp; provide detail/read-back route | Commit response plus independent read-back |
| Error | Terminal business/server failure | Safe actionable message and correlation reference; no SQL/stack/secret/PII leakage | Sanitized response/error mapping and screenshot |
| Unauthorized | Missing session, inactive/unapproved profile, role/scope denial | Fail closed; distinguish sign-in required from access denied; clear protected view | Denial response and protected data not visible |
| Session expired | Refresh/re-authentication fails or token revoked | Clear protected data; require authentication; never silently replay write | Fresh-context/session evidence and stale-session denial |
| Conflict | Stale version, duplicate/ambiguous identity, cycle mismatch, idempotency hash mismatch or concurrent update | Explain conflict safely; do not overwrite or silently last-write-wins; provide approved resolution only | Conflict response, unchanged record assertion, resolution audit |
| Offline | Network unavailable before/during request | Preserve safe local values; indicate not sent vs outcome unknown; no durable-save claim | Network trace and UI capture |
| Unknown write outcome | Timeout/disconnect after server may have received request | Freeze duplicate submit; reconcile using correlation/idempotency reference before retry | Same-key reconciliation result; no duplicate domain record |
| Partial data | One history/dashboard panel fails while others succeed | Mark only failed panel incomplete; do not convert error to zero/no history | Per-panel response/error and UI evidence |

S05 notes that the complete machine-readable error catalogue is not frozen. S07 does not invent HTTP/RPC codes, retryability flags, field-error schema, rate-limit mapping, or correlation format. S03 must publish the canonical error contract.

## 6. Responsive and accessibility crosswalk

S05 WC04 supplies the viewport targets below. These are test specifications, not executed results.

| S05 class | Width | Required acceptance | Existing S06 mapping |
|---|---:|---|---|
| Small mobile | 320–374 px | Single column; no horizontal page scroll; labels/actions visible; bottom navigation does not cover submit | STR-05; UX-01 |
| Mobile | 375–600 px | Single-column forms/cards; full-width primary action; safe-area inset; scrollable modal | STR-05; UX-02..UX-07 |
| Tablet portrait | 601–900 px | Compact/collapsible navigation; readable two-column forms where appropriate; touch target ≥44×44 CSS px | STR-05; UX-05/06 |
| Tablet landscape | 901–1199 px | Collapsible sidebar; readable two-column content; cramped tables adapt to cards | STR-05; UX-08/09 |
| Desktop | ≥1200 px | Sidebar + top bar; bounded content width; KPI columns only where labels fit; useful detail/timeline layout | STR-05; UX-09/10 |

### UX viewport-to-test mapping

| S05 UX ID | Viewport / page | Checks | S06 Test ID(s) |
|---|---|---|---|
| UX-01 | 320×720 sign-in and app shell | No clipping/overflow; validation and controls visible | STR-01, STR-05, AUTH-01..05 |
| UX-02 | 360×800 Petugas entry | Login controls/help/notices visible; no footer overlap | STR-02, STR-05, AUTH-03/04 |
| UX-03 | 390×844 IB form | Field order, dependent locality, validation, submit visibility | STR-05, DATA-01/02/06/09 |
| UX-04 | 390×844 PKB exact-cycle selection | Long labels wrap; reminder/result remain separate | STR-05, DATA-03/08/09 |
| UX-05 | 768×1024 follow-up list | Due/overdue/empty/error states readable; touch controls ≥44 px | STR-05, DATA-03/04/10 |
| UX-06 | 390×844 birth form with 2+ calf rows | Repeatable rows, add/remove, pending-confirmation label; no clipping | STR-05, DATA-04/07/09 |
| UX-07 | 390×844 animal search | Search/filter/loading/no-results/results/pagination | STR-05, DATA-01/10 |
| UX-08 | 1024×768 animal detail/history | Identity hierarchy; partial panel differs from empty | STR-05, DATA-05/10 |
| UX-09 | 1366×768 admin/report/audit, only if approved | Scope, masking, no unapproved action affordance | STR-05, STR-06, DATA-10 |
| UX-10 | 1440×900 dashboard | Scope/freshness/KPI labels/navigation; no overly wide forms | STR-04, STR-05, DATA-10 |

**Universal responsive pass criteria:** no horizontal overflow, clipping, overlap or obscured action; touch targets ≥44×44 CSS px for touch-first controls; visible keyboard focus and logical tab order; dropdowns operable without hover; modal focus managed; zoom/text scaling does not clip content; first invalid field is focused; all state classes remain distinguishable.

### Screenshot evidence mapping

S05's SS-01..SS-16 screenshot register remains the source register. The crosswalk must not fabricate a one-to-one mapping where S05 has not specified one. For every captured image, record: SS ID, S06 Test ID, page/state, exact viewport, browser/OS/version, target URL and immutable deployment SHA, timestamp, synthetic fixture identifier, and whether it is specification/mock or authorized runtime evidence.

No screenshot is currently represented as an S07 runtime PASS. S06 remains the authority for final evidence acceptance.

## 7. Existing 29 Test ID crosswalk

This table is a frontend index into S06 WC04 Section 12, not a replacement master matrix. All 29 IDs are retained exactly.

| Test ID | Frontend page / state coverage | Frontend acceptance focus | Minimum future evidence | Current disposition |
|---|---|---|---|---|
| STR-01 | Main entry, sign-in shell, loading/error | Correct intended public shell and route; UX-01 | HTTP/redirect trace, title, sanitized screenshot/asset summary | BLOCKED / NOT RUN |
| STR-02 | Petugas entry, sign-in, pending/error | Correct Petugas route/assets; UX-02 | Route/asset status manifest, screenshot/DOM summary | BLOCKED / NOT RUN |
| STR-03 | Shared shell, role navigation, page/action map | Only approved page/actions represented; PETERNAK inactive | Source mapping + signed role/action/scope matrix | PENDING freeze |
| STR-04 | SUPERADMIN/ADMIN/PETUGAS dashboards; PETERNAK inactive | Correct role landing and navigation; no assumed grants | Fresh-context synthetic role captures + server assertions | BLOCKED / NOT RUN |
| STR-05 | All page/form states and responsive viewports | No overflow/clipping/overlap; accessibility and 44px touch target | Exact viewport screenshots + DOM/interaction evidence | PENDING specification; runtime NOT RUN |
| STR-06 | Every protected action, unauthorized/error/conflict state | Backend denies wrong role/scope and direct bypass; UI fails closed | Sanitized request/response + effective RLS/grants/ACL/function evidence | BLOCKED / NOT RUN |
| AUTH-01 | SUPERADMIN sign-in/profile loading | Trusted one-to-one Auth/profile binding | Sanitized Auth UID/profile/role/status evidence | BLOCKED / NOT RUN |
| AUTH-02 | ADMIN sign-in and normalization errors | Canonical identifier and collision behavior | Normalization vectors + collision-negative case | BLOCKED / NOT RUN |
| AUTH-03 | Petugas sign-in/provisioning/pending approval | No session before approval and assigned scope | Profile/approval/scope assertions + route capture | BLOCKED / NOT RUN |
| AUTH-04 | Invalid credentials, disabled/unapproved/profile-less | No session; non-enumerating error | Per-case sanitized response and no-session assertion | BLOCKED / NOT RUN |
| AUTH-05 | Restore/refresh/logout/revocation/session expired | Protected view cleared; stale token loses authority | Redacted session timeline + clean-context assertions | BLOCKED / NOT RUN |
| AUTH-06 | Role/action controls; PKB/birth protected actions | Only explicitly approved actor can act; direct bypass denied | Positive/negative role matrix, denial and audit evidence | BLOCKED / NOT RUN |
| AUTH-07 | Farmer selector, animal search/detail and ownership scope | Verified relationship only; cross-farmer isolation | Synthetic ownership graph, per-principal read/deny evidence | BLOCKED / NOT RUN |
| AUTH-08 | Admin/provisioning/approval/correction controls | No role injection/self-approval; protected changes audited | Function provenance, negative cases, audit read-back | BLOCKED / NOT RUN |
| DATA-01 | All forms and service/read projections | Every UI operation maps to exact approved backend contract | Form→command/read→schema contract map and diff | PENDING contract freeze |
| DATA-02 | Animal selection/create-if-approved and Input IB | Canonical UUID, verified ownership, distinct same-day IB cycle | Request/response IDs, IB UUIDs and independent read-back | BLOCKED / NOT RUN |
| DATA-03 | PKB reminder, manual examination and follow-up task | Reminder ≠ result; task ≠ birth; manual result linked to exact cycle | Rule/due metadata, exam/result, task projection and actor audit | BLOCKED / NOT RUN |
| DATA-04 | Follow-up, birth report, confirmation, calf/genealogy | One event to 1..N calves; separate report/confirm; follow-up never creates birth | Event/calf UUIDs, genealogy, confirmation and audit evidence | BLOCKED / NOT RUN |
| DATA-05 | Success/detail/history and fresh-context reopen | Durable record accessible by canonical UUID after reopen/relogin | Two-context read-back with same UUID and sanitized field comparison | BLOCKED / NOT RUN |
| DATA-06 | IB retry/repeat, reminder and confirmation retry | Same-key idempotency; mismatch conflict; genuine event distinct | Correlation/idempotency IDs, response replay and distinct UUID assertions | BLOCKED / NOT RUN |
| DATA-07 | Birth multi-calf aggregate | Atomic parent/child/genealogy commit; rollback has no partial rows | Transaction trace, before/after counts, FK/orphan and rollback evidence | BLOCKED / NOT RUN |
| DATA-08 | PKB/birth correction and audit timeline | Reasoned correction, actor/approver, immutable history; no direct overwrite | Original/corrected record, audit, reason, approver and denial evidence | BLOCKED / NOT RUN |
| DATA-09 | Form validation, duplicate, date/status/FK and conflict | Invalid inputs rejected without partial/fabricated records | Negative-case matrix, sanitized error and zero-partial-write proof | BLOCKED / NOT RUN |
| DATA-10 | Search/filter/history/dashboard/task/report | UUID-based, scoped read; partial panels distinct; task vs birth counts separate | Principal/scope, UUID results/counts, pagination and cross-scope denial | BLOCKED / NOT RUN |
| DEP-01 | Main entry route | Intended public route resolves in approved environment | Timestamped HTTP/redirect/fingerprint evidence | BLOCKED / NOT RUN |
| DEP-02 | Petugas route and critical assets | Route/assets resolve without unexpected 404/5xx | Per-asset status, sanitized console/network trace and screenshot | BLOCKED / NOT RUN |
| DEP-03 | Candidate release metadata (not UI runtime) | Deployment mapped to immutable commit and intended environment | Control-plane metadata + immutable Git ref | VERIFIED-IN-CONTROL-PLANE only per S06; not public/runtime PASS |
| DEP-04 | Main/Petugas route stability across contexts | Three successful checks ≥30 minutes, consistent fingerprint | Three timestamped traces and context metadata | BLOCKED / NOT RUN |
| DEP-05 | Client-shareable responsive shell | Approved demo URL/SHA, anonymous access, responsive surfaces, no operational data | Route/asset trace, viewport screenshots, browser metadata | PENDING approval; runtime NOT RUN |

## 8. Frontend coverage gaps and blockers

| Priority | Gap / blocker | Affected surface / Test IDs | Closure owner / required evidence |
|---|---|---|---|
| CRITICAL | Owner role × action × scope grants and SoD not frozen; no positive grant may be inferred | Navigation and all write controls; STR-03/04/06, AUTH-06/08 | Owner + S02; signed permission matrix and effective backend enforcement |
| CRITICAL | Examiner, birth reporter/confirmer and correction authority unresolved (P-08/P-09/P-17) | PKB, birth, correction; AUTH-06/08, DATA-03/04/08 | Owner + S02/S03/S04; approved actor/approval policy and command contracts |
| CRITICAL | D07 target 1:N conflicts with current staging single-calf-shaped QA model | Birth form and confirmation; DATA-04/07 | S03 + S04 + L00; schema/migration provenance, multi-calf contract and independent read-back |
| HIGH | Search, dashboard, geography, reminder, follow-up and audit read projections incomplete | FE-03..FE-20; DATA-01/03/10 | S03; typed read schemas, pagination, scope, partial-data and freshness semantics |
| HIGH | Canonical error/conflict/retry/session-expiry catalogue incomplete | All forms/auth; AUTH-04/05, DATA-06/09 | S03 + S02; stable error codes, field errors, retryability and correlation contract |
| HIGH | Scheduler rule/timezone/identity/catch-up unresolved | PKB/follow-up; DATA-03/04/10 | S03 + S04 + Owner; authoritative rule metadata and monitored schedule evidence |
| HIGH | Ownership verification/transfer/shared visibility unresolved (P-13) | Animal selector/search/detail; AUTH-07, DATA-02/10 | Owner + S02/S03; verified relationship and scope contract |
| HIGH | Account provisioning, repair/spam/recovery and export operations incomplete | Admin/report/exception pages; AUTH-08, STR-06, DATA-10 | S02/S03 + Owner; exact operation, role, masking, retention and audit contract |
| HIGH | Runtime visual/interaction evidence absent | All UX-01..UX-10, SS-01..SS-16; STR-01..05, DEP-01/02/04/05 | L00 authorizes isolated target and test window; QA captures reproducible evidence |
| MEDIUM | S05 screenshot register needs explicit per-image S06 mapping | SS-01..SS-16; STR-05/DEP-05 | S06 owns master evidence register; S07 can supply page/state mapping |
| MEDIUM | S05 proposed W/R/C matrix is not a permission grant | All action controls; STR-03/06 | S02/Owner signed matrix supersedes UI proposal |

## 9. Runtime prerequisites and stop conditions

Before any runtime execution, L00 must separately approve:
1. Exact target URL, environment classification, immutable deployment SHA and inspection method.
2. Confirmation that the target is isolated from production operational data, or explicit narrowly scoped read-only authorization if that is the approved test design.
3. Synthetic fixtures/accounts and their permitted scope; no real farmer/livestock data.
4. Specific test cases, roles and allowed actions. No write/submit/failure-injection test without separate explicit authorization.
5. Browser/device matrix and evidence retention location.
6. Stop conditions for unexpected production indicators, real data, privileged access, write side effects, or ambiguous environment.

**Immediate stop:** any uncertainty that a route, Auth session, search, form, API, or database is connected to operational production. Do not “test carefully” against real data.

## 10. Evidence checklist for future closure

- [ ] Exact target URL, environment and immutable commit recorded.
- [ ] Owner-approved role/action/scope and SoD matrix linked.
- [ ] S03 typed read/write and error/conflict contracts frozen.
- [ ] D07 1:N schema and migration provenance reconciled.
- [ ] Synthetic account/fixture manifest approved.
- [ ] UX-01..UX-10 screenshots labeled with viewport/browser/time.
- [ ] SS-01..SS-16 mapped to the applicable S06 Test ID(s).
- [ ] Interaction/DOM evidence retained for validation, focus, dropdown, modal and touch targets.
- [ ] Required API response, correlation/idempotency ID and independent read-back retained.
- [ ] Unauthorized/session-expired/conflict/partial/offline states evidenced safely.
- [ ] S06 owner updates the master status; S07 does not independently mark master PASS/FAIL.

## 11. Deliverable status and read-only attestation

**S07 document status:** specification crosswalk assembled from S05 WC04 and S06 WC04.  
**Canonical test integrity:** 29/29 IDs preserved; no new top-level test ID created.  
**Runtime:** NOT RUN.  
**PASS/FAIL:** none claimed.  
**Application/data changes:** none.  
**Source code/deployment/merge:** none.  
**Authority:** documentation-only change on the dedicated S07 branch.

S07 hands this frontend crosswalk to L00 and S06 for integration into the canonical master matrix. S06 retains ownership of all master acceptance criteria and statuses.
