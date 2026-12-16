# KIBAR Lite 8.0 — Frontend ↔ Backend Contract Integration Review (WC04)

**Staff:** S05 — Frontend & UX Engineer  
**Work Cycle:** WC04 — Frontend Backend Contract Integration Review  
**Status:** REVIEW COMPLETE — contract mapping delivered; implementation readiness BLOCKED  
**Authorization:** STRICT READ-ONLY  
**Runtime / visual verification:** NOT RUN / NOT VERIFIED  
**Purpose:** reconcile WC03 frontend UX with S03 backend design and S02 authorization closure; this is not a redesign, API implementation, permission approval, or runtime certification.

---

## 1. Executive disposition

S05 WC03 is **substantially compatible at the domain-flow level** with S03 WC03 and the D01–D08 business semantics. The frontend can represent the proposed backend lifecycle without inventing new business outcomes, provided it treats the S03 command names as logical contract labels—not deployed endpoint names—and keeps all writes gated until S02 authorization and S03 authoritative contracts are closed.

The integration is **not implementation-ready** for five principal reasons:

1. **No final positive action grants:** S02 WC04 says an action is DENY / NOT GRANTED for authorization design and acceptance until the Owner signs the action-level permission. SUPERADMIN, ADMIN and PETUGAS are observed role candidates, not approved grants. P-08, P-09, P-13 and P-17 remain OPEN/TBD. PETERNAK remains INACTIVE.
2. **S03 is a target design, not an endpoint catalogue:** it supplies proposed logical commands and entity concepts, but not immutable deployed endpoint names, request/response JSON schemas, exact error-code catalogue, all read projections, or a complete account/admin/report API contract. This review deliberately does not fabricate any.
3. **Critical UI flows need server contracts before controls can be enabled:** session/profile resolution, dashboard projections, geography catalogue, paginated animal search, task state transitions, per-calf confirmation, correction approval, account administration, report export and audit reads are incomplete or conditional.
4. **Current staging evidence is not target conformance:** S03 reports the current QA birth model is single-calf-shaped, while D07 requires one birth event to many calves. Four staging migration ledger versions remain NOT RECONCILED. S03 reports pg_cron available but not installed. None of this proves that the proposed target schema is deployed.
5. **No runtime acceptance:** all S06 tests remain NOT RUN; anonymous route reachability and authenticated visual evidence remain blocked/unknown. No screenshot, responsive render, successful save, or authorization enforcement is certified here.

**Overall result:** SPECIFICATION-LEVEL ALIGNMENT WITH MATERIAL CONTRACT GAPS. UI may be designed against the proposed logical contract, but production-capable actions must remain disabled/hidden or clearly unavailable until Owner authorization, exact S03 request/response contracts, S02 enforcement evidence and separate QA approval are complete.

## 2. Evidence and scope

### 2.1 Documents reviewed

| Workstream | Evidence | Use in this review |
|---|---|---|
| S01 Architecture WC04 | Issue #7772591676; commit `5d7a338f602aaeca3c39920afe04d2b06fae87c0`; blob `f8637521a779438a631bf1c6e0e32920d0abfc52` | Backend boundary, environment isolation, stale traceability finding |
| S02 Auth Cross-Review WC03 | Issue #7772086540; commit `15f3d7576ead432e3a8df731850ec819114f52a8`; blob `3ca26bbee44417d4c4bf1a5c872dc3449ac0291d` | UI affordance/security conflicts and P-08/P-09/P-13/P-17 |
| S02 Security Closure WC04 | Issue #7772630503; blob `d9e74fa3c2ba004b34302b500877be60a1dfb405` | Current authorization disposition: deny-by-default, roles and evidence blockers |
| S03 Backend & Database Blueprint WC03 | Issue #7772172232; commit `0e97603ba4fbd7441051ad80ca0d069477b7d8af`; blob `6e461b4b14dd115cd65306f07e72b0d30e314eaf` | Logical schema, proposed commands, atomicity, idempotency, audit and scheduler |
| S04 Business Cross-Review WC03 | Issue #7772190066; commit `5a2f9fc49fbb054cc66d7fec246a762e4597498b`; blob `833cab8db2724d6c11cc5c1bfb83f5379e2a91b6` | D01–D08 and unresolved operational semantics |
| S05 Frontend & UX Blueprint WC03 | Issue #7772261128; commit `3f22cd61d9b13f939b9de894ed865a1f6a2a046c`; blob `213c1639522fc785293313b830482154afac1da2` | Pages, role/navigation proposals, flows, states, responsive targets |
| S06 Master Traceability WC03 | Issue #7772281759; commit `c603a7e057c79408db2f8e6f645afb45d8eb524c`; blob `cd40eae45571c17fcda91e9f2a0ed628f148dd8c` | 29-test catalogue and acceptance dependency baseline |
| Owner business decisions | Issue #7768546915 | D01–D08 business semantics only; not role/action authorization |

### 2.2 Evidence labels

