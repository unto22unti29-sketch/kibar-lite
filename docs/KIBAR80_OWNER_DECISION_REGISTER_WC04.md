# KIBAR Lite 8.0 — Owner Decision Register (WC04)

**Owner:** S04 — Business Logic & Livestock Engineer  
**Work Cycle:** WC04 — Owner Decision Register Finalization  
**Status:** CONSOLIDATED BASELINE / OWNER DECISIONS PENDING  
**Authority:** STRICT READ-ONLY; documentation only  
**Repository:** `unto22unti29-sketch/kibar-lite`  
**Base reference:** `demo/v8-staging-reconciliation`

---

## 1. Purpose and decision protocol

This register consolidates the binding business baseline D01–D08 and every known open business parameter P-01…P-20. It gives the Owner the decision alternatives, business and technical consequences, risk, and acceptance evidence needed to decide without delegating policy choices to implementation staff.

**No TBD value is selected in this document.** Where options are listed, they are decision alternatives for Owner consideration, not recommendations silently promoted to policy. If the Owner chooses a different option, record it explicitly with effective date, rationale, approver, and version.

### Status vocabulary

| Status | Meaning |
|---|---|
| **OWNER-APPROVED** | Explicitly approved by Owner in Issue #38 comment #7768546915. Binding for KIBAR Lite 8.0; do not reopen absent new, specific evidence of conflict. |
| **PROPOSED** | Design/test/technical option suggested by a staff artifact. Not business policy and not approved by implication. |
| **TBD — OWNER DECISION** | Business policy or parameter requiring an explicit Owner choice. No default may be inferred. |
| **HISTORICAL-EVIDENCE** | Observed or reported legacy/staging behavior. Descriptive only; not a new policy or default. |
| **CONFLICT / BLOCKED** | Evidence conflict, missing artifact, or prerequisite that prevents a decision, sign-off, or test. Must be resolved by its named owner. |

**Decision recording rule:** each TBD remains open until the Owner records a specific choice in Issue #38 (or an explicitly referenced decision artifact). A staff proposal, old application behavior, schema shape, UI label, migration ledger, or test expectation does not constitute Owner approval.

---

## 2. Consolidated business-rule baseline — OWNER-APPROVED

Source of authority: Owner approval, Issue #38 comment [#7768546915](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768546915). The definitions below make the approved principles testable without adding new policy.

| ID | Approved rule and operational invariant | Required audit / control | Acceptance implication |
|---|---|---|---|
| **D01 — PKB reminder, not auto-result** | Automation may create or maintain a due/overdue PKB reminder for an eligible IB cycle. It must never infer or create clinical POSITIF/NEGATIF. | Record scheduler identity, rule version, target IB cycle, execution/correlation ID and task changes. Keep reminder separate from examination/result. | Scheduler run may produce reminder/task only. No clinical result is created. |
| **D02 — Manual PKB authoritative** | POSITIF/NEGATIF exists only after an actual examination, recorded by an authorized examiner against the exact IB cycle. Corrections preserve history. | Actor, role/scope, examined time, exact cycle, result, reason and before/after correction history. | Authorized examination is linked to correct cycle; unauthorized or fabricated result is denied; correction is traceable. |
| **D03 — Follow-up distinct from actual birth** | A follow-up is an administrative task. Actual birth exists only after a human reports an observed event; confirmation is a separate action. Due/overdue does not create a birth or calf. | Separate task, report, confirmation and actor/time history. | Scheduler can create follow-up only; no birth/calf is created without an observed report. |
| **D04 — Permanent animal identity** | Immutable internal UUID is canonical. External ear-tag/registration identifiers are optional aliases. Name, owner and location are attributes, not identity. | Preserve identifier issuer/scope and identity-resolution history; ambiguous legacy identity fails closed. | Repeated events link to the same verified UUID; no name/location fuzzy auto-match or silent merge. |
| **D05 — Verified farmer ownership** | Peternak visibility derives from a verified farmer profile relationship. Free-text name/phone is not proof. Unverified/unassigned records are not exposed to Peternak. | Record verification source, verifier, assignment/transfer actor, reason and history. | Same-name or client-supplied farmer ID does not grant access; only verified relationship does. |
| **D06 — Every IB is its own cycle** | Each insemination is a distinct event/cycle, including repeat or same-day IB. PKB and follow-up attach to the exact cycle. | Distinguish new real-world event from replay of the same request. Preserve event/cycle IDs and chronology. | Two real same-day IB events remain two cycles; retry of one request does not create a duplicate. |
| **D07 — One birth event, multiple calves** | One observed birth event may contain one or more calves. Each calf has its own permanent UUID/attributes and genealogy link. | Event-to-calf membership, per-calf identity and parentage are auditable. | One event can persist N distinct calves; no twins boolean or single-calf field substitutes for 1:N. |
| **D08 — Confirmed birth locked; controlled correction** | Ordinary edits to protected confirmed-birth facts/identity links are locked. Correction requires a privileged, reasoned, audited process preserving history. | Actor, authority, reason, before/after, approver if required, timestamps, version and genealogy impact. | Direct table/RPC/status bypass is denied; authorized correction preserves original and complete audit. |

