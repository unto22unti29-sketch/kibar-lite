# KIBAR Lite 8.0 — Authentication Cross-Review (WC03)

**Staff:** S02 — Authentication & Access Control Engineer  
**Review target:** S04 Business Rules & Operational Workflow Blueprint; S06 Master QA & Acceptance Blueprint  
**Disposition:** CROSS-REVIEW COMPLETE / SECURITY SIGN-OFF BLOCKED  
**Authority:** STRICT READ-ONLY. Documentation and analysis only. No login, provisioning, SQL, Auth/RLS mutation, migration, Production access, Edge Function/RPC invocation, test execution, or deployment.

---

## 1. Executive result

S04 and S06 are broadly aligned with S02's security principles: frontend visibility is not authorization; role and ownership must be enforced at backend boundaries; protected corrections require privileged, audited handling; and runtime testing remains gated.

The principal gap is not a contradiction in D01–D08 semantics. It is that the business documents intentionally leave the human actor, approver, scope, and separation-of-duties rules unresolved for several high-impact actions. S02's earlier role/action matrix contains proposed capabilities; it must not be treated as Owner-approved policy.

**Critical Owner decisions still open:** S04 P-08 (who may record PKB, confirm birth, correct confirmed records and approve corrections), P-13 (farmer verification, staff assignment, ownership transfer and shared-animal visibility), P-17 (protected confirmed-birth fields and correction workflow), plus P-09 (second-person approval). PETERNAK remains inactive unless explicitly activated by Owner.

S06 correctly blocks execution pending the final role/action matrix, effective RLS/grants/ACL, exact Auth/function sources, schema/migration provenance, staging isolation and separate written test authorization. All S06 tests remain NOT RUN.

### Overall consistency verdict

| Area | Result |
|---|---|
| D01–D04 and D06–D07 semantics | ALIGNED; per-action actor/scope policy remains TBD |
| D05 verified farmer ownership | ALIGNED; verification and transfer authority BLOCKED |
| D08 confirmed-birth correction | ALIGNED; approver/field/SoD policy BLOCKED |
| S06 AUTH/STR security coverage | PARTIAL; add explicit escalation subcases |
| Frontend/backend consistency | BLOCKED; source affordances exist but effective backend enforcement is unproven |
| RLS/RPC/Edge Function assurance | BLOCKED pending authoritative artifacts |
| Runtime QA | NOT RUN |

## 2. Reviewed artifacts and evidence basis