- **SPEC-VERIFIED:** present in the cited immutable documentation.
- **SOURCE-VERIFIED:** present in previously inspected source; does not prove deployed behavior.
- **PROPOSED:** design-level contract only.
- **OWNER-TBD:** requires explicit Owner decision.
- **NOT-VERIFIED:** no authoritative effective backend/runtime evidence.
- **BLOCKED:** cannot be accepted or executed under current evidence/authorization.
- **NOT-IN-SCOPE:** prohibited by this read-only dispatch.

The S03 logical operation names below (for example `ib.create_cycle`) are labels from the blueprint. They are **not confirmed deployed routes, RPC signatures, Edge Function slugs or SDK method names**.

### 2.3 Review boundary

Only the listed Issue #38 reports and repository documentation artifacts were read. No application code, database, Auth, RLS, secrets, operational records or live environment was accessed. No login, registration, form submission, search request, RPC/Edge Function invocation, SQL, migration, deployment, merge or runtime test was performed.

## 3. Contract rules that govern every screen

1. **Backend is authoritative.** Frontend role flags, route guards, hidden navigation, disabled buttons and client-side filters are UX only—not security controls.
2. **No positive permission is inferred.** Until signed action × resource × scope approval exists, the action is not granted. A role appearing in the legacy UI or S05 matrix is not authorization.
3. **Actor and scope are server-derived.** Do not submit a trusted actor ID, role, approval state, farmer owner, district scope, confirmation actor or calf UUID as authoritative client data. S03 proposes derivation from verified Auth subject/profile and record-level policy.
4. **Writes use narrow domain commands.** S03 proposes RLS-protected reads and narrow authenticated RPC commands (or a trusted API facade over the same domain layer). L00/S01 must freeze the canonical boundary. Do not create two independently implemented write paths.
5. **No direct browser writes to core domain tables.** S03 proposes direct browser INSERT/UPDATE/DELETE be revoked for core domain tables. Frontend must not rely on the legacy direct-table-write pattern.
6. **Honest persistence states.** A toast, HTTP 200 or client-side state update is not proof of durable save. Show success only after committed server response; show stable record reference and support independent read-back.
7. **Retry safely.** Every mutating operation needs a backend-defined idempotency key, canonical request hash and retry semantics. A timeout is an unknown outcome until reconciled; never blind-resubmit.
8. **No silent conflict resolution.** Identity ambiguity, stale record version, concurrent change, same-key/different-payload and scope mismatch must not be overwritten by the client.
9. **Sensitive actions are separate workflows.** Birth confirmation/correction, account provisioning, farmer verification/transfer, destructive recovery and audit access cannot be implied by a page-level role.
10. **No inferred calculations.** Date intervals, due dates, timezone/calendar arithmetic, age ranges, same-day cycle order and per-calf confirmation semantics remain configuration/business decisions until Owner-approved.

## 4. Page and flow → S03 backend contract map

Status in this table is contract maturity, not test outcome.