### 2.1 Cross-rule invariants

1. IB, PKB reminder, PKB examination, birth follow-up, actual birth report and birth confirmation are distinct concepts/events.
2. Every PKB result and cycle-specific follow-up references the exact IB cycle; never infer “latest IB” where cycles are ambiguous.
3. A scheduler is a non-human, least-privilege principal; it cannot examine, report an observed birth, confirm birth, transfer ownership or correct protected facts.
4. Animal UUID is canonical; external identifiers are scoped aliases. Name, village, district and phone are search attributes only.
5. One birth event supports one-to-many calf records; each calf has an individual identity and parentage link.
6. Ownership, identity, clinical-result and confirmed-birth corrections preserve who/when/why and before/after history.
7. Unknown or ambiguous identity/cycle/ownership must fail closed and route to authorized resolution; no fuzzy auto-link.
8. Business status words in this register are acceptance vocabulary, not proof of deployed database enums, columns, functions or policies.

---

## 3. Owner Decision Register — TBD — OWNER DECISION

The parameter IDs P-01…P-20 are retained from S04 WC03. The options below are intentionally non-prescriptive. Acceptance IDs reference S06 WC03 Master QA / 29-ID traceability draft where applicable; S06 must refine exact subcases after Owner decisions and the S05 WC03 artifact are available.

### A. PKB interval, calendar, timezone and scheduler

