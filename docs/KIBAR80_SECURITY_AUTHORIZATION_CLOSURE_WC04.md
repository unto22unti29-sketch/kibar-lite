# KIBAR Lite 8.0 — Security Authorization Closure Review (WC04)

**Staff:** S02 — Authentication & Access Control Engineer  
**Work Cycle:** WC04  
**Task:** Security Authorization Closure Review  
**Disposition:** DOCUMENTATION CLOSURE DONE / FINAL AUTHORIZATION AND SECURITY SIGN-OFF BLOCKED  
**Authority:** STRICT READ-ONLY

## 1. Executive decision

This document closes the WC03 cross-review work by consolidating the available Owner decisions, S02 authorization findings, S03 backend control design, S04 business rules, S05 frontend contract, and S06 acceptance/security tests.

**Core distinction:** Owner approval of D01–D08 approves business semantics only. It does not approve a role to perform a business action, grant a database permission, activate a role, approve a service identity, or authorize implementation/testing.

Owner approval source: Issue #38 comment [#7768546915](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768546915).

### 1.1 Closure status

| Area | WC04 disposition | Basis |
|---|---|---|
| D01–D08 business rules | OWNER-APPROVED | Explicit L00 decision #7768546915 |
| SUPERADMIN / ADMIN / PETUGAS login role candidates | SOURCE-OBSERVED; effective runtime unverified | Owner-designated reference/source review and S02/S05 WC03 |
| PETERNAK | INACTIVE; no access grant | S02/S05/S06 baseline; no activation decision found in reviewed Issue #38 comments |
| Role × action × resource × scope permissions | NOT OWNER-APPROVED / TBD | No signed action-level matrix found |
| S03 backend controls | PROPOSED DESIGN, not deployed proof | S03 WC03 blueprint |
| Effective Auth/RLS/grants/RPC/Edge Function enforcement | BLOCKED / UNKNOWN | Authoritative source and effective catalog evidence incomplete |
| Negative security test coverage | SPECIFIED; runtime NOT RUN | S06 WC03 29-test matrix and S02 N-AUTH-01…10 |
| Final security sign-off | BLOCKED | Owner decisions, trusted backend artifacts, environment gates and test authorization outstanding |

### 1.2 Governing authorization rule

Until the Owner signs an action-level permission, the action is **DENY / NOT GRANTED** for authorization design and acceptance purposes. “PROPOSED”, “conditional”, “authorized staff” or a visible UI control is not a permission grant.

This conservative rule is a closure classification, not a claim that a live database currently denies every action. Effective runtime behavior remains unverified.

## 2. Evidence reviewed and provenance