| S05 page / flow | S03 logical backend surface | Frontend integration requirement | Result / unresolved contract |
|---|---|---|---|
| Main sign-in / Petugas sign-in | Auth subject → trusted profile lookup (conceptual); no canonical read operation specified | Resolve trusted role, active/approved status and scope after authentication; do not accept a user-selected role | **PARTIAL / TBD:** profile read schema, lifecycle states, sign-in errors, session refresh/revocation contract and route destination not frozen |
| Shared app shell / role navigation | Trusted profile and authorization decisions | Render only actions approved for current actor and scope; server must re-check every command | **BLOCKED:** no signed positive action matrix; S02 effective enforcement NOT VERIFIED |
| SUPERADMIN dashboard | Scope-enforced dashboard/KPI read projection | Display scope, freshness, partial-data status; do not calculate authoritative totals from incomplete client lists | **TBD:** S03 does not specify exact projection/query, fields, freshness or global-read permission |
| ADMIN dashboard | Assigned-region KPI/task read projection | Display only server-derived assigned scope | **TBD:** assignment model exists conceptually; projection schema and ADMIN scope grant unresolved |
| PETUGAS dashboard | Assigned-work/task read projection | Display only assigned operational records and permitted next actions | **TBD:** task projection, assignment source and positive action grants unresolved |
| PETERNAK entry/dashboard | Verified farmer-profile relationship and linked animal reads (future model) | Do not expose route, registration option, navigation or data access while inactive | **INACTIVE:** no activation policy or account provisioning contract |
| Geography selectors | Controlled district/village catalogue with stable IDs and parent relation | Load catalogue from server; cascade by IDs; validate assignment/scope server-side | **PARTIAL:** S05 needs read contract; S03 does not freeze exact catalogue names, fields, coverage, version or read method |
| Animal search | UUID-based animal read/search with scope and pagination; S03 names `animal.history.read` for history, not a complete search contract | Search by stable identity/approved aliases; filters are not authorization; cursor pagination; explicit partial-data state | **PARTIAL:** exact search operation, filter semantics, cursor schema, sort, result fields, debounce/rate limits and total-count behavior TBD |
| Animal detail/history | `animal.history.read` (proposed) | Read animal by permanent UUID and show linked IB, PKB, birth and genealogy with scope-safe pagination | **PARTIAL:** logical read exists; request/response schema, history pagination and masking policy TBD |
| Input IB | `animal.create` (conditional), `animal.assign_owner` (conditional), `ib.create_cycle` | Resolve existing canonical animal + verified farmer relationship; submit one distinct IB event with idempotency key; display server-generated cycle ID | **PARTIAL:** command concept defined; required fields, time requirement, age units/ranges, same-day ordering, date window and role grants TBD |
| PKB reminder panel | `pkb_reminder.reconcile` is a scheduler/staff command; read projection required | Display reminder and rule/due metadata separately from examination result; UI should not invoke scheduler command as ordinary user action | **PARTIAL:** write/reconcile concept defined; read projection and due calculation/version fields TBD |
| Manual PKB examination | `pkb_examination.record`; `pkb_examination.correct` | Select exact IB UUID; enter actual exam date/result; preserve distinction reminder ≠ clinical result; correction separate and reasoned | **BLOCKED for action:** examiner role, correction authority, NEGATIF follow-up, fields and result validation TBD; P-08/P-17 |
| Tindak Lanjut | Task read projection and task state-transition command; scheduler `birth_followup.reconcile` creates task only | Present task as administrative follow-up; complete/close only through authorized transition; never create birth from task completion | **PARTIAL:** S03 task entity and reconcile command proposed; task read/transition operations, states, due rules and actor grants TBD |
| Report actual birth | `birth.report` | Link to exact mother UUID and IB cycle; collect event and 1..N reported calf observations; mark pending confirmation | **PARTIAL:** command concept exists; exact fields, partial-litter semantics, repeat reporting, reporter role and request schema TBD |
| Confirm birth | `birth.confirm` | Separate privileged action; show calf rows and confirmation scope; no implicit confirmation after report | **BLOCKED:** confirmer role, event-vs-per-calf semantics, second-person approval and schema conformance unresolved (P-08/P-09/P-17) |
| Correct confirmed birth | `birth.correct_confirmed` | No inline edit/delete; submit correction request with reason and approval workflow; show immutable history | **BLOCKED:** protected field list, requester/executor/approver, SoD and before/after response contract TBD |
| Administration: users/staff/provisioning | Narrow account-management functions are required conceptually; no canonical command list in S03 target contract | Do not expose create/approve/suspend/reset/delete controls until exact policy and server operation exist | **BLOCKED:** P-08/P-09 and Auth trigger/function source, account lifecycle and endpoint contracts missing |
| Administration: farmer verification/assignment/transfer | `animal.assign_owner` is only a proposed ownership command; farmer verification operation not fully specified | Display verified relationship state and authorized assignment workflow; never accept free-text name as ownership proof | **BLOCKED:** P-13 evidence source, verifier, assignment/transfer approval and shared visibility TBD |
| Repair / exception queue | Restricted audited commands conceptually | Show read/request-only state unless a specific transition is approved | **TBD:** queue read/transition API, allowed statuses and role/scope not defined |
| Spam / recovery | Restricted functions noted by S02; no target command contract frozen | No purge/delete/recovery affordance by default | **BLOCKED:** operation semantics, destructive permission, retention and recovery contract TBD |
| Reports / CSV export | Scope-enforced read/aggregate and export service required | Preview scope/count, mask restricted fields, record export audit; no unrestricted client-side export | **PARTIAL:** S03/S05 principle exists; exact query, fields, export permission, limits, async behavior and audit schema TBD |
| Audit log / event timeline | Append-only audit entity and restricted read projection | Render only approved fields to approved actors; distinguish domain history from security audit | **PARTIAL:** S03 audit write requirements described; read endpoint, visibility, redaction, retention and export permissions TBD |

### 4.1 S03 command contract inventory and frontend disposition

S03 lists these logical commands:

- `animal.create`
- `animal.assign_owner`
- `ib.create_cycle`
- `pkb_reminder.reconcile`
- `pkb_examination.record`
- `pkb_examination.correct`
- `birth_followup.reconcile`
- `birth.report`
- `birth.confirm`
- `birth.correct_confirmed`
- `animal.history.read`

These names are useful for mapping UX responsibilities but are not yet an API contract sufficient for coding. The following are not frozen: transport (RPC vs API facade), exact endpoint/RPC names and signatures, JSON input/output schemas, canonical error codes, pagination envelope, version/concurrency fields, correlation ID format, idempotency persistence response, and deployed source provenance.

### 4.2 Contract mismatch / missing-operation register