| ID / Priority | Decision required — options to choose | Business impact | Technical impact | Risk if left open / guessed | Acceptance tests / evidence |
|---|---|---|---|---|---|
| **P-01 — CRITICAL** PKB interval | Choose the interval from IB to PKB reminder; specify whether one rule applies to all cases or approved categories/exceptions exist. | Determines when staff are asked to perform examination; affects operational workload and missed/early checks. | Due-date rule, rule version, eligibility and reminder generation configuration. | Wrong timing can cause premature/late examination or missed follow-up; legacy interval must not be assumed. | **DATA-03, DATA-09:** known IB date produces exactly Owner-selected due date; rule version recorded; scheduler creates reminder only. |
| **P-02 — HIGH** Calendar arithmetic | Choose calendar-month arithmetic or fixed-day arithmetic; if calendar months, decide month-end behavior (e.g. source date on 29–31). | Determines fairness and consistency of due dates across month lengths. | Date arithmetic implementation, leap-year/month-end handling, deterministic unit tests. | Different services may calculate different due dates; silent legacy behavior may be mistaken for policy. | **DATA-03, DATA-09:** boundary vectors for short/long months, leap year and month-end match signed examples. |
| **P-03 — CRITICAL** Timezone and date semantics | Choose authoritative business timezone; decide whether IB/birth are date-only or timestamped events; specify storage and display convention. | Affects the date staff see and the day an event is considered to occur. | Use of date vs timestamptz, UTC storage/conversion, scheduler timezone, API/UI formatting. | Day-boundary shifts, duplicate/missed scheduler windows and inconsistent audit chronology. | **DATA-03, DATA-09, AUTH-05:** UTC/local boundary tests and display/read-back agree with signed timezone examples; no silent date shift. |
| **P-04 — HIGH** Due / overdue boundary | Choose exact moment/status when reminder becomes DUE and when it becomes OVERDUE; specify grace period if any. | Controls escalation and staff workload. | Status transition rules, scheduler query windows, indexing and idempotent transition handling. | Different screens/jobs may disagree about overdue state; reminders may escalate too early/late. | **DATA-03, DATA-09:** before/on/after boundary vectors produce the exact approved state; repeated run does not duplicate or regress state. |
| **P-05 — HIGH** Weekends, holidays and catch-up | Choose whether due dates shift on weekends/holidays or remain calendar dates; define job cadence, outage recovery window and catch-up behavior. | Determines whether staff are expected to act on non-working days and what happens after downtime. | Scheduler calendar, job frequency, missed-window scan, bounded catch-up, retry and observability. | Missed tasks or mass backfill; unsafe catch-up can create duplicates or rewrite clinical facts. | **DATA-03, DATA-06, DATA-09:** simulated missed runs reconcile eligible reminders once; no clinical result/birth is created; run evidence records count/errors. |
| **P-06 — HIGH** Newer IB and reminder supersession | Choose whether a later IB cancels, supersedes, coexists with, or requires review of an earlier pending reminder; define exact eligibility condition. | Determines which cycle staff must examine and prevents losing an earlier clinical obligation. | Cycle-specific reminder state, supersession relation and transactional concurrency. | Cancelling the wrong reminder or attaching PKB to the wrong IB. | **DATA-03, DATA-06:** two cycles with reminders retain Owner-selected relationship; every exam references exact IB; concurrent scheduler/IB write is deterministic. |
| **P-07 — CRITICAL** NEGATIF follow-up | Choose what happens after NEGATIF: close reminder only, create a separate repeat-IB task, create a recheck task, or another defined pathway; specify timing, actor and closure conditions. | Determines the next operational action after a negative examination. | Separate task type/state, rule version, exact-cycle linkage, role permission and deduplication. | System may incorrectly infer a new IB, close a needed follow-up, or create repeated tasks. | **DATA-03, DATA-06, DATA-09:** manual NEGATIF is recorded only by examiner; resulting task behavior matches signed policy; no automatic IB or pregnancy/birth outcome. |
| **P-10 — HIGH** IB date constraints and same-day ordering | Choose allowed past/future date window, correction policy, and whether same-day IB cycles need sequence/order metadata or manual disambiguation. | Affects data entry correction and staff ability to select the correct cycle. | Date validation, stable ordering, duplicate/retry distinction and downstream exact-cycle selector. | A real second IB may be collapsed or a retry treated as a new event; ambiguous cycle association. | **DATA-02, DATA-06, DATA-09:** same-day distinct events retain distinct UUIDs and deterministic display; same-request retry is idempotent; out-of-window dates follow policy. |

### B. Human authority, confirmation and separation of duties

| ID / Priority | Decision required — options to choose | Business impact | Technical impact | Risk if left open / guessed | Acceptance tests / evidence |
|---|---|---|---|---|---|
| **P-08 — CRITICAL** Role/action authority | Assign approved role(s) and scope for: create IB; perform/record PKB; report observed birth; confirm birth; request correction; execute correction; approve correction; resolve identity; verify/assign/transfer farmer ownership. Choose whether permissions differ by region/assignment/status. | Defines who may create clinical facts, attest real events and change protected records. | Final signed role × action × scope × account-status matrix; server-side authorization, RPC/Edge ACL and RLS mapping. | Unauthorized clinical result, false birth confirmation, unauthorized ownership change or genealogy corruption. | **STR-03, STR-04, STR-06, AUTH-06, AUTH-07, AUTH-08, DATA-03, DATA-04, DATA-08, DATA-10:** positive and negative tests per actor/action/scope; direct API/table/RPC attempts denied outside matrix. |
| **P-09 — CRITICAL** Second-person approval / SoD | Choose actions requiring a second person; whether requester, performer and approver may be the same person; emergency exception and audit requirements. | Sets independent review level for high-impact operations and operational speed. | Dual-control workflow, pending/approved states, concurrency/replay protection, approver identity and transaction boundary. | Self-approval or collusion risk; alternatively unnecessary operational delay if applied too broadly. | **AUTH-06, AUTH-08, DATA-08:** self-approval denied where required; distinct approver accepted; replay/race cannot bypass; every decision audited. |
| **P-17 — CRITICAL** D08 protected fields and correction workflow | Enumerate protected confirmed-birth fields (event date, mother, IB link, calf membership/identity, sex/attributes, parentage, confirmation metadata, etc.); choose which changes require request/review/approval and whether correction is event-level or per-calf. | Defines what is frozen and how genuine recording errors are repaired without losing genealogy history. | Field allowlist, version checks, narrow correction command, atomic genealogy reconciliation and immutable audit. | Silent alteration, broken parentage, unauthorized calf substitution or inability to correct a legitimate error. | **AUTH-06, AUTH-08, DATA-04, DATA-08, DATA-09:** direct UPDATE/DELETE/generic status route denied; approved correction changes only permitted fields and preserves before/after, reason, actor and approver. |