### S02 — Authentication & Authorization Blueprint
- File: [KIBAR80_AUTH_SECURITY_BLUEPRINT_WC03.md](https://github.com/unto22unti29-sketch/kibar-lite/blob/docs/s02-auth-security-blueprint-wc03/docs/KIBAR80_AUTH_SECURITY_BLUEPRINT_WC03.md)
- Branch: docs/s02-auth-security-blueprint-wc03
- Commit: d74e73bca0faade1c6b591d40dcdc4ab6ec9c8d2
- Blob SHA: 297f19d98dc8019366b0879be0dbd2c12a065ab7

### S04 — Business Rules & Operational Workflow Blueprint
- File: [KIBAR80_BUSINESS_RULES_BLUEPRINT_WC03.md](https://github.com/unto22unti29-sketch/kibar-lite/blob/docs/s04-business-rules-blueprint-wc03/docs/KIBAR80_BUSINESS_RULES_BLUEPRINT_WC03.md)
- Branch: docs/s04-business-rules-blueprint-wc03
- Commit: cce110a698e4e11cdd8d946525f0b6d8c9c2338c
- Blob SHA (read-back): df502579bb48f5031cb076676f99471184c74193
- D01–D08 Owner approval is referenced at Issue #38 comment [#7768546915](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768546915).

### S06 — Master QA & Acceptance Blueprint
- File: [KIBAR80_MASTER_QA_ACCEPTANCE_BLUEPRINT_WC03.md](https://github.com/unto22unti29-sketch/kibar-lite/blob/be5b1092a1b7cbe59542e9b322bb62b1f5a6a54f/docs/KIBAR80_MASTER_QA_ACCEPTANCE_BLUEPRINT_WC03.md)
- Branch reported by S06: docs/s06-master-qa-acceptance-wc03
- Commit: be5b1092a1b7cbe59542e9b322bb62b1f5a6a54f
- Blob SHA (read-back by immutable commit): c327fcde3f47953a7973d22a73412b581ac637a3
- S06 report: Issue #38 comment [#7770449903](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7770449903).

**Evidence qualification:** S04 and S06 document contents were fetched from GitHub. The S06 branch ref did not resolve on the first branch-name read; the exact file was successfully fetched using its immutable commit SHA and blob SHA. This verifies the reviewed artifact, not the branch tip. No runtime behavior is inferred.

## 3. Authorization consistency matrix — D01–D08

Legend: SA = SUPERADMIN; AD = ADMIN; PT = PETUGAS; PK = PETERNAK.  
PROPOSED means a capability appears in S02's draft matrix but is not Owner-approved. TBD means S04 explicitly defers the actor/policy. SYSTEM means a separate scheduler/service identity, not a human role.

| Decision | Business action | Role/action status | Required backend authorization | S06 traceability |
|---|---|---|---|---|
| **D01 — PKB reminder** | Scheduler creates/updates due reminder for exact eligible IB cycle; never creates clinical result | Reminder generation is SYSTEM-only. Human reminder review/closure role is not assigned. SA/AD/PT operational capabilities in S02 are proposals. | Separate least-privilege scheduler identity; narrow reminder-only writes; idempotent/atomic processing; no clinical result or examination write privilege. | DATA-03, DATA-06, DATA-09. Need scheduler source/ACL, timing and idempotency evidence. |
| **D02 — Manual PKB** | Authorized examiner records POSITIF/NEGATIF after actual examination; correction preserves history | S02 proposes SA/AD/PT operational writes within scope. S04 P-08 leaves authorized examiner role TBD. | Dedicated caller role/status/scope check; exact IB-cycle linkage; direct unauthorized table update denied; correction separated into audited action. | AUTH-06, AUTH-08, DATA-03, DATA-08, DATA-09. P-07/P-08 remain blockers. |
| **D03 — Follow-up vs birth** | Create/close follow-up; separately report and confirm actual birth | S02 proposes SA/AD/PT operational access. S04 does not assign reporter/confirmer roles. S06 says “authorized confirmer” without resolving role. | Separate permissions for task handling, birth report and birth confirmation. Scheduler cannot create birth/calf. Confirmation is server-authorized and audited. | STR-03, DATA-04, DATA-10. Need explicit role/action mapping before AUTH-06/STR-06. |
| **D04 — Permanent animal UUID** | Create/select animal, link records, resolve duplicates/merge/split | S02 proposes SA/AD/PT writes within assigned scope. S04 calls identity merge/split privileged but does not name role. | Server derives actor and assignment; immutable canonical UUID; no client-supplied farmer/animal ID bypass; identity merge/split uses narrow privileged audited workflow, never generic delete. | DATA-02, DATA-04, DATA-05, DATA-07, DATA-10. P-11/P-12 and scope evidence required. |
| **D05 — Verified ownership** | Bind profile to verified farmer relationship; restrict Peternak visibility; transfer/correct ownership | S02 keeps PK inactive pending Owner decision. S04 P-13 leaves verification source, staff authority, transfer approval and shared-animal visibility TBD. No staff role is approved to verify/transfer ownership. | Derive access from trusted relationship, never free-text name or client-supplied farmer ID. RLS must scope linked/child records. Transfer function validates authority and preserves historical ownership. No PK access while inactive. | AUTH-07, DATA-10, STR-06. Need ownership schema, relationship proof, effective policies and two synthetic farmer fixtures. |
| **D06 — Repeated/same-day IB** | Create distinct IB event/cycle; same-request retry idempotent | S02 proposes SA/AD/PT writes within scope; S04 does not finalize which roles may create IB. PK inactive. | Distinguish retry from new event; unique event/cycle identity; actor/scope server-derived; no overwrite/merge; downstream links target exact cycle. | DATA-02, DATA-03, DATA-06. P-10/P-19 and atomicity evidence required. |
| **D07 — Multiple calves** | Report one birth event with N calf identities and parentage links; handle partial/late additions | S02 proposes SA/AD/PT birth writes, but S04 P-08 leaves confirmation role TBD; P-15/P-16 leave completeness and late-calf policy TBD. | Separate report and confirm permissions; each calf UUID/parentage validated under event/mother scope; prevent duplicate retry and cross-event attachment. Late addition after confirmation follows D08 only if Owner defines it as same event. | DATA-04, DATA-07, DATA-08. Need schema, transaction contract, completeness and late-calf policy. |
| **D08 — Confirmed-birth correction** | Lock protected confirmed facts; privileged reasoned correction with before/after history | S02 marks correction authority CONDITIONAL. S04 P-08/P-09/P-17 leave roles, second-person approval and protected fields TBD. No role is presumed authorized. | Deny ordinary UPDATE/DELETE on protected fields. Dedicated correction request/review/apply path validates actor, approver if required, reason, target scope, expected version, atomicity and audit. No generic status dropdown or hard-delete bypass. | AUTH-06, AUTH-08, DATA-04, DATA-08, DATA-09. Need correction function source, effective grants/RLS, audit schema and Owner decisions. |

### 3.1 Role reconciliation notes

1. **SUPERADMIN:** S02's proposed global administrative authority does not automatically grant unrestricted clinical, identity-resolution or correction powers. Owner must decide if high-impact actions require dedicated permission or second approver.
2. **ADMIN:** regional read/write is conditional on trusted assignment and final scope. S04 does not approve ADMIN as PKB examiner, birth confirmer, identity resolver, ownership verifier or D08 approver.
3. **PETUGAS:** operational write capability remains conditional on approved status and assignment. “Authorized staff/Petugas” in S04/S06 does not approve every action, especially PKB result, birth confirmation, identity correction or D08.
4. **PETERNAK:** inactive per inspected reference and S02/S06 baseline. D05 defines a future relationship-based access rule, not activation permission. If activated later, read scope must be relationship-constrained; writes require separate Owner decision.
5. **SYSTEM/SCHEDULER:** must have its own least-privilege service identity. It is not SUPERADMIN and must not inherit human clinical/correction rights.

## 4. S06 negative/security test crosswalk to S02 controls

All cases below are specifications only. **NOT RUN**.

| S06 test | S02 control | Review | Additional requirement |
|---|---|---|---|
| STR-03 role navigation vs approved matrix | UI is not authorization | ALIGNED | Compare source affordances to final Owner matrix; hidden buttons are not proof. |
| STR-04 role dashboards; Peternak inactive | Activation state and fail-closed profile check | ALIGNED | Test direct route/API denial for inactive Peternak, not only hidden selector. |
| STR-06 direct URL/API/table outside role/scope | RLS, grants, RPC and Edge Function checks | ALIGNED | Include direct PostgREST, RPC, Edge Function, changed IDs/filters and cross-region attempts. |
| AUTH-04 anonymous/invalid/disabled/unapproved/profile-less | Auth UID/profile binding; fail-closed | ALIGNED | Distinguish transient profile-read failure from invalid identity; show no protected data during unresolved check. |
| AUTH-05 refresh/reload/logout/new context | Session lifecycle and revocation | PARTIAL | Add explicit stale-token denial after suspension, role removal or scope revocation. |
| AUTH-06 role × action backend authorization | Matrix, RLS/grants and server checks | ALIGNED / PREREQUISITE BLOCKED | Test each action and scope against direct table, RPC and function endpoints after Owner approval. |
| AUTH-07 two farmers + Petugas | D05 relationship-based ownership | ALIGNED | Add same-name/different-owner, forged farmer ID, linked calf/child access, transfer and unverified farmer cases. |
| AUTH-08 provisioning/role/approval/account admin | Fixed server-side role, no self-approval, trusted trigger/function | PARTIAL | Explicitly test metadata tampering, direct profile mutation, anonymous function calls, self-approval, cross-role provisioning and replay/race. |
| DATA-03 reminder vs manual result | Scheduler cannot create clinical result | ALIGNED | Prove scheduler identity cannot invoke manual-result/correction path. |
| DATA-04 follow-up/birth/calf lifecycle | Separate task/report/confirm/correction permissions | PARTIAL | Split reporter, confirmer and correction approver once Owner chooses roles. |
| DATA-08 audit/correction | Append-only audit and before/after | ALIGNED / PREREQUISITE BLOCKED | Include approver identity if second-person approval is selected; verify direct UPDATE/DELETE denial. |
| DATA-09 invalid input/FK/status | Server validation and atomic no-partial-write | ALIGNED | Add unauthorized caller role/scope cases, not only data-shape errors. |
| S06 security sequence §7.3 and §8 | SECURITY DEFINER owner/search_path/ACL; anon denial; escalation | PARTIAL TRACEABILITY | G-05 blocks execution; assign explicit evidence/test IDs for PUBLIC/anon EXECUTE, wrong business role, unsafe search_path, owner privilege and secret exposure. |

### 4.1 Recommended negative test subcases

These are test-plan expansions, not new business policies. S06 may add them under AUTH-08 or assign distinct test IDs:

- **N-AUTH-01 — metadata role injection:** change raw_user_meta_data.requested_role to SUPERADMIN/ADMIN; authoritative profile role and approval must not change.
- **N-AUTH-02 — direct profile mutation:** authenticated user attempts to update own role, approval_status, active/suspended state, wilayah assignment or farmer relationship; backend denies.
- **N-AUTH-03 — public provisioning:** anonymous caller submits privileged role/approval fields; public flow cannot create approved account or choose another role. For staging register-staff verify_jwt=false, inspect in-function security only after source review and separate approval.
- **N-AUTH-04 — self/replay/race approval:** target cannot approve self; replay/concurrent approval cannot bypass expected prior state or create conflicting audit.
- **N-AUTH-05 — stale token after revocation:** old access token cannot perform sensitive operation after suspension, role revocation or scope removal.
- **N-AUTH-06 — wrong business role on RPC:** authenticated user without required business role cannot execute privileged RPC merely because database role is authenticated.
- **N-AUTH-07 — SECURITY DEFINER exposure:** PUBLIC/anon denied; authenticated caller cannot bypass business role/scope; fixed search_path and least-privileged owner evidenced.
- **N-AUTH-08 — cross-region scope:** ADMIN/PETUGAS changes region filter, target UUID or parent/child ID; out-of-scope reads/writes denied.
- **N-AUTH-09 — Peternak inactive/relationship mismatch:** no session/data access while inactive; after any future activation, same name without verified relationship remains denied.
- **N-AUTH-10 — D08 direct bypass:** ordinary user attempts direct table update, generic RPC, status change or delete against confirmed birth/calf/genealogy; all denied, history preserved.

## 5. Frontend ↔ backend ↔ RLS/RPC/Edge Function conflict register

Severity is a review priority, not a claim that exploitation occurred.

| ID | Conflict / gap | Evidence / classification | Risk | Required resolution |
|---|---|---|---|---|
| C-01 | Frontend approval handler directly updates profiles role/status; S02 requires narrow privileged server workflow | S01 source audit at immutable frontend commit 1afec92 reports direct profiles.update in approval handler. Effective grants/RLS unknown. | CRITICAL | S02/S03 obtain profile schema, column grants, effective UPDATE policies and trigger. Target design must not rely on unrestricted client profile mutation. |
| C-02 | Approval page/handler exists but approvalNav is unconditionally hidden in inspected enter(profile) path | S01 source audit: page and loadPending exist, navigation is hidden. | HIGH | L00/S01/S05 resolve intended approval UX/route. Backend authorization remains independent of navigation. |
| C-03 | Petugas registration copy says immediately active; client subsequently requires PETUGAS + APPROVED; secure S02 provisioning proposal requires PENDING until trusted approval | S01 source audit. S03 previously reported staging register-staff ACTIVE v1, verify_jwt=false, hash ef8c00e05b911b1be6103907223c689bad9fc4df655948ccc04a35800feecdb1. Reported staging metadata only; S02 did not invoke or independently verify it. | CRITICAL | Owner decides invite vs public self-registration and approval policy. S03 supplies exact deployed source/trigger. UI copy and backend lifecycle must agree; never trust user metadata for approval. |
| C-04 | Frontend role gates/hidden controls may be mistaken for authorization | S01 source inventory; S06 STR-03/STR-06 explicitly rejects UI-only security. | HIGH | Enforce each action at table/API/RPC/Edge Function using current identity, role, status and scope. |
| C-05 | Frontend direct IB/PKB/birth inserts and reads exist; effective RLS/grants are incomplete | S01 source audit records direct inserts to inseminations, pkb_records, birth_records; S02 WC02 gaps A06/A07. | CRITICAL | S03 supplies operational policies, grants, constraints and scope model. Derive actor/scope server-side; do not trust client created_by/owner/region. |
| C-06 | Frontend calls account Edge Functions and spam RPCs; exact source/provenance/EXECUTE ACL not fully evidenced | S01 lists register-staff, superadmin-create-account, admin-update-account, admin-delete-staff and kibar_move_to_spam, kibar_restore_from_spam, kibar_delete_spam_permanently. S02 A01–A10; S06 G-04/G-05. | CRITICAL | Source/hash/deployment manifest for each function; RPC body, owner, search_path, grants, caller role/scope and audit. Deny PUBLIC/anon by default. |
| C-07 | Peternak data-query code exists while Peternak login control is hidden/disabled | S01 source audit; S02/S06 mark role inactive. | HIGH | Backend deny-by-default while inactive. Future activation requires verified relationship and complete RLS/ownership tests. |
| C-08 | D08 requires privileged reviewer; exact role and separation of duties are not approved | S04 P-08/P-09/P-17; S06 AUTH-06/AUTH-08/DATA-08 prerequisites. | CRITICAL | Owner defines requester, approver, second-person rule, protected fields, scope and exception policy. |
| C-09 | S02 draft proposes broad SA/AD/PT operational writes while S04 leaves specific PKB, birth confirmation, identity and correction roles TBD | S02 Section 5 compared with S04 P-08/P-12/P-13/P-17. | HIGH | Treat broad permissions as provisional; freeze per-action permissions only after Owner decision. |
| C-10 | S06 high-level security requirements/G-05 exist, but individual metadata/column-grant/anon-execution vectors lack distinct named test IDs | S06 §7.3, AUTH-08, G-04/G-05; S02 negative cases. | HIGH | Expand AUTH-08 subcases or add explicit test IDs. Runtime remains NOT RUN pending authorization. |
| C-11 | QA schema and zero-row inventory do not prove operational schema, policies or deployed trigger behavior | S03 staging metadata: seven QA/profile tables RLS-enabled, zero rows; S06 G-05/G-06/G-07 blocked. | HIGH | Reconcile exact ledger to immutable SQL source and obtain schema-only effective authorization export. Do not equate QA and operational RLS. |
| C-12 | D01 scheduler service identity is absent from S02 human-role matrix | S04 D01/P-05/P-19; S02 matrix did not define scheduler principal. | HIGH | S03 specifies a distinct least-privilege service identity, reminder-only operations, idempotency and audit. No human admin/clinical privilege inheritance. |

## 6. Owner decisions still TBD

S04 explicitly lists P-01–P-20. No values are inferred here.

| Parameter | Decision still required | Security impact |
|---|---|---|
| P-01 | PKB reminder interval after IB | Scheduler eligibility; no clinical-result privilege |
| P-02 | Calendar-month vs fixed-day arithmetic and month-end handling | Deterministic due dates |
| P-03 | Authoritative timezone and storage/display convention | Due state, audit timestamps and correlation |
| P-04 | DUE boundary and overdue threshold | Reminder state only |
| P-05 | Weekend/holiday and scheduler catch-up policy | Scheduler retry/idempotency permissions |
| P-06 | Whether later IB supersedes earlier pending reminder | Exact-cycle authorization and closure |
| P-07 | NEGATIF follow-up/repeat-IB path and timing | Role permitted to create next IB/task |
| **P-08** | **Roles for PKB entry, birth confirmation, confirmed-record correction and correction approval** | **Critical role/action and SoD blocker** |
| P-09 | Whether second-person approval is required | Approver independence and audit |
| P-10 | IB date constraints and same-day event ordering | Identity resolution authority |
| P-11 | External animal ID issuer/scope/uniqueness/reuse | Identity collision and resolution |
| P-12 | Legacy identity reconciliation and merge/split authority | Privileged identity correction |
| **P-13** | **Farmer verification source, staff assignment, transfer approval and shared-animal visibility** | **Critical D05 ownership/Peternak boundary** |
| P-14 | Birth chronology and unknown/unlinked IB-cycle handling | Who may resolve disputed links |
| P-15 | Minimum birth-report completeness, calf attributes and partial reporting | Reporter vs confirmer authority |
| P-16 | Late-added calf after confirmation | Whether D08 path applies |
| **P-17** | **Protected confirmed-birth field catalogue and correction workflow/approval** | **Critical D08 RLS/grant/RPC design** |
| P-18 | Audit retention, access, tamper-resistance and export | Audit visibility and immutability |
| P-19 | Scheduler/task idempotency key, concurrency and uniqueness | Service permission and atomicity |
| P-20 | Evidence attachment requirements and retention | Who may view/attach/export evidence |

Additional S02 policy decisions:
- Confirm PETERNAK remains inactive; if activated later, define login, verification and permission contract.
- Whether ADMIN may approve/provision PETUGAS or suspend staff, and exact regional hierarchy.
- Whether SUPERADMIN alone provisions accounts and whether break-glass access exists.
- Approved WhatsApp identity proof and recovery channel.
- Suspension, offboarding, Auth deletion and retention policy.
- Trusted server-side claims strategy and revocation behavior.

## 7. Evidence required to close gaps

**S01 / L00**
1. Confirm Owner-designated frontend source/revision for implementation comparison.
2. Provide source line/blob evidence for direct profile approval update, Petugas registration copy, approval navigation, operational table writes, account-function calls and spam RPC calls.
3. S05 page/action/route inventory; no runtime claim without evidence.

**S03 / authorized staging owner**
4. P1–P4 package from S02 WC02: deployment provenance and hash-matched source for all account Edge Functions; exact Auth trigger body/DDL; schema-only effective authorization catalog.
5. Full profiles schema, FK/constraints, RLS policies, column grants, memberships, default privileges and views.
6. Effective policies/grants for IB, PKB, birth, animal, farmer relationship, audit, repair/spam and exposed child tables.
7. Complete RPC/SECURITY DEFINER source, owner, fixed search_path, EXECUTE ACL, caller role/scope checks and audit.
8. Scheduler identity, allowed tables/operations, idempotency/atomicity and audit contract.
9. Exact migration ledger ↔ immutable SQL source mapping; unmatched entries remain NOT RECONCILED.

**L00 / Owner**
10. Signed role × action × scope matrix for SA/AD/PT and explicit Peternak activation state.
11. P-08/P-09/P-13/P-17 decisions: examiner, birth reporter/confirmer, ownership verifier/transfer approver, correction requester/approver, protected fields and second-person approval.
12. Recovery, suspension, offboarding, audit access/retention and evidence policy.
13. Separate staging test authorization naming project ref, synthetic fixtures, allowed actions, time window, cleanup/rollback and stop conditions.

**S06**
14. Expand AUTH-05/AUTH-08/STR-06 subcases in Section 4.1 and map each to policy/function evidence.
15. Add explicit test traceability for profile column mutation, metadata injection, stale token, anonymous function execution, wrong-business-role RPC, SECURITY DEFINER ACL/search_path and cross-region parent/child access.

## 8. Recommended resolution order

1. **L00/Owner freezes policy:** decide P-08, P-09, P-13, P-17 and active-role policy. Until then, disputed actions remain denied/blocked; do not infer SA/AD/PT authority.
2. **S03 supplies trusted backend evidence:** exact function/trigger source, deployment lineage, profiles/operational RLS/grants, RPC ACL and scheduler identity. Do not reconstruct missing SQL or infer from QA-only schema.
3. **S02 updates matrix:** map each approved action to caller role, active/approved state, geographic/ownership scope, target-role limits, approver separation, revocation and audit.
4. **S06 updates test traceability:** explicit negative cases/evidence for each backend boundary. Runtime stays NOT RUN until independent staging and test authorization gates are signed.
5. **S01/S05 reconcile frontend affordances:** messaging/navigation/forms must agree with approved policy; frontend controls cannot replace backend enforcement.
6. **L00 integration review:** accept only when each action maps to source-backed backend enforcement and a test case, with no unresolved critical/high authorization gap.

## 9. Final disposition and READ-ONLY attestation

**DONE:** cross-review of S04 D01–D08 and S06 AUTH/STR/security plan; authorization consistency matrix; Owner TBD register; frontend/backend/RLS/RPC/Edge Function conflict register; evidence dependencies and recommended order.

**BLOCKED:** final authorization matrix approval, backend security sign-off and runtime negative testing. Blockers: P-08/P-13/P-17 Owner decisions; missing authoritative Edge Function/Auth trigger source; incomplete effective RLS/grants/ACL and staging migration provenance; S06 G-01/G-04/G-05/G-08/G-09/G-11/G-14/G-17 prerequisites.

**NOT RUN:** all S06 tests. This review does not mark any test PASS.

**READ-ONLY attestation:** reviewed Issue #38 and immutable S02/S04/S06 documentation/source references only. No login, registration, provisioning, Edge Function/RPC invocation, SQL, Auth/RLS mutation, migration, Production access, operational data access, configuration/secrets change, runtime test, merge or deployment. A separate documentation-only branch/file is created for this deliverable; existing application branches and environments remain untouched.

---
End of S02 Authentication Cross-Review WC03.