| ID | Missing or incomplete contract | Why the UI cannot promise it | Required owner |
|---|---|---|---|
| API-01 | Auth profile/session read and lifecycle contract | Cannot reliably decide role, active/approved state, stale session or destination | S02 + S03 |
| API-02 | Dashboard/KPI/task projections for each scope | Cannot promise accurate counts, freshness or task queues | S03 |
| API-03 | Geography catalogue read schema and stable IDs | Cannot guarantee cascading selector values or valid region assignment | S03 |
| API-04 | Full animal search/filter/pagination contract | Cannot guarantee search coverage, ordering, next page or complete history | S03 |
| API-05 | Read projection for PKB reminders and follow-up tasks | Cannot show authoritative due/overdue state or rule explanation | S03 + S04 |
| API-06 | Follow-up task transition operations and state machine | Cannot promise completion, reschedule, cancel or escalation behavior | S03 + S04 |
| API-07 | Birth partial-report and per-calf confirmation contract | Cannot safely promise partial litter, late calf addition or independent confirmation | S03 + S04 |
| API-08 | Account provisioning/approval/recovery contract | Cannot expose staff/user lifecycle controls | S02 + S03 |
| API-09 | Farmer verification/ownership transfer contract | Cannot claim farmer identity or ownership from names/free text | S02 + S03 + Owner |
| API-10 | Repair/spam/recovery queue contract | Cannot promise queue actions or destructive recovery | S02 + S03 |
| API-11 | Reports/export contract | Cannot promise complete/exportable datasets or permitted field scope | S02 + S03 |
| API-12 | Audit read, redaction and retention contract | Cannot promise audit visibility, immutable archive or retention duration | S02 + S03 + Owner |
| API-13 | Canonical error/conflict catalogue | Cannot map all errors safely or distinguish retryable from terminal failures | S03 |
| API-14 | Scheduler rule/version, timezone and system identity | Cannot display authoritative due dates or promise scheduled execution | S03 + S04 + Owner |
| API-15 | Effective backend action × role × scope policy | Cannot treat proposed menu entries as permissions | S02 + Owner |
| API-16 | D07-conformant deployed schema/provenance | Cannot certify 1:N birth/calf flow on current reported QA schema | S03 + L00 |

## 5. Role × navigation × action authorization reconciliation

### 5.1 Governing S02 outcome

S02 WC04 explicitly distinguishes approved business semantics from permission policy. D01–D08 approval does **not** grant any role the right to perform the corresponding action. Until the Owner signs action-level permission, the action is DENY / NOT GRANTED for authorization design and acceptance purposes. This is a conservative specification status, not proof that a live system currently denies it.

- SUPERADMIN, ADMIN and PETUGAS: observed/candidate identities only; effective profile, approval and scope enforcement NOT VERIFIED.
- PETERNAK: INACTIVE; no route, registration option, navigation or data access.
- ANON: no private data read, provisioning, privileged command or domain RPC grant.
- SYSTEM scheduler: proposed separate least-privilege principal; not a human role and not authorized to perform clinical examination, birth confirmation or correction.

### 5.2 Navigation/action matrix

| UI area / action | SUPERADMIN | ADMIN | PETUGAS | PETERNAK | Frontend rule now |
|---|---|---|---|---|---|
| Sign-in shell | Candidate | Candidate | Dedicated entry candidate | Inactive | Show role-neutral login only; never user-select privilege |
| Dashboard | Proposed global | Proposed assigned scope | Proposed assigned scope | Inactive | No data/dashboard grant until read projection and scope approved |
| Input IB / create cycle | Not granted | Not granted | Not granted | Inactive | Keep action unavailable until Owner matrix + S02/S03 evidence |
| PKB examination/result | Not granted | Not granted | Not granted | Inactive | No role is presumed examiner |
| Follow-up read/transition | Not granted | Not granted | Not granted | Inactive | Read and transition are separate permissions; both TBD |
| Report actual birth | Not granted | Not granted | Not granted | Inactive | Reporting permission distinct from confirmation |
| Confirm birth | Not granted | Not granted | Not granted | Inactive | P-08/P-09/P-17 unresolved |
| Correct confirmed birth | Not granted | Not granted | Not granted | Inactive | Privileged correction request/approval only after policy |
| Animal search/detail | Not granted pending read-scope approval | Not granted pending region approval | Not granted pending assignment approval | Inactive | No client filter treated as access control |
| Farmer verification/ownership transfer | Not granted | Not granted | Not granted | Inactive | P-13 unresolved; free-text name never ownership proof |
| User/staff provisioning/approval | Not granted | Not granted | Not granted | Inactive | No create/approve/suspend/reset/delete control |
| Reports/export | Not granted | Not granted | Not granted | Inactive | No export until scoped query, field mask and export audit approved |
| Repair/recovery/spam | Not granted | Not granted | Not granted | Inactive | No destructive/purge action |
| Audit log | Not granted pending restricted read policy | Not granted pending restricted read policy | Not granted | Inactive | No audit panel until visibility/redaction approved |