### C. Identity, farmer ownership and access

| ID / Priority | Decision required — options to choose | Business impact | Technical impact | Risk if left open / guessed | Acceptance tests / evidence |
|---|---|---|---|---|---|
| **P-11 — HIGH** External animal identifier | Choose accepted identifier types, issuer/scope, uniqueness domain, validity/reuse policy and behavior for missing/duplicate tags. | Determines how staff search and reconcile animals when external tag changes or is absent. | Identifier registry, scoped unique constraints and effective-date/history model. | Same tag from different issuers collides, or reused tag points to wrong animal. | **DATA-02, DATA-09, DATA-10:** same value in different approved scopes behaves as decided; duplicate within prohibited scope rejected; UUID remains unchanged. |
| **P-12 — CRITICAL** Legacy identity reconciliation | Choose authorized resolver role, required evidence, review/approval path, merge vs split semantics, treatment of linked IB/PKB/birth history and unresolved records. | Prevents historic livestock records being assigned to the wrong animal. | Audited identity-resolution command, graph/reference migration plan, conflict queue and no destructive merge. | Wrong genealogy/history linkage or irreversible orphaning. | **DATA-02, DATA-04, DATA-08, DATA-10:** ambiguous records remain unresolved; only authorized reviewed resolution changes links; full before/after reference audit. |
| **P-13 — CRITICAL** Farmer verification, assignment, transfer and shared visibility | Choose verification source/evidence, who may verify, staff assignment authority, who approves transfer, effective date, dispute handling, and whether multiple farmers may share visibility (and under what rights). | Determines who is recognized as owner and who can view/update animal and child records. | Verified farmer profile state, ownership event history, scoped relationship policies and parent/child RLS propagation. | Data leakage across farmers, unauthorized transfer, or legitimate farmer locked out. | **AUTH-07, AUTH-08, DATA-10, STR-06:** two synthetic farmers, same-name/different-owner, unverified/pending, forged owner ID, transfer and child-record access all match signed policy. |

### D. Birth, calf and genealogy policy

| ID / Priority | Decision required — options to choose | Business impact | Technical impact | Risk if left open / guessed | Acceptance tests / evidence |
|---|---|---|---|---|---|
| **P-14 — HIGH** Birth chronology and unknown IB link | Choose allowable chronology tolerances (birth before/after linked IB), handling of missing/unknown IB cycle, and whether a birth may be reported without cycle linkage pending review. | Supports honest reporting without fabricated cycle association. | Nullable/pending cycle relationship, chronology validation, exception queue and later audited linkage. | False cycle linkage or rejection of valid observed birth when source history is incomplete. | **DATA-04, DATA-09:** known, unknown and out-of-range chronology cases follow policy; unknown link is not guessed. |
| **P-15 — CRITICAL** Birth report completeness and partial calves | Choose minimum required fields to report an observed birth, whether calf count can be unknown initially, which calf attributes may be unknown, and when event can be submitted/confirmed. | Balances timely birth reporting with reliable calf/genealogy records. | Draft/partial report states, per-calf rows, validation by lifecycle stage and confirmation gate. | Premature confirmation, missing calf, fabricated attributes or blocked reporting due to unknown facts. | **DATA-04, DATA-07, DATA-09:** partial report preserves unknowns explicitly; event cannot confirm until Owner-defined completeness criteria are met. |
| **P-16 — HIGH** Late calf after confirmation | Choose whether a late-discovered calf is added as a correction to the existing event, a linked supplemental event, or another controlled process; define approval and evidence. | Preserves complete litter/birth history while preventing casual edits after confirmation. | D08 correction path, per-calf identity creation, uniqueness and atomic parentage update. | Duplicate birth event, omitted calf, or silent modification of confirmed genealogy. | **DATA-04, DATA-07, DATA-08:** ordinary addition denied after lock; authorized path follows chosen event relation, audit and no duplicate calf identity. |

### E. Audit, evidence and retention