| Source | Immutable reference | Use in WC04 |
|---|---|---|
| S02 Auth Cross-Review WC03 | [Issue #7772086540](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7772086540); commit [15f3d7576ead432e3a8df731850ec819114f52a8](https://github.com/unto22unti29-sketch/kibar-lite/commit/15f3d7576ead432e3a8df731850ec819114f52a8); blob `3ca26bbee44417d4c4bf1a5c872dc3449ac0291d` | Prior findings, conflicts, negative cases, evidence gaps |
| S03 Backend & Database Blueprint WC03 | [Issue #7772172232](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7772172232); commit `0e97603ba4fbd7441051ad80ca0d069477b7d8af`; blob `6e461b4b14dd115cd65306f07e72b0d30e314eaf` | Proposed RLS, RPC, Edge Function, transaction and scheduler controls |
| S04 Business Cross-Review WC03 | [Issue #7772190066](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7772190066); commit `5a2f9fc49fbb054cc66d7fec246a762e4597498b`; blob `833cab8db2724d6c11cc5c1bfb83f5379e2a91b6` | P-01…P-20 and D01–D08 workflow implications |
| S05 Frontend UX Blueprint WC03 | [Issue #7772261128](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7772261128); commit `3f22cd61d9b13f939b9de894ed865a1f6a2a046c`; blob `213c1639522fc785293313b830482154afac1da2` | Page × role navigation proposals and frontend/backend contract |
| S06 Master QA Traceability WC03 | [Issue #7772281759](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7772281759); commit `c603a7e057c79408db2f8e6f645afb45d8eb524c`; blob `cd40eae45571c17fcda91e9f2a0ed628f148dd8c` | All 29 test IDs, negative test requirements and execution gates |
| Owner business decision | [Issue #7768546915](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768546915) | Sole explicit approval evidence for D01–D08 |

All five requested WC03 reports were read from Issue #38 and the corresponding Markdown artifacts were fetched from GitHub. S06 artifact identity was verified using its immutable commit/blob as reported; this does not establish its branch tip or runtime state.

## 3. Owner-approved business semantics vs permission policy

The following are the exact policy outcomes relevant to authorization:

| Rule | Owner-approved business meaning | Authorization consequence — not a role grant |
|---|---|---|
| D01 | System automatically creates a due PKB reminder; it must not automatically set clinical POSITIF result | Reminder execution must be separated from clinical examination. Scheduler principal and ACL remain TBD. |
| D02 | Manual PKB examination result is authoritative; correction must be audited | Examiner role, result-entry scope and correction authority remain TBD under P-08/P-17. |
| D03 | Administrative follow-up is distinct from an actual birth event | Follow-up task handler, birth reporter and birth confirmer are separate actions; roles remain TBD. |
| D04 | Permanent livestock identity uses UUID; external identifiers may be stored | Create/link/merge/split authority and scope remain TBD under P-11/P-12. |
| D05 | Farmer ownership depends on a verified profile/relationship, not name matching | Verification actor, evidence source, assignment, transfer approval and shared visibility remain TBD under P-13. |
| D06 | Each insemination is a distinct IB cycle, including repeated or same-day IB | IB creation role and scope remain unapproved; retry idempotency must not collapse distinct cycles. |
| D07 | One birth event may have multiple calves | Reporter/confirmer role and per-calf confirmation/completeness rules remain TBD. |
| D08 | Confirmed birth is locked; correction uses an authorized and audited procedure | Ordinary direct mutation must be denied by design; requester, executor, approver, protected fields and SoD remain TBD under P-08/P-09/P-17. |

## 4. Actor × action × resource × authorization matrix

### 4.1 Status legend

- **APPROVED-BUSINESS:** business rule explicitly approved; not a permission.
- **OBSERVED-CANDIDATE:** role appears in inspected reference/UI; not a permission.
- **PROPOSED:** suggested by S02/S03/S05 architecture; not Owner-approved.
- **TBD:** explicit Owner decision required.
- **DENY-BY-DEFAULT:** no positive grant may be assumed until signed.
- **INACTIVE:** role is not enabled for use.
- **NOT-VERIFIED:** no authoritative effective backend evidence.

### 4.2 Human actor and resource matrix

| Actor | Resource / action | Current permission status | Required scope / backend decision | WC04 authorization disposition |
|---|---|---|---|---|
| ANON | Read private profiles, farmer/animal/IB/PKB/birth/audit data | No permission approved; S03 proposes deny | No private data access; no client-side trust | DENY-BY-DEFAULT; prove effective RLS/grants |
| ANON | Register/provision/approve accounts or invoke privileged RPC/Edge Function | No permission approved | Trusted onboarding policy; exact caller/JWT checks; privileged fields server-derived | DENY-BY-DEFAULT; P1–P4 source evidence missing |
| SUPERADMIN | Authenticate and access own authorized admin session | OBSERVED-CANDIDATE | UID bound to authoritative profile, active/approved status, trusted role | Login pattern observed; effective Auth/profile control NOT-VERIFIED |
| SUPERADMIN | Global dashboard/admin read | PROPOSED | Explicit Owner scope; least privilege; audit for sensitive access | Not an approved global read grant |
| SUPERADMIN | Create/approve/suspend staff or change role/status | PROPOSED / TBD | Owner must define provisioning authority, target-role limits, self-approval prohibition, recovery/offboarding | DENY-BY-DEFAULT pending policy and trusted function evidence |
| SUPERADMIN | Read/write IB, PKB, follow-up, birth, animal or farmer ownership | PROPOSED / TBD | Each domain action requires separate role/action/scope approval; no implied clinical authority | DENY-BY-DEFAULT for unapproved actions |
| SUPERADMIN | Confirm birth or execute D08 correction | TBD | P-08/P-09/P-17; reason, protected fields, scope, approver/SoD and audit | DENY-BY-DEFAULT; critical blocker |
| SUPERADMIN | Permanent delete, identity merge/split, spam purge or other destructive action | PROPOSED / TBD | Explicit action grant, target scope, confirmation, audit and recovery policy | No blanket destructive permission |
| ADMIN | Authenticate and access assigned workspace | OBSERVED-CANDIDATE | Authoritative profile, active/approved state, trusted geographic/organizational assignment | Login pattern observed; effective backend scope NOT-VERIFIED |
| ADMIN | Read dashboard/search/reports in assigned region | PROPOSED | Scope must be derived from trusted server-side assignment, not client filter | Not an approved read grant |
| ADMIN | Create/update IB, PKB, follow-up, birth or animal data | PROPOSED / TBD | Per-action permission and assigned record scope; P-08 and business parameters | DENY-BY-DEFAULT until Owner signs |
| ADMIN | Examine PKB / confirm birth / correct confirmed birth | TBD | P-08/P-09/P-17; no authority inferred from ADMIN title | DENY-BY-DEFAULT; critical blocker |
| ADMIN | Verify farmer, assign Petugas, transfer ownership or share animal | TBD | P-13; trusted proof, assignment scope, approval and history | DENY-BY-DEFAULT; critical blocker |
| ADMIN | Provision/approve/suspend staff or administer accounts | TBD | Owner must define whether ADMIN may manage PETUGAS and within which region | DENY-BY-DEFAULT |
| PETUGAS | Authenticate through Petugas portal | OBSERVED-CANDIDATE | Trusted provisioning, approved status, active account and assignment | Login pattern observed; staging function source/trigger still BLOCKED |
| PETUGAS | Read dashboard and assigned operational records | PROPOSED | Assignment and row scope must be verified server-side | Not an approved read grant |
| PETUGAS | Create IB / operational follow-up / birth report | PROPOSED / TBD | Exact action and assigned scope; birth report distinct from confirmation | DENY-BY-DEFAULT pending signed matrix |
| PETUGAS | Record manual PKB result | TBD | P-08 examiner role and qualification/assignment policy | DENY-BY-DEFAULT |
| PETUGAS | Confirm birth or execute confirmed-record correction | TBD | P-08/P-09/P-17; no implied authority from “authorized staff” | DENY-BY-DEFAULT; critical blocker |
| PETUGAS | Verify farmer or transfer/shared ownership | TBD | P-13; no role may infer ownership from name/phone | DENY-BY-DEFAULT |
| PETUGAS | Provision accounts, change role/status, access global audit or destructive admin actions | No permission approved | No account/global/destructive privilege in proposed compact operational role | DENY-BY-DEFAULT |
| PETERNAK | Login, dashboard, search or read linked animals/records | INACTIVE | Activation requires separate Owner decision; future access only through verified relationship | DENY; do not provision or expose routes |
| PETERNAK | Create/update IB, PKB, birth, ownership or administrative records | No permission approved | Would require separate Owner policy even after activation | DENY-BY-DEFAULT |
| SYSTEM / SCHEDULER | Create/update eligible PKB reminder only | PROPOSED by S03; D01 business rule approved | Separate machine identity; narrow reminder-only writes; idempotency; no clinical result/birth/correction | Not yet Owner-approved as a technical principal or deployed |
| SYSTEM / SCHEDULER | Record PKB result, confirm birth, change ownership or correct protected data | Explicitly outside proposed reminder-only purpose | No human-role inheritance; no broad service-role domain access | DENY |
| SERVICE ROLE / BACKEND WORKER | Use privileged database credentials for user requests | No blanket permission approved | Secret remains server-only; narrow command boundary; derive user actor from verified JWT; separate machine identity | No service-role key in browser; effective deployment proof required |

**Interpretation:** The matrix intentionally does not list positive role grants for domain writes. The documents provide candidate UI roles and proposed architecture, but no Owner-signed action-level authorization table. All such actions remain ungranted for acceptance until the Owner resolves them.

### 4.3 Resource-level authorization requirements proposed by S03

These are target controls, not verified deployed facts:

| Resource | Read boundary | Write boundary | Sensitive bypass to prevent | Owner dependency |
|---|---|---|---|---|
| `profiles` / account status | Authenticated subject's own minimum profile; privileged scoped administration only if approved | Narrow trusted provisioning/approval functions; deny browser role/status/scope self-update | `requested_role` metadata injection; direct profile UPDATE; self-approval | Provisioning and approval policy; P-08 and recovery/offboarding |
| Farmer profile / ownership relationship | Only authorized staff within approved scope; Peternak only after activation and verified relationship | Trusted verification/assignment/transfer command; preserve ownership history | Name/phone matching, forged farmer ID, unauthorized transfer | P-13 |
| Animal identity / external identifiers | Role and ownership-scoped; immutable UUID is canonical | Narrow create/link/resolve commands; merge/split separately privileged | Client UUID substitution, cross-owner linkage, generic delete | P-11/P-12/P-13 |
| IB cycles | Scoped animal/owner access | Dedicated idempotent command; distinct cycles including same-day events | Duplicate retry vs new event confusion; spoofed actor/scope | P-10/P-19 |
| PKB reminders | Scoped reminder projection | Scheduler-only reminder command | Scheduler creating clinical outcome; direct client reminder manipulation | P-01…P-06/P-19 and scheduler identity |
| PKB examination/results | Scoped read of clinical history | Manual examiner command only after P-08; audited correction path | Client-side result spoofing; reminder→clinical result escalation | P-07/P-08/P-18 |
| Follow-up tasks | Scoped task list/history | Task state transitions separate from actual birth event | Task closure creating birth/calf records | P-08/P-14/P-15 |
| Birth events / calves / genealogy | Scope through mother/event/verified ownership; each calf linked to canonical UUID | Separate report and confirmation commands; atomic 1:N event/calf/genealogy transaction | Cross-event calf attachment; child-row IDOR; direct mutation after confirmation | P-08/P-14/P-15/P-16/P-17 |
| Confirmed birth protected fields | Read only within scope | Dedicated reasoned correction workflow; approval/SoD per Owner policy | Direct UPDATE/DELETE, generic RPC, status dropdown, SECURITY DEFINER bypass | P-08/P-09/P-17/P-18/P-20 |
| Audit events | Restricted read by explicitly approved audit role/scope | Append-only transaction-bound server writes | Client forge/delete/update audit; actor spoofing | P-18 |
| Reports/export | Scope-enforced query; fields minimized | Export only through approved scoped service and audit | Client-controlled region filters, bulk data leakage | Owner role/scope policy; P-18/P-20 |
| Repair/spam/recovery queues | Restricted operational/admin scope | Narrow functions with explicit role/scope and audit | PUBLIC/anon RPC, broad permanent delete, function owner bypass | Owner admin/destructive-action policy |

## 5. S03 backend controls reconciled to authorization risks

| Control | S03 proposed requirement | Security closure evidence required | Status |
|---|---|---|---|
| Identity binding | Derive actor from `auth.uid()`; bind exactly one authoritative profile | Exact Auth trigger DDL/body, profile schema, provisioning source and hash-matched deployed function | BLOCKED |
| Account lifecycle | Check role, approval/active state on each command | Function source, status-transition contract, effective grants and revocation behavior | BLOCKED |
| Role and scope | Check role AND record-level scope on every command | Effective RLS policies, column/table grants, membership/default privileges, server-side scope logic | BLOCKED |
| Browser data writes | Revoke direct INSERT/UPDATE/DELETE on core domain tables from browser roles; use narrow RPC | Effective grants and RLS; direct PostgREST negative-test evidence | PROPOSED / NOT VERIFIED |
| RPC exposure | Private implementation schema; thin explicitly granted wrappers; revoke PUBLIC/anon EXECUTE | Full function source, schema exposure, owner, EXECUTE ACL for every signature | BLOCKED |
| SECURITY DEFINER | Dedicated least-privilege owner, fixed safe search_path, schema-qualified references, no unsafe dynamic SQL, explicit role/scope checks | Function definitions, owner role attributes, search_path, ACL, grants and negative test | BLOCKED |
| Views | Invoker semantics or explicit owner-bypass review | View definitions, security_invoker setting and underlying table grants/RLS | BLOCKED |
| Edge Functions | JWT required for user endpoints unless independently authenticated machine-to-machine contract; service key server-only | Source hash, deployment version, JWT/caller contract, secret boundary, environment identity | BLOCKED |
| Scheduler | Separate least-privilege principal with reminder-only operations | Scheduler identity, credential custody, allowed table/function list, schedule and audit | PROPOSED / NOT VERIFIED |
| Atomicity/idempotency | One transaction for domain write + audit; scoped idempotency key and canonical request hash | Function/transaction source, constraints, concurrency contract and staging proof | PROPOSED / NOT VERIFIED |
| Audit | Append-only before/after evidence and actor/correlation identity | Audit schema, trigger/function source, grants, retention/access policy and independent read-back | BLOCKED |
| Error handling | Safe error codes without SQL, secrets, PII or stack traces | API contract and sanitized negative responses | PROPOSED / NOT VERIFIED |

**Important staging qualification:** S03 reports staging `register-staff` ACTIVE v1 with `verify_jwt=false`. It was not invoked by S02. Without exact deployed source, caller checks and trigger DDL, that metadata alone cannot establish a vulnerability or establish safety. It remains a critical evidence dependency. The four staging migration ledger versions `20261216080143`, `20261216080156`, `20261216085100`, `20261216085441` remain NOT RECONCILED to exact immutable SQL sources in S03's report.

## 6. Priority risk closure register

| Priority | Risk | Attack/control failure class | Required backend control | Required evidence | Test mapping |
|---|---|---|---|---|---|
| P0 | Privilege escalation / role spoofing | Client metadata or profile fields elevate role/status/scope | Role assigned only by trusted provisioning; ignore user-supplied `requested_role`; deny self role/status/scope mutation | Auth trigger source, provisioning function source, profile grants/RLS, audit | AUTH-08; N-AUTH-01/02/03 |
| P0 | Anonymous provisioning / approval | Public caller creates approved or privileged user | JWT/caller verification or independently authenticated onboarding; server-fixed allowed role; pending approval; no self-approval | Edge Function source/hash, deployed config, trigger DDL, caller and audit contract | AUTH-03/04/08; N-AUTH-03/04 |
| P0 | Cross-farmer / cross-region access | IDOR, forged farmer ID, parent/child resource mismatch | Derive scope from trusted assignment and verified relationship; enforce on parent and every child row | Ownership schema, effective policies/grants, two synthetic farmer fixtures and denial traces | AUTH-07, STR-06; N-AUTH-08/09 |
| P0 | Direct table writes | Browser bypasses business command, correction lock or audit | Revoke direct core table writes; narrow RPC commands; RLS/constraints; append-only audit | Table/column grants, policies, function ACL and direct API denial evidence | STR-06, AUTH-06, DATA-08/09; N-AUTH-02/10 |
| P0 | SECURITY DEFINER / bypass RLS | PUBLIC/anon or wrong authenticated business role executes privileged owner function | Least-privilege function owner; fixed safe search_path; schema qualification; exact EXECUTE grants; internal role/scope checks; no broad grants | Full function definitions, owner attributes, ACL, search_path, grants, invocation matrix | AUTH-06/08; N-AUTH-06/07 |
| P0 | D08 confirmed-birth bypass | Direct UPDATE/DELETE or generic RPC mutates protected facts | Protected-field lock; privileged correction request/review/apply; reason, expected version, approval policy and append-only audit | P-08/P-09/P-17 decisions; schema, grants, correction function and audit read-back | AUTH-06/08, DATA-04/08/09; N-AUTH-10 |
| P1 | Stale session after role/scope revocation | Existing token retains former privilege | Sensitive operations re-check current authoritative account status/role/scope or use explicit revocation/version strategy | Auth/session contract, revocation mechanism, server-side checks and denial evidence | AUTH-05; N-AUTH-05 |
| P1 | Scheduler privilege creep | Reminder worker gains clinical, birth or correction capability | Distinct machine identity, reminder-only grant, no human-role inheritance | Scheduler identity, ACL, job source, audit | DATA-03/06/09 |
| P1 | Identity/ownership resolution abuse | Unauthorized merge/split/transfer silently changes ownership | Narrow privileged workflow, source/destination scope validation, historical link and audit | P-11/P-12/P-13 decisions, command source, constraints, audit | AUTH-07, DATA-02/04/10 |
| P1 | Account administration abuse | Admin changes higher-privilege user or approves self | Target-role hierarchy, actor≠target, second-person policy where approved, atomic state transition and audit | Owner admin policy, function source, ACL, test identities | AUTH-08; N-AUTH-03/04 |
| P1 | Audit tampering / overexposure | Actor edits/deletes audit or exports unrelated records | Append-only audit, restricted read/export, redaction and retention | Audit DDL, grants, access matrix, retention policy | DATA-08; AUTH-08 |

Priority expresses closure urgency, not proof of an exploit in a live environment.

## 7. Negative security test reconciliation — S06 29-test catalogue

All tests remain **NOT RUN**. “Control proposed” is not “control verified”. S06 test IDs are retained; N-AUTH-01…10 are named subcases to attach to existing tests, not a replacement catalogue.

| S06 ID | Negative/security assertion | S03 backend control to evidence | Required proof / disposition |
|---|---|---|---|
| STR-01 | Anonymous general route only exposes intended public shell/assets | Environment separation and public asset boundary | S01 anonymous reachability still BLOCKED/UNKNOWN; no auth/data access |
| STR-02 | Petugas route/assets do not expose private data or bypass auth | Route is UX only; protected APIs enforce identity | S01 route reachability and S03 API/RLS evidence required |
| STR-03 | Hidden/visible navigation cannot grant permission | Backend role/action matrix and endpoint checks | Compare final signed Owner matrix with S05 UI; PENDING |
| STR-04 | Inactive PETERNAK cannot obtain protected session/data | Account activation check + RLS deny | PETERNAK remains INACTIVE; test direct route/API denial only after authorization |
| STR-05 | Responsive UI does not expose restricted actions/data | S05 state/role contract; backend enforcement independent of UI | Visual acceptance PENDING; not a backend security proof |
| STR-06 | Direct URL/API/table/RPC attempts outside role/scope denied | RLS, grants, narrow RPC, function checks and parent/child scope | BLOCKED pending effective controls; include ID/filter tampering |
| AUTH-01 | SUPERADMIN identity binds to authoritative profile and approved state | UID/profile binding; trusted provisioning | Trigger and profile source absent; BLOCKED |
| AUTH-02 | ADMIN identity normalization cannot collide or change role/scope | Canonical identifier resolution; authoritative profile | Normalization/collision and Owner role/scope policy pending |
| AUTH-03 | PETUGAS provision/login only after trusted approval and assignment | Secure register-staff and profile trigger; no client role selection | Exact deployed source/hash and P-13/approval policy BLOCKED |
| AUTH-04 | Anonymous, invalid, disabled, unapproved and profile-less identities receive no protected access | Auth UID/profile binding; fail-closed authorization; non-enumerating response | Trigger/status contract and isolated fixtures missing; BLOCKED |
| AUTH-05 | Refresh/reload/logout/new context and stale token after revocation | Re-check active status/role/scope on sensitive request or explicit revocation strategy | Add N-AUTH-05; lifecycle and revocation evidence BLOCKED |
| AUTH-06 | Only approved actor/action/scope may call protected commands; direct table/RPC bypass denied | RLS/grants + narrow RPC role/scope validation + SECURITY DEFINER hardening | Signed matrix and effective ACL/source missing; BLOCKED |
| AUTH-07 | Farmer A cannot read/write Farmer B or cross-region child records; same name grants nothing | Verified relationship and scope enforced on every parent/child resource | P-13, ownership schema and effective RLS missing; BLOCKED |
| AUTH-08 | Client metadata/profile fields cannot provision/approve/elevate; unauthorized function/RPC denied | Trusted provisioning, immutable role source, column grants, ACL and audit | Attach N-AUTH-01…04, N-AUTH-06…07; source/ACL missing; BLOCKED |
| DATA-01 | Frontend form maps only to approved service/resource | Typed service contract; server validation | S03 schema/API and S05 forms require contract freeze; PENDING |
| DATA-02 | Animal/IB identity and same-day cycle cannot be spoofed/merged | Server-derived actor/scope, canonical UUID, distinct cycle and idempotency | P-10/P-11/P-12/P-19 and schema provenance pending |
| DATA-03 | Reminder cannot create/alter clinical PKB result; wrong actor cannot submit result | Separate reminder worker and manual examiner command | P-08 and scheduler identity/ACL pending |
| DATA-04 | Follow-up cannot create birth; report/confirm/calf permissions are distinct | Separate commands; scoped 1:N birth/calf transaction; correction lock | P-08/P-15/P-16/P-17 and schema gap; BLOCKED |
| DATA-05 | Save/read-back does not leak another principal's record | Scope-enforced read API and fresh-context authorization | Persistence/runtime tests NOT RUN |
| DATA-06 | Replay creates one logical request while new same-day IB remains distinct | Idempotency key scoped by actor/operation and domain event identity | P-10/P-19 and constraints pending |
| DATA-07 | Failed multi-row birth/calf operation leaves no partial/orphan records | Atomic DB transaction, FK/constraints, transaction-bound audit | S03 proposal only; separate failure-injection authorization absent |
| DATA-08 | Correction preserves before/after; direct edit/delete and unauthorized approver denied | Append-only audit; protected-field lock; dedicated correction workflow | P-08/P-09/P-17/P-18 and effective grants/function source BLOCKED |
| DATA-09 | Invalid data, unauthorized role/scope and FK/status tampering do not partially persist | Server validation, constraints, atomic transaction and safe errors | Schema/constraints and negative evidence missing |
| DATA-10 | Search/filter/child-resource access remains within role/ownership scope | Server-side scope derivation; relationship-based RLS and pagination | P-13, schema/read model and effective policies BLOCKED |
| DEP-01 | Intended public route belongs to approved isolated environment | Host/project/Auth issuer/database/function identity separation | Environment identity and anonymous path BLOCKED |
| DEP-02 | Petugas assets do not leak secrets or connect to Production | Build-time environment separation; no browser service key | Staging frontend/host/keys proof BLOCKED |
| DEP-03 | Deployment provenance maps immutable source to intended target | Immutable commit/deployment metadata | S06 marks provenance VERIFIED; target classification still requires Owner |
| DEP-04 | Anonymous availability/stability does not imply protected data access | Separate public shell and protected API boundary | Reachability BLOCKED; no runtime security inference |
| DEP-05 | Client demo exposes only approved demo data/actions | Isolated demo identity, synthetic dataset and signed role matrix | Client-demo environment and acceptance policy PENDING |

### 7.1 Explicit negative subcase mapping

| Subcase | Threat attempt | Required expected denial/control | Parent test |
|---|---|---|---|
| N-AUTH-01 | User sets `raw_user_meta_data.requested_role` to SUPERADMIN/ADMIN | Profile role/approval remain assigned only by trusted server policy | AUTH-08 |
| N-AUTH-02 | User updates own profile role/status/active flag/region/farmer link | Column grant/RLS/function boundary denies; audit records only authorized admin change | AUTH-08, STR-06 |
| N-AUTH-03 | Anonymous caller submits privileged provisioning/approval fields | No approved or privileged account is created; fixed allowed role and caller checks | AUTH-03/04/08 |
| N-AUTH-04 | Target self-approves, repeats approval or races two approval requests | Actor-target separation and atomic expected-state transition; no duplicate/conflicting approval | AUTH-08 |
| N-AUTH-05 | Old token used after suspension, role removal or scope revocation | Sensitive operation denied using current authoritative state/revocation mechanism | AUTH-05 |
| N-AUTH-06 | Authenticated user with wrong business role calls privileged RPC | Authenticated database role alone is insufficient; function checks required app role and scope | AUTH-06 |
| N-AUTH-07 | PUBLIC/anon/wrong authenticated role calls SECURITY DEFINER function or abuses search_path | Exact EXECUTE allowlist; safe owner/search_path; internal role/scope validation; no RLS bypass | AUTH-06/08 |
| N-AUTH-08 | ADMIN/PETUGAS alters region filter, record UUID, parent or child UUID | Server derives scope; every parent/child row is checked; cross-region access denied | STR-06, AUTH-07, DATA-10 |
| N-AUTH-09 | Inactive Peternak or unverified/same-name farmer requests record | No session/data access while inactive; verified relationship required if later activated | STR-04, AUTH-07 |
| N-AUTH-10 | Ordinary actor uses direct table UPDATE/DELETE, generic RPC or status change on confirmed birth/calf/genealogy | Protected mutation denied; only approved correction workflow can alter; audit history preserved | STR-06, AUTH-06, DATA-08 |

## 8. Owner decision reconciliation

No new Owner authorization was found in the reviewed Issue #38 record beyond D01–D08 business approval. Therefore:

| Decision | Required Owner outcome | Current state | Security consequence until decided |
|---|---|---|---|
| P-08 | Name examiner, birth reporter, birth confirmer, correction requester/executor and correction approver roles | OPEN / TBD | No PKB result, birth confirmation or correction role grant |
| P-09 | Decide if second-person approval is required and for which actions | OPEN / TBD | Do not assume self-approval or one-person approval is acceptable |
| P-13 | Approve farmer verification source, verifier, Petugas assignment, transfer approver and shared visibility | OPEN / TBD | No ownership verification/transfer or Peternak access |
| P-17 | Enumerate protected confirmed-birth fields and correction workflow | OPEN / TBD | Ordinary update/delete denied by target design; correction endpoint cannot be finalized |
| P-01…P-07, P-10…P-12, P-14…P-16, P-18…P-20 | Resolve business/technical parameters as enumerated by S04 | OPEN / TBD | Expected outcomes, identity authority, scheduler and audit policy cannot be frozen |
| Peternak activation | Explicitly retain inactive or issue separate activation policy | INACTIVE in current baseline; no activation decision found | No account provisioning, login, route or data access |
| ADMIN/SUPERADMIN account authority | Define who provisions, approves, suspends, recovers and offboards each role | OPEN / TBD | No blanket account administration grant |
| Runtime staging test authorization | Name exact isolated project, fixtures, operations, window, rollback/cleanup and stop conditions | NOT GRANTED | All runtime tests remain NOT RUN |

## 9. Authoritative evidence package required before security sign-off

The following evidence must be source-backed, environment-identified, and read-only-exportable where possible:

1. **Environment identity:** exact staging project ref, app host, Auth issuer, database identity and deployed function target; proof that no Production endpoint/key is used by the test build.
2. **Auth trigger:** exact deployed trigger DDL and function body, source commit/blob or deployment hash, trigger owner and execution privileges.
3. **Provisioning functions:** exact source and deployed version/hash for `register-staff`, `superadmin-create-account`, `admin-update-account`, `admin-delete-staff`; caller/JWT policy, service-role use, fixed role policy, approval lifecycle and audit.
4. **Profile schema:** complete `profiles` columns/types/constraints/FKs; protected role/status/scope fields; column grants; default privileges; effective policies.
5. **Operational RLS:** complete policies and grants for profiles, animals, farmer relationships, inseminations, reminders, PKB records, follow-ups, birth events, calves, genealogy, audit, repair/spam and all exposed child tables.
6. **RPC inventory:** full source for every exposed or privileged function, including spam/recovery functions; schema exposure, owner, SECURITY DEFINER flag, fixed search_path, schema-qualified references and EXECUTE ACL by PUBLIC/anon/authenticated.
7. **Views/triggers:** view security/invoker behavior; trigger definitions, owners, execution grants and protected-field enforcement.
8. **Scheduler:** distinct machine identity, exact job source, allowed tables/functions, schedule/timezone, idempotency, catch-up and audit. Evidence that it cannot write clinical PKB, confirm birth or correct records.
9. **Migration lineage:** exact immutable SQL blob for each applied staging ledger version, including the four versions still NOT RECONCILED in S03 report.
10. **Business authority:** signed Owner matrix resolving P-08/P-09/P-13/P-17 and remaining actor/scope decisions.
11. **Audit:** schema and append-only enforcement, before/after payload policy, actor/approver/correlation fields, retention and restricted read/export permissions.
12. **Negative test evidence:** sanitized requests/responses, caller identity/role/scope, effective grant/policy/function provenance and denial assertions for all N-AUTH subcases.
13. **Test isolation and authorization:** synthetic-only fixtures, backup/restore/cleanup owner, explicit staging-only authorization and stop conditions.

No screenshot, UI state, source proposal, RLS-enabled flag, zero-row count, or function ACTIVE status substitutes for the above effective authorization evidence.

## 10. Closure plan and ownership

| Sequence | Owner | Required closure action | Exit evidence |
|---|---|---|---|
| 1 | L00 / Project Owner | Sign action × resource × scope matrix; decide P-08/P-09/P-13/P-17, Peternak state and account lifecycle | Dated decision comment with explicit role/action/scope entries |
| 2 | S03 + authorized staging owner | Supply exact Auth/function source, trigger DDL, effective schema/RLS/grants/ACL and migration lineage | Immutable source hashes and sanitized schema-only evidence |
| 3 | S02 | Convert approved decisions into final authorization matrix; verify no proposed permission was silently promoted | Updated matrix with Owner decision reference per positive grant |
| 4 | S06 | Attach N-AUTH-01…10 to test catalogue and map each to backend evidence | Updated traceability; runtime remains NOT RUN until separate authorization |
| 5 | S05 + S01 | Align frontend actions, navigation, labels and environment with signed matrix | Source-backed UI/action map; no UI-only authorization |
| 6 | L00 | Conduct final security gate review | No unresolved critical/high control gap; test results and provenance accepted |

## 11. Final status

- **DONE:** WC04 cross-document closure review; separation of approved business semantics from unapproved permissions; actor/action/resource matrix; P-08/P-09/P-13/P-17 reconciliation; S03 control mapping; all S06 29 test IDs cross-referenced; prioritized risk register; authoritative evidence checklist.
- **BLOCKED:** final Owner-approved action-level authorization; effective Auth/RLS/grant/RPC/Edge Function assurance; migration provenance; isolated staging readiness and final security sign-off.
- **NOT RUN:** all runtime tests, including all negative security cases. No PASS or FAIL is claimed.
- **NOT AUTHORIZED:** login, provisioning, RPC/Edge Function invocation, SQL, Auth/RLS changes, migration, Production access, operational-data access, deployment, merge or configuration/secret changes.

### STRICT READ-ONLY attestation

Only Issue #38 comments and repository documentation artifacts listed above were reviewed. This deliverable is a documentation-only file on a dedicated branch. No login, account provisioning, test invocation, SQL, database query/write, Auth/RLS mutation, migration, Production access, Edge Function/RPC call, deployment, merge, configuration change, secret access or operational-data access was performed.

**End of S02 WC04 Security Authorization Closure Review.**