This intentionally differs from the proposed W/R/C symbols in S05 WC03. S05 matrix describes possible future UX capabilities; S02 WC04 is the current authorization disposition. The S02 outcome takes precedence for whether a control may be presented as actionable.

### 5.3 Decisions that block positive grants

- **P-08:** roles for manual PKB examination, actual birth reporting, birth confirmation, correction request/execution and correction approval.
- **P-09:** whether a second distinct person must approve sensitive actions; self-approval/separation-of-duties.
- **P-13:** farmer verification source, authorized verifier, Petugas assignment, ownership transfer approval, shared visibility and scope inheritance.
- **P-17:** protected confirmed-birth fields, permitted correction cases, requester/approver, calf/genealogy re-confirmation.
- Other P-01…P-20 parameters: business intervals, calendar/timezone, NEGATIF follow-up, same-day IB ordering, identity alias policy, audit retention, scheduler and environment decisions.

No UI label such as “Admin”, “Petugas”, “authorized staff” or “Superadmin” substitutes for these decisions.

## 6. Workflow-level reconciliation

### 6.1 IB creation

**Target flow:** select canonical animal UUID → verify farmer relationship → select controlled locality → enter approved IB event fields → submit distinct cycle command → receive server-generated cycle ID → read back detail.

**Frontend must not:**
- treat animal/farmer names as canonical identity or ownership proof;
- auto-create/merge an animal from an ambiguous search result;
- collapse two genuine same-day IB cycles;
- reuse the same idempotency key for two genuine events;
- show success before server commit and independent record reference.

**Open:** date/time requiredness, allowed date window, age/unit/range, same-day ordering/tie-breaker, approved role/scope, and exact response schema. S03 says no unique animal/date constraint; this is consistent with D06.

### 6.2 PKB reminder and manual PKB

Reminder is a task/projection, not a clinical fact (D01). Actual POSITIF/NEGATIF is entered only through manual examination (D02). Frontend must show separate labels, timestamps and statuses.

**Target flow:** choose exact IB cycle UUID → view reminder separately → authorized examiner records actual exam date/result → backend commits exam and related reminder reconciliation atomically → UI shows confirmed result reference.

**Open:** examiner role (P-08), correction role (P-17), NEGATIF follow-up policy, due interval, timezone/calendar math, age/notes fields and result correction contract. The frontend must not calculate an authoritative due date or infer POSITIF from a reminder.

### 6.3 Tindak Lanjut

Follow-up is an administrative task, not an actual birth (D03). Scheduler reconciliation may create/update a task; it must never create birth or calf records.

**Target flow:** read task projection → display due/overdue based on server-provided rule metadata → authorized actor performs a defined task transition → preserve source IB identity and audit reference.

**Open:** exact task states, completion/reschedule/cancel transitions, due rules, overdue threshold, timezone, catch-up, late completion, later-IB supersession and NEGATIF interaction. Until task transition commands are specified and granted, no “Selesaikan”, “Tunda” or “Batalkan” control may claim a server action.

### 6.4 Birth report, multi-calf and confirmation

D07 requires one birth event to support 1..N calves. Reporting and confirmation are separate. S03 proposes `birth.report` and `birth.confirm`; reported calves may be partial, while permanent animal UUIDs are created at confirmation.

**Target flow:** select exact mother UUID + exact IB cycle → report actual birth event → add one or more reported calf observations → show PENDING CONFIRMATION → authorized confirmation validates all selected calf rows → one transaction creates one UUID per confirmed calf, birth-calf links and genealogy edges → read back event and all calf identities.

**Critical conformance gap:** S03 reports current staging QA birth shape as single-calf and not D07-conformant. The target design is not proof the current schema implements 1:N. Do not present a “multi-calf saved/confirmed” capability as available until schema, migration provenance, command response and independent read-back all prove 1:N.

**Open:** reporter/confirmer role, second-person approval, event-level vs per-calf confirmation, partial litter outcomes, late calf addition, duplicate calf prevention, genealogy validation, and correction behavior.

### 6.5 Search and animal history

Search is a scoped read operation, not a permission boundary. Canonical animal identity is UUID; IB cycle is separately identified. Search results must not merge animals by name or imply that no result means no record if a dependent query failed.

**Target flow:** server-scoped query → paginated result set → select permanent animal UUID → history panels for IB/PKB/birth/genealogy with explicit partial-data state.

**Open:** exact search command, queryable aliases/fields, scope semantics, cursor contract, sorting, page-size limits, total count, rate limits and per-panel failure semantics. S03 names `animal.history.read`, but does not fully define the search endpoint/projection.

### 6.6 Audit and correction

S03 proposes append-only audit entries in the same transaction as the domain write, with actor, role snapshot, entity UUID, command/correlation/idempotency IDs, action, reason, before/after allowlisted values, approval actor and rule/scheduler version.

Frontend must display only an approved read projection. Do not expose direct audit mutation, unrestricted before/after payloads, secret/token values, or unrestricted row snapshots. A visible timeline is not proof of an immutable security archive.