| ID / Priority | Decision required — options to choose | Business impact | Technical impact | Risk if left open / guessed | Acceptance tests / evidence |
|---|---|---|---|---|---|
| **P-18 — HIGH** Audit retention, access, tamper resistance and export | Choose retention duration, who may read/export, permitted purpose, redaction, legal/operational hold and whether independent immutable archive is required. | Determines accountability and ability to investigate disputes or historical corrections. | Append-only storage controls, retention jobs, restricted views/export, integrity checks and backup/archive policy. | Audit deleted too early, exposed to unauthorized readers, or silently altered. | **DATA-08, AUTH-06, AUTH-08:** ordinary roles cannot alter/delete audit; authorized export is scoped/redacted; retention behavior matches approved schedule. |
| **P-20 — MEDIUM/HIGH** Evidence attachments | Choose which actions require supporting evidence (ownership verification, identity reconciliation, birth/correction, etc.), accepted evidence types, access, size/format, retention and redaction. | Improves verification quality but adds staff workflow and privacy obligations. | Object storage metadata, secure upload/download authorization, content validation, retention and audit linkage. | Unsupported claims without evidence, or unnecessary sensitive-document exposure. | **DATA-08, AUTH-07, AUTH-08:** required evidence gate enforced; unauthorized access denied; metadata, actor and retention are auditable without exposing secrets. |

### F. Technical integrity with business semantics

| ID / Priority | Decision required — options to choose | Business impact | Technical impact | Risk if left open / guessed | Acceptance tests / evidence |
|---|---|---|---|---|---|
| **P-19 — HIGH** Idempotency key and concurrency semantics | Choose what identifies the same logical request, scope/retention of keys, behavior for same key/different payload, and conflict handling for concurrent submissions. Preserve distinct real-world same-day IB events and individual calves. | Prevents duplicate records without erasing legitimate events. | Unique constraints, request hash, atomic transaction, replay response, conflict handling and concurrency tests. | Retry duplicates, or legitimate new IB/calf incorrectly deduplicated. | **DATA-06, DATA-07, DATA-09:** same key/same payload replays one result; same key/different payload is rejected or reviewed per policy; distinct event IDs persist. |

---

## 4. Priority order for Owner decisions

This is a recommended decision sequence, not a policy choice:

1. **Timing package:** P-01, P-02, P-03, P-04, P-05, P-06, P-07 and P-10 together. The PKB interval cannot be frozen independently of calendar, timezone, overdue/catch-up and NEGATIF behavior.
2. **Authority and protected facts:** P-08, P-09 and P-17. These block clinical PKB entry, birth report/confirmation and safe correction.
3. **Ownership and identity:** P-11, P-12 and P-13. These block safe animal matching, farmer visibility and historical reconciliation.
4. **Birth/calf lifecycle:** P-14, P-15 and P-16. These determine exception handling, partial reporting and late calf correction.
5. **Audit/evidence/integrity:** P-18, P-20 and P-19. Retention and evidence policy must be settled before production-grade sign-off; idempotency design must preserve D06/D07.

No priority order permits staff to choose the values on the Owner's behalf.

---

## 5. Historical evidence — not policy

| Evidence | What it establishes | What it does NOT establish |
|---|---|---|
| Legacy/source behavior reported in earlier S04 materials: IB + 4 calendar months for PKB | A historical implementation/reference behavior was described. | It is **not** an approved PKB interval, calendar rule, or default for KIBAR 8.0. |
| Legacy/source behavior reported in earlier S04 materials: IB + 9 months + 12 days for birth follow-up | A historical calculation/reference behavior was described. | It is **not** an approved birth-follow-up interval or a rule to auto-create birth. |
| S03 staging metadata: seven public tables, RLS enabled, reported zero rows; four migration ledger versions | A time-bound metadata snapshot was reported in S03 WC03. | Does not prove exact schema completeness, deployed business behavior, effective policies, migration source equivalence, or Production state. |
| S03 reported QA birth schema with one nullable calf reference per birth row | The inspected QA shape was reported as not implementing D07 one-birth-to-many-calves. | Does not change D07; it is a technical gap, not a reason to revise approved policy. |
| S03 reported pg_cron available but installed_version=null | Extension availability metadata was reported. | Does not prove scheduler installation, activation, schedule, catch-up or successful execution. |
| S03 reported register-staff Edge Function ACTIVE v1 with verify_jwt=false | Control-plane metadata for that function was reported; function was not invoked. | Does not establish its in-function caller validation, safe provisioning or livestock permissions. |
| Legacy UI/source route, labels, role affordances or status values | Source-level behavior at the inspected immutable revision only. | Does not establish Owner policy, backend authorization, deployed runtime or client acceptance. |

**Historical evidence handling:** retain original source/date/revision and confidence label. Any proposed reuse requires explicit Owner approval. Never convert an observed legacy interval, label, role affordance, database column, migration ledger entry or UI status into a KIBAR 8.0 policy by inference.

---

## 6. Cross-workstream consistency and disposition

### 6.1 S02 — Authentication & Access Control

**Reviewed:** S02 WC03 Auth/Security Blueprint (commit `d74e73bca0faade1c6b591d40dcdc4ab6ec9c8d2`, blob `297f19d98dc8019366b0879be0dbd2c12a065ab7`) and Auth Cross-Review (commit `15f3d7576ead432e3a8df731850ec819114f52a8`, blob `3ca26bbee44417d4c4bf1a5c872dc3449ac0291d`; Issue #7772086540).

**Aligned:** UI is not authorization; access requires trusted server-side role/status/scope; D05 uses verified relationship; D08 requires narrow privileged correction and audit; scheduler must be separate from human roles.

**Owner decisions required before authorization freeze:** P-08, P-09, P-13, P-17. S02 broad SUPERADMIN/ADMIN/PETUGAS action rows remain **PROPOSED**, not approved. PETERNAK remains **INACTIVE** unless separately activated by Owner. “Authorized examiner/reporter/confirmer” is not a role assignment.

**Required S02 handoff:** after signed Owner decisions, produce role × action × scope × account-status matrix for IB, PKB examination, birth report, birth confirmation, ownership verification/assignment/transfer, identity resolution, correction request/execution/approval and audit export. Define separate SYSTEM scheduler principal with reminder/task-only privilege.

**Security acceptance mapping:** STR-03/04/06, AUTH-06/07/08, DATA-03/04/08/10. Explicitly map S02 N-AUTH-01…10: metadata role injection; direct self-profile mutation; anonymous provisioning/JWT caller validation; self-approval/replay/race; stale token after revocation; wrong business role on privileged RPC; PUBLIC/anon EXECUTE and SECURITY DEFINER owner/search_path/ACL; cross-region/parent-child substitution; inactive Peternak and same-name/different-owner; direct UPDATE/DELETE or generic RPC bypass of D08 lock.

### 6.2 S03 — Backend & Database

**Reviewed:** S03 WC03 Backend & Database Blueprint (commit `0e97603ba4fbd7441051ad80ca0d069477b7d8af`, blob `6e461b4b14dd115cd65306f07e72b0d30e314eaf`; Issue #7772172232).

**Aligned target design:** immutable animal UUID; verified farmer relationship; distinct IB cycles; separate PKB reminder/examination; follow-up distinct from birth; birth event 1:N calf rows; correction/audit; transactional idempotency and post-commit outbox.

**PROPOSED, not deployed truth:** table/entity names, RPC command names, FKs, constraints, indexes, scheduler/outbox and audit schema are target design proposals. They must preserve D01–D08 and not be described as existing operational schema.

**CONFLICT / BLOCKED:** S03 reports staging QA birth shape with a single nullable calf reference per birth row, which does not meet D07 1:N. S03 also reports four staging migration ledger versions not reconciled to exact tracked SQL source. Reported pg_cron availability with installed_version=null does not prove scheduler active. These are technical evidence gaps; none reopens D07 or authorizes migration.

**Required S03 handoff:** map approved decisions to exact schema contract; show one birth event to many calves; exact-cycle FKs; no unique(animal,date) that collapses same-day cycles; reminder/result separation; atomic multi-calf writes; idempotency that distinguishes retry from distinct event; least-privilege scheduler; audit and correction transactions. Reconcile exact migration source/ledger provenance before any implementation or runtime claim.

**Acceptance mapping:** DATA-02/03/04/06/07/08/09/10 and relevant AUTH/STR gates.

### 6.3 S05 — Frontend & UX

**CONFLICT / BLOCKED:** S06 WC03 traceability report #7772281759 states that no S05 WC03 Frontend/UX blueprint was identified in the Issue #38 reports reviewed. Prior S05 WC02 inventory #7768852290 is historical/partial and cannot substitute for a WC03 artifact. This register therefore does not claim S05 consistency has been verified.

**Required S05 handoff:** provide WC03 page × role × action × state × viewport inventory and map visible UI affordances to approved policy only. UI must visibly distinguish:
- IB cycle vs reminder vs manual PKB examination/result;
- NEGATIF follow-up vs new IB;
- birth follow-up vs observed birth report vs confirmation;
- one birth event vs individual calf rows;
- unverified/pending ownership vs verified farmer access;
- confirmed/locked facts vs controlled correction request.

No UI button, dropdown, status label or hidden route grants authority. UI acceptance must follow S02's signed matrix and S03's approved domain contract.

**Acceptance mapping:** STR-03/04/05, DATA-01/03/04/10, AUTH-06/07.

### 6.4 S06 — Integration & QA

**Reviewed:** S06 Master QA Blueprint (commit `be5b1092a1b7cbe59542e9b322bb62b1f5a6a54f`, blob `c327fcde3f47953a7973d22a73412b581ac637a3`; Issue #7770449903) and WC03 Master Traceability Matrix Draft (commit `c603a7e057c79408db2f8e6f645afb45d8eb524c`, blob `cd40eae45571c17fcda91e9f2a0ed628f148dd8c`; Issue #7772281759).

**Aligned:** S06 preserves all 29 test IDs and distinguishes specification linkage from runtime PASS. It maps DATA-03 to reminder/manual result; DATA-04 to follow-up/birth/calf; DATA-06 to idempotency/distinct IB; DATA-08 to correction/audit; DATA-10 to ownership/identity.

**Required S06 update after Owner decisions:** add explicit approved example vectors for P-01…P-07/P-10; role/action/scope positive-negative matrix for P-08/P-09/P-13/P-17; chronology/partial/late calf cases for P-14…P-16; audit/evidence/retention cases for P-18/P-20; same-key/different-payload/concurrency vectors for P-19. Add named N-AUTH-01…10 subcases. Every test must name actor, scope, endpoint/table/function, expected allow/deny, fixture and evidence.

**Status:** all 29 tests remain **NOT RUN** per S06 WC03 reports. No PASS or FAIL is asserted. Runtime requires prerequisite closure and a separate explicit L00 authorization; this register does not grant it.

---

## 7. Consolidated conflict / blocked register

| ID | Status | Finding | Required resolution / accountable party |
|---|---|---|---|
| **CB-01** | CONFLICT / BLOCKED | PKB interval and calendar/timezone/overdue/catch-up/NEGATIF policy are not approved. Historical IB+4 months cannot be assumed. | Owner decides P-01…P-07 and P-10; S04 records examples; S03 implements only after approval; S06 adds boundary tests. |
| **CB-02** | CONFLICT / BLOCKED | “Authorized examiner”, reporter, confirmer and correction actors are not assigned to approved roles. | Owner decides P-08/P-09; S02 signs per-action matrix. |
| **CB-03** | CONFLICT / BLOCKED | Farmer verification, assignment, transfer and shared visibility are unresolved. | Owner decides P-13; S02/S03 define and evidence server-side scope. |
| **CB-04** | CONFLICT / BLOCKED | Protected confirmed-birth field list, correction scope and approval workflow are unresolved. | Owner decides P-17 with P-08/P-09; S02/S03 map enforcement; S06 tests bypass denial. |
| **CB-05** | CONFLICT / BLOCKED | S03-reported staging QA birth schema is single-calf-shaped, inconsistent with D07 1:N target. | S03 reconcile schema/source; do not change D07 or run migration under this mandate. |
| **CB-06** | CONFLICT / BLOCKED | Four staging migration ledger entries are reported NOT RECONCILED to exact SQL source. | S03/source owner provide immutable source mapping; no guessed equivalence. |
| **CB-07** | CONFLICT / BLOCKED | S05 WC03 artifact not identified by S06. | S05 publishes/identifies WC03 artifact; L00 reconciles before UI acceptance. |
| **CB-08** | CONFLICT / BLOCKED | Scheduler installation/activation and effective identity/ACL are not established by reported metadata. | S03 supplies source/control-plane evidence; S02 reviews principal/ACL; runtime requires separate authorization. |
| **CB-09** | CONFLICT / BLOCKED | S02 negative security vectors N-AUTH-01…10 are not all explicitly mapped to named S06 subcases in the available traceability draft. | S06 adds explicit IDs/subcases and expected denial/evidence. |
| **CB-10** | CONFLICT / BLOCKED | Runtime and anonymous route evidence remain blocked/not run in S01/S06 reports; documentation cannot establish client-demo acceptance. | S01/S06 resolve their stated prerequisites under a separate L00 mandate; no test is marked PASS here. |

---

## 8. Required decision and handoff sequence

1. **Owner:** decide P-01…P-20, starting with timing package, role/SoD, ownership and D08 correction. Record explicit choices; unresolved items remain TBD.
2. **S04:** update this register only from explicit Owner decisions or new, specific evidence of conflict. Do not reopen D01–D08 absent such evidence.
3. **S02:** convert approved P-08/P-09/P-13/P-17 into final role/action/scope/status and scheduler principal contract; security sign-off remains blocked until authoritative source/ACL evidence exists.
4. **S03:** map approved semantics into schema, exact-cycle relations, one-to-many calves, atomic/idempotent commands, audit and scheduler contract; reconcile migration provenance.
5. **S05:** publish WC03 UI/page/action/state/viewport inventory; align affordances to signed authority and distinct business events.
6. **S06:** update 29-ID traceability and N-AUTH-01…10; all execution remains NOT RUN until prerequisites close and L00 separately authorizes a specific isolated test.
7. **L00:** review the combined evidence and issue a separate mandate for any implementation/runtime activity. This WC04 dispatch does not authorize it.

---

## 9. Evidence index

| Ref | Artifact / report | Immutable evidence |
|---|---|---|
| E-01 | Owner approval D01–D08 | Issue #38 comment [#7768546915](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768546915) |
| E-02 | S04 Business Blueprint WC03 | Commit `cce110a698e4e11cdd8d946525f0b6d8c9c2338c`; blob `df502579bb48f5031cb076676f99471184c74193`; report #7770412466 |
| E-03 | S04 Business Cross-Review WC03 | Commit `5a2f9fc49fbb054cc66d7fec246a762e4597498b`; blob `833cab8db2724d6c11cc5c1bfb83f5379e2a91b6`; report #7772190066 |
| E-04 | S02 Auth Cross-Review WC03 | Commit `15f3d7576ead432e3a8df731850ec819114f52a8`; blob `3ca26bbee44417d4c4bf1a5c872dc3449ac0291d`; report #7772086540 |
| E-05 | S03 Backend Blueprint WC03 | Commit `0e97603ba4fbd7441051ad80ca0d069477b7d8af`; blob `6e461b4b14dd115cd65306f07e72b0d30e314eaf`; report #7772172232 |
| E-06 | S06 Master QA Blueprint WC03 | Commit `be5b1092a1b7cbe59542e9b322bb62b1f5a6a54f`; blob `c327fcde3f47953a7973d22a73412b581ac637a3`; report #7770449903 |
| E-07 | S06 WC03 Traceability Matrix Draft | Commit `c603a7e057c79408db2f8e6f645afb45d8eb524c`; blob `cd40eae45571c17fcda91e9f2a0ed628f148dd8c`; report #7772281759 |
| E-08 | S01 Architecture Blueprint WC03 | Commit `dee68381d590e013a9ef90b9be714ad068140e24`; blob `7d97a0f7a0eb5fce06ab774cf01a24c7a428f941`; report #7772033320 |
| E-09 | S05 WC02 partial inventory only | Issue #38 comment #7768852290; not a WC03 substitute |

---

## 10. Read-only and status attestation

- This artifact consolidates the cited Issue #38 decisions and WC03 documentation reports.
- No D01–D08 decision was reopened or changed.
- No TBD parameter was assigned a value.
- No legacy behavior was promoted to policy.
- Proposed S02/S03/S05/S06 mechanisms are not represented as approved business rules or deployed facts.
- No code, SQL, migration, Auth/RLS, database, operational data, secret, configuration, deployment, merge or runtime test was performed for WC04.
- No Production access or operational-data access was performed.
- All S06 runtime tests remain NOT RUN as reported; this document does not claim test PASS, implementation readiness or client-demo acceptance.
- The branch is documentation-only and must remain separate; no merge is requested or performed.

**End of KIBAR80_OWNER_DECISION_REGISTER_WC04.md**