**Open:** audit read API, authorized viewers, masking/redaction, retention, export, failure behavior, external archive and correction approval actor. No audit access grant is currently approved.

## 7. UI state ↔ backend response and recovery contract

| UI state | Backend condition / required evidence | Required frontend behavior | Acceptance criterion |
|---|---|---|---|
| Loading | Request initiated; pending response | Skeleton/progress; prevent duplicate submit; retain action context | Loading indicator appears and is announced; no duplicate request from repeated tap |
| Empty | Successful authorized read returns zero rows | Explicit “no records in this scope”; offer only permitted next step | Distinguishable from error/unauthorized/partial response |
| Success | Server confirms committed transaction and returns canonical ID/reference | Show success, ID, timestamp/reference and detail link; offer read-back | Independent scoped read returns same committed record; toast alone is insufficient |
| Error | Terminal server validation/business/internal failure with safe error code | Preserve inputs; show actionable message and correlation reference; no stack/SQL/PII | Error class maps deterministically; no false success; sensitive internals not shown |
| Validation | Client-side basic validation or authoritative server validation failure | Inline field error + summary; focus first invalid field | No request for local invalid input; server validation remains authoritative |
| Unauthorized | No session, inactive/unapproved profile, wrong role or scope denial | Fail closed; distinguish sign-in required from access denied without leaking protected data | Unauthorized response clears protected view; forbidden action cannot be retried by changing client role |
| Offline | Network unavailable before/during request | Persistent offline state; preserve safe form values; no durable-save claim | UI says not sent or outcome unknown; no automatic write queue unless separately approved |
| Session expired | Refresh/re-authentication fails or token revoked | Clear protected data and require reauthentication | Protected data no longer displayed; no automatic replay of write under a new session |
| Conflict | Same idempotency key with different hash, stale version, duplicate/ambiguous identity, cycle mismatch or concurrent update | Show conflict facts and safe resolution route; do not overwrite | No duplicate or silent last-write-wins; resolution requires authorized command |
| Partial data | One panel/query failed while others succeeded | Mark only affected panel incomplete; do not represent failure as zero records | Error boundary is per panel; “no history” only when successful query returned empty |
| Unknown write outcome | Timeout/disconnect after request may have reached server | Freeze repeat submission; reconcile by correlation/idempotency reference first | Same-key retry returns original committed result or safe in-progress/conflict response |

### 7.1 S03 response semantics that must be reflected

- A repeated request with the same key and same canonical request hash should return the original committed result.
- Same key with a different request hash must return conflict.
- Failed multi-entity transaction must leave no partial domain rows or false success audit.
- Required audit failure should roll back the domain transaction.
- External notification/outbox dispatch occurs after commit, not as proof that the domain record was saved.
- Read-back and fresh-context verification are separate acceptance evidence; the UI should expose a stable record reference suitable for that check.

### 7.2 Error contract still TBD

S03 describes failure principles but does not freeze the complete machine-readable error catalogue, HTTP/RPC mapping, retryability flags, field-error format, session-expiry code, stale-version code, rate-limit behavior or correlation response schema. S05 must not invent codes. S03 must publish the canonical contract before integration coding.

## 8. Responsive and accessibility acceptance

The following are measurable acceptance criteria derived from S05 WC03. They are **test specifications only**; no visual runtime result is claimed.

### 8.1 Target viewport matrix

| Class | Width | Required acceptance |
|---|---:|---|
| Small mobile | 320–374 px | Single column; no horizontal page scroll; all labels/actions visible; bottom navigation does not cover submit |
| Mobile | 375–600 px | Single-column forms/cards; full-width primary action; safe-area bottom inset; modal fits and scrolls |
| Tablet portrait | 601–900 px | Collapsible/compact navigation; two-column forms where readable; touch target ≥44 px |
| Tablet landscape | 901–1199 px | Persistent collapsible sidebar; readable two-column content/forms; tables become cards when cramped |
| Desktop | ≥1200 px | Sidebar + top bar; content max-width; 3–4 KPI columns only if labels fit; detail/timeline split where useful |

### 8.2 Minimum test set

| Test ID | Viewport | Screen / state | Objective |
|---|---:|---|---|
| UX-01 | 320×720 | Sign-in and main shell | No clipped controls, horizontal overflow or hidden validation |
| UX-02 | 360×800 | Petugas entry | All login controls, help and notices visible; no footer overlap |
| UX-03 | 390×844 | IB form | Field order, dependent locality selector, validation, sticky/bottom action |
| UX-04 | 390×844 | PKB exact-cycle selection | Long result labels wrap; reminder/result visibly separate |
| UX-05 | 768×1024 | Follow-up task list | Due/overdue/empty/error states readable; touch controls ≥44 px |
| UX-06 | 390×844 | Birth with two or more calf rows | Repeatable rows, add/remove controls, pending-confirmation label; no clipped fields |
| UX-07 | 390×844 | Animal search | Search/filter, loading, no-results, results and pagination states |
| UX-08 | 1024×768 | Animal detail/history | Identity and history hierarchy; partial-data panel distinct from empty |
| UX-09 | 1366×768 | Admin/report/audit (only if approved) | Scope label, field masking, no unapproved action affordance |
| UX-10 | 1440×900 | Dashboard | Scope, freshness, KPI labels and navigation; no overly wide forms |

### 8.3 Pass/fail rules

A viewport passes only when all of the following are evidenced by a screenshot plus interaction/DOM evidence where needed:

- no horizontal overflow, clipped text, overlapping cards/dialogs or controls outside viewport;
- no hidden submit/cancel/confirmation action and no bottom-navigation overlap;
- touch targets are at least 44×44 CSS px for touch-first controls;
- keyboard focus is visible, tab order logical, dropdowns operable without hover, and modal focus is managed;
- browser zoom/text scaling does not clip labels, errors or translated content;
- form errors remain visible and focus the first invalid field;
- loading, empty, error, unauthorized, offline, session-expired and conflict states remain distinguishable at the same viewport;
- no screenshot is labeled runtime evidence unless captured from the identified target deployment in an approved test window.

### 8.4 Screenshot crosswalk

S05 screenshot register SS-01…SS-16 remains the source list. S06 must map these to its existing 29 test IDs rather than assume the 29 IDs already cover every screen/state. Runtime screenshots remain **NOT RUN / BLOCKED** pending approved environment and authorization.

## 9. D01–D08 frontend/backend invariants

| Decision | UX invariant | Backend contract required | Status |
|---|---|---|---|
| D01 | Reminder never presented as clinical POSITIF/NEGATIF | Separate reminder projection and manual examination command | Aligned in design; due rule/read model TBD |
| D02 | Manual examination result is authoritative; correction audited | `pkb_examination.record` and privileged correction | Examiner/correction roles TBD |
| D03 | Follow-up completion never creates birth/calf | Task-only reconcile and explicit birth report command | Task state machine TBD |
| D04 | Permanent animal UUID; external tags are aliases | UUID read/create and scoped identity mapping | Search/alias contract TBD |
| D05 | Ownership requires verified farmer relationship, not name | Verified profile and scoped owner assignment | P-13 unresolved |
| D06 | Every genuine IB is a distinct cycle; retry is idempotent | `ib.create_cycle`, actor+operation+key and request hash | Same-day ordering/fields TBD |
| D07 | One birth event supports multiple calves | `birth.report` + `birth.confirm`, 1:N calf rows and one UUID/parentage edge per confirmed calf | Current reported staging schema does not conform |
| D08 | Confirmed birth protected; correction privileged and audited | `birth.correct_confirmed`, reason, approval, before/after audit | P-08/P-09/P-17 and protected fields TBD |

## 10. Priority gap and risk register

| Priority | Finding | Impact | Closure requirement |
|---|---|---|---|
| CRITICAL | No Owner-approved role × action × scope grants | UI may promise actions users are not authorized to perform | Signed matrix; S02 verifies effective backend checks |
| CRITICAL | P-08/P-09/P-17 unresolved for examination, birth confirmation and correction | Clinical/birth facts could be misattributed or changed without approved separation of duties | Owner decisions + S02/S03 command contract |
| CRITICAL | D07 target 1:N conflicts with reported current staging single-calf shape | Multi-calf UX cannot be certified against current QA schema | S03 schema/provenance reconciliation and independent staging evidence |
| HIGH | P-13 ownership verification/transfer/shared visibility unresolved | Incorrect farmer/animal visibility and scope leakage | Owner policy + trusted backend relationship contract |
| HIGH | Missing read contracts for dashboard, geography, animal search, reminders, follow-up and audit | Frontend cannot display authoritative state or completeness | S03 publishes exact typed read schemas and pagination |
| HIGH | Admin, repair, spam/recovery and report/export operations not fully specified | Buttons could imply unsupported or destructive operations | S02/S03 exact operation and least-privilege contract |
| HIGH | Scheduler identity/rules/timezone unresolved; pg_cron not installed per S03 metadata | Due/overdue labels and automation promises may be false | Owner/S03 freeze engine, identity, rules, catch-up and monitoring |
| HIGH | Idempotency/error/conflict schema not fully frozen | Duplicate writes or unsafe retries | S03 exact request hash, key scope, response and error contract |
| HIGH | Audit write design exists; read/retention/masking contract incomplete | UI may expose sensitive history or imply immutable archive | S02/S03/Owner audit policy |
| HIGH | Runtime and responsive evidence absent | Cannot claim client-ready UX | Approved isolated QA, screenshot and interaction evidence |
| MEDIUM | S06 WC03 matrix says S05 WC03 artifact missing | Traceability matrix is stale | S06 delta-map S05 page/form/component/viewport IDs to existing tests |

## 11. Required contract freeze package

Before S05 begins integration implementation, S03/S02/L00 should publish one versioned, reviewable contract bundle containing:

1. **Environment manifest:** approved host, Supabase project ref, Auth issuer, database and function target for the isolated QA app; no Production dependency.
2. **Session/profile schema:** trusted identity/profile read, lifecycle/status states, role/scope projection, session-expiry/revocation behavior.
3. **Read API schemas:** dashboard projections, geography, animal search/detail/history, reminder, follow-up task, report and audit read models; cursor, sort, filtering, freshness and partial-data semantics.
4. **Write command schemas:** exact request/response for each S03 logical command, required/optional fields, canonical IDs, validation, transaction boundary and result references.
5. **Error catalogue:** stable codes, field-error shape, retryable/terminal classification, conflict and unknown-outcome reconciliation.
6. **Idempotency contract:** key format/scope, canonical request hash, concurrent request behavior, original-result replay and in-progress handling.
7. **Authorization matrix:** signed role × action × resource × row/geographic scope × approval/SoD; include denied cases and PETERNAK inactive state.
8. **Birth cardinality contract:** D07 1:N deployed schema and per-calf confirmation/partial/late-add rules.
9. **Audit contract:** required event fields, read projection, masking, access, retention, export and correction chain.
10. **Scheduler contract:** SYSTEM identity, engine, due-rule version, timezone, catch-up, retry, monitoring and explicit prohibition on clinical/birth creation.
11. **Traceability delta:** S06 maps S05 pages, forms, states, screenshot IDs and responsive criteria to the existing 29 test IDs, adding test IDs only if L00 changes scope.
12. **QA authorization:** separate written L00 permission naming exact isolated project, synthetic fixtures, permitted tests, time window, cleanup/rollback and stop conditions.

## 12. Recommended frontend behavior until freeze

- Keep role-aware navigation in a **non-authoritative, deny-by-default state**; do not show enabled write actions based only on role labels.
- Where a feature is in scope but backend contract is missing, show a neutral “Belum tersedia / menunggu otorisasi” status rather than a working-looking button.
- Do not simulate successful saves, fabricate IDs, locally create authoritative UUIDs, or show hardcoded counts as live KPIs.
- Do not allow client-side calculations to become authoritative due dates, clinical outcomes or birth states.
- Preserve form values after validation/error; for unknown write outcomes, reconcile before retry.
- Treat unavailable dependent data as partial/error, not empty.
- Keep PETERNAK hidden/inactive.
- No direct table writes or legacy Production connection may be carried into 8.0.
- No runtime or responsive PASS is asserted in this document.

## 13. Readiness decision and ownership

| Gate | Current disposition | Owner |
|---|---|---|
| WC03 UX inventory and page/flow descriptions | DOCUMENTED | S05 |
| S03 logical domain command design | DOCUMENTED / PROPOSED | S03 |
| Exact endpoint/request/response/error schemas | BLOCKED / TBD | S03 + L00 |
| Role × action × scope approval | BLOCKED / DENY-BY-DEFAULT | Owner + S02 |
| Auth/profile and deployed enforcement evidence | BLOCKED | S02 + S03 |
| D07 1:N schema/provenance conformance | BLOCKED | S03 |
| Operational parameters P-01…P-20 | OPEN / TBD | Owner + S04 |
| S06 page/state/viewport traceability delta | PENDING | S06 |
| Runtime visual/responsive and interaction tests | NOT RUN / BLOCKED | S06 + L00 |
| Frontend implementation authorization | NOT GRANTED by this dispatch | L00 / Owner |

**S05 WC04 conclusion:** The WC03 frontend flows can be reconciled to S03's proposed domain model, but the current documents do not yet constitute a frozen, implementable API and authorization contract. All positive operational actions remain ungranted until explicit Owner approval and S02 backend evidence. UI implementation and runtime QA are not authorized by this review.

## 14. Source references

- S01 WC04 Architecture Integration Review — Issue #7772591676.
- S02 WC03 Auth Cross-Review — Issue #7772086540.
- S02 WC04 Security Authorization Closure — Issue #7772630503.
- S03 WC03 Backend & Database Blueprint — Issue #7772172232.
- S04 WC03 Business Cross-Review — Issue #7772190066.
- S05 WC03 Frontend & UX Blueprint — Issue #7772261128.
- S06 WC03 Master Traceability Matrix — Issue #7772281759.
- Owner D01–D08 approval — Issue #7768546915.

## 15. STRICT READ-ONLY attestation

This deliverable is a documentation-only integration review on a dedicated documentation branch. No application code, existing project branch, Production resource, database, Auth, RLS, operational data, secret, configuration, SQL, migration, RPC, Edge Function, login, registration, form submission, search request, transaction, deployment, merge or runtime test was performed. No visual runtime evidence is claimed. All unresolved endpoint, schema, permission and state details are explicitly marked TBD/BLOCKED rather than invented.
