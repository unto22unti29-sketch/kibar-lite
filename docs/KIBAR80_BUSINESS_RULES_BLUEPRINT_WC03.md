# KIBAR Lite 8.0 — Business Rules & Operational Workflow Blueprint
**Work Cycle:** 03  
**Staff:** S04 — Business Logic & Livestock Engineer  
**Status:** DOCUMENTATION COMPLETE — OWNER PARAMETER DECISIONS PENDING  
**Authority:** Documentation and analysis only. This blueprint does not authorize code, database, Auth, migration, deployment, account, or operational-data changes.

---

## 1. Purpose, scope, and governing authority

This document converts the Owner-approved decisions D01–D08 into an operational business-rule and workflow specification for KIBAR Lite 8.0. It defines the intended business behavior, normal and exception flows, validations, lifecycle transitions, audit expectations, and unresolved parameters.

### 1.1 Governing decisions

The following decisions are binding business constraints, approved by L00 in [Issue #38 comment 7768546915](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768546915):

| Decision | Binding rule |
|---|---|
| D01 — PKB reminder | Automation may create a due reminder/task. It must never manufacture a clinical PKB result. |
| D02 — Manual PKB | POSITIF/NEGATIF is an examination outcome recorded by an authorized actor after an actual examination. Corrections are auditable. |
| D03 — Birth follow-up vs actual birth | A follow-up task is not a birth event. Actual birth is recorded only after a human reports an observed event. |
| D04 — Permanent animal identity | Each animal has an immutable internal UUID. Names, owner, and location are attributes, not identity keys. External identifiers are optional and scoped. |
| D05 — Verified ownership | Peternak visibility is based on a verified profile-to-farmer relationship, never a free-text name. |
| D06 — Repeated IB | Each insemination is a distinct event/cycle. Repeated and same-day IB records must not be merged. |
| D07 — Multiple calves | One birth event may contain one or more calves. Each calf has an independently identifiable record. |
| D08 — Confirmed birth correction | Ordinary edits to protected confirmed-birth data are locked. Corrections require privileged, reasoned, audited handling with history preserved. |

Owner approval of these business decisions is not authorization to implement them, apply migrations, change data, provision accounts, access Production, or execute login/write tests.

### 1.2 Vocabulary

- **Animal:** one livestock subject with one permanent internal identity.
- **IB event / IB cycle:** one insemination event for one animal. Every repeat IB is a new cycle.
- **PKB reminder:** an administrative task that a PKB examination is due or overdue.
- **PKB examination/result:** an actual examination and its manually recorded clinical outcome.
- **Follow-up task:** an administrative reminder to check/report a later event; it is not evidence that the event occurred.
- **Actual birth event:** a human-reported occurrence of birth, later confirmed under the approved workflow.
- **Calf:** an individual animal born in a birth event; twins/multiple births create multiple calf identities.
- **Confirmed:** a controlled business state, not merely a form submission or scheduler outcome.
- **Correction:** an auditable amendment to a previously recorded fact; it does not erase the original fact.

The status names below are **business-level vocabulary for specification and acceptance testing**. They are not claims that matching database enums, tables, triggers, or deployed behavior already exist.

---

## 2. End-to-end operational model: IB → PKB → follow-up → actual birth

### 2.1 High-level flow

1. An authorized staff member records an IB event against a uniquely identified animal and verified farmer relationship.
2. The system stores that IB as a distinct cycle and preserves its event date, actor, and source details.
3. A scheduler may calculate and create a PKB reminder for that cycle according to a future Owner-approved timing policy. The scheduler creates no clinical result.
4. An authorized examiner performs the actual PKB examination and manually records POSITIF or NEGATIF against the exact IB cycle examined.
5. The PKB reminder is completed, cancelled, or superseded according to the recorded examination and approved eligibility rules. The clinical result remains a separate fact.
6. A follow-up task may be created for an eligible cycle/result according to a separately approved rule. A task does not mean that birth has occurred.
7. A human reports an observed actual birth. The report is recorded as a birth event in a pending-confirmation state.
8. An authorized confirmer verifies the event. One birth event can contain N calves; each calf receives its own permanent identity.
9. Once confirmed, protected birth, mother, cycle, and calf-identity links are locked against ordinary edits. A correction follows the privileged correction process in section 8.

### 2.2 Separation of records and meanings

The following must never be conflated:

| Record / task | What it means | What it does not mean |
|---|---|---|
| IB event | Insemination was recorded as performed | Pregnancy or successful conception |
| PKB reminder | Examination is due/overdue | PKB POSITIF or NEGATIF |
| PKB result | An authorized examiner recorded an actual examination outcome | Automatic proof of a later birth |
| Birth follow-up | Staff should follow up/report a possible later event | Actual birth |
| Birth report | A human reported an observed birth | Confirmed/verified birth until confirmation |
| Confirmed birth | Birth event passed the confirmation workflow | Permission for ordinary edits to protected history |
| Calf record | One individual calf within a birth event | The entire litter/birth event |

---

## 3. Normal flow and status transitions

### 3.1 IB event lifecycle

**Normal flow**
1. Staff selects an existing animal by permanent identity or completes a controlled identity-resolution process.
2. Staff selects/validates the farmer relationship and enters the IB event facts.
3. System validates required fields and records a new IB cycle with a unique event identifier.
4. The event becomes available for downstream reminders and examination linkage.

**Business states**
- `DRAFT`: optional local/in-progress form state; not an accepted event.
- `RECORDED`: IB event has passed required validation and is persisted.
- `CORRECTED`: a controlled correction exists; the original event and its history remain traceable.
- `VOIDED` / `SUPERSEDED`: only if a separately approved business process defines the reason and authority. Never silently delete or merge an event.

**Validations**
- Animal identity must resolve to exactly one permanent animal UUID.
- Farmer relationship must meet the verified-ownership rules in D05.
- IB date is required; its allowed past/future range is TBD.
- Required locality and operational fields must follow the approved form contract.
- Age, batch, semen/source, or other domain fields must use approved units and validation ranges; unspecified limits remain TBD.
- A repeated IB is a new event, not an update to the previous IB.
- Duplicate submission protection must not collapse two genuinely distinct IB events. A technical idempotency key must distinguish retry of one submission from a second real event.

**Exceptions**
- No unique animal match: stop and route to identity resolution; do not match by name/location guess.
- Multiple candidate animals: fail closed; require authorized resolution.
- Unverified farmer: do not attribute ownership or expose the record to Peternak.
- Suspected duplicate submission: flag for review using event evidence; do not auto-merge.
- Invalid or missing required data: reject acceptance and retain a safe validation response; do not create downstream tasks.

### 3.2 PKB reminder lifecycle (D01)

**Normal flow**
1. Scheduler evaluates eligible IB cycles using the approved timing and eligibility policy.
2. It calculates a due date and creates or updates a reminder/task linked to the exact IB cycle.
3. When due, the reminder becomes `DUE`; after the approved overdue threshold it may become `OVERDUE`.
4. When a qualifying PKB examination is recorded, the reminder is completed or otherwise closed according to the approved policy.
5. If an IB cycle is no longer eligible, its reminder may be cancelled or superseded with a reason and audit event.

**Business states**
- `NOT_DUE` → `DUE` → `OVERDUE`
- Closure branches: `COMPLETED`, `CANCELLED`, or `SUPERSEDED`

These are reminder states only. They are not clinical result states.

**Hard constraints**
- Scheduler must never create POSITIF/NEGATIF.
- Scheduler must never create an examination record.
- Reminder must identify the exact IB cycle, calculated due date, rule/version, and processing provenance.
- Re-running a scheduler for the same eligible cycle/window must not create duplicate active reminders.
- A later IB may cause an earlier reminder to be superseded only where the Owner-approved eligibility policy says so. Historical reminder and IB records remain preserved.
- A reminder must not be marked clinically completed merely because time passed.

**Exceptions**
- Missing/ambiguous animal or IB-cycle identity: do not create reminder; surface an auditable exception.
- Missing timing configuration: do not silently use a legacy interval; mark configuration unavailable and escalate.
- Scheduler outage/late run: catch-up behavior must be deterministic and idempotent, but the exact catch-up policy remains TBD.
- Conflicting reminders: preserve source records, prevent duplicate active reminders where the approved uniqueness rule applies, and route conflict to review.

### 3.3 PKB examination and result lifecycle (D02)

**Normal flow**
1. Authorized examiner opens the animal's relevant IB-cycle context.
2. Examiner verifies that the selected IB cycle is the one actually examined.
3. Examiner records examination date and clinical result POSITIF or NEGATIF.
4. System stores the result as a manual examination outcome with actor, timestamp, linked cycle, and relevant evidence/notes required by the approved form.
5. Related reminder is closed according to the approved reminder policy; any later follow-up is a separate task.

**Business states**
- Examination record: `RECORDED` → optionally `CORRECTED` through an auditable amendment.
- Clinical outcome: `POSITIF` or `NEGATIF` only after actual examination and authorized entry.
- A reminder's `COMPLETED` state must not overwrite or stand in for the clinical outcome.

**Validations**
- Actor must be authorized for the examination/result action.
- A valid exact IB cycle must be selected; no implicit “latest IB” selection where multiple cycles are possible.
- Examination date is required.
- Examination date before the linked IB date must be rejected unless an explicitly approved correction/exception policy applies.
- Future examination date acceptance, allowable age/window, evidence requirements, and role matrix are TBD.
- POSITIF/NEGATIF must be explicitly selected; no default result.
- A correction must preserve old value, new value, reason, actor, timestamp, and linkage.

**Exceptions**
- No examination actually performed: no clinical result may be recorded.
- Unauthorized actor: reject the operation and record a security/audit event as appropriate.
- Wrong/ambiguous IB cycle: stop and require correction of the linkage through an authorized process.
- NEGATIF: do not assume the next IB date, repeat interval, or follow-up schedule. Use only a separately Owner-approved NEGATIF pathway.
- Conflicting manual results: do not overwrite silently; require authorized correction/resolution.

### 3.4 Follow-up task lifecycle (D03)

**Normal flow**
1. A follow-up task is created only when the approved business rule makes it applicable.
2. The task is linked to its source animal and relevant IB cycle/result.
3. Staff performs follow-up and records an outcome: no report yet, event reported, not applicable, or another Owner-approved outcome.
4. A reported birth is entered as a separate actual birth event; completing a task alone never creates a birth.

**Business states**
- `NOT_DUE` → `DUE` → `OVERDUE`
- Task closure: `REPORTED`, `COMPLETED_NO_EVENT`, `CANCELLED`, or `SUPERSEDED` only as supported by an approved workflow.
- Actual birth event is a separate lifecycle: `REPORTED_PENDING_CONFIRMATION` → `CONFIRMED`.

**Hard constraints**
- Date arithmetic cannot establish pregnancy or birth.
- An overdue follow-up cannot auto-create a birth event, calf, or calf identity.
- Closing a follow-up task cannot be interpreted as confirmation of birth.
- Any task closure reason and actor must be traceable.

**Exceptions**
- No response/observation: keep task open or overdue according to approved policy; do not infer an outcome.
- Animal/cycle link ambiguous: block event creation until resolved.
- Report indicates no birth: record only the approved follow-up outcome; do not create calf records.
- Follow-up task is no longer applicable: cancel/supersede with reason and audit trail.

### 3.5 Actual birth event lifecycle (D07, D08)

**Normal flow**
1. Authorized staff records an observed birth event and links it to the permanent mother identity.
2. Staff links the event to the relevant IB cycle where known and unambiguous.
3. Staff records the actual event date and the number of calves reported, then enters each calf as an individual child record.
4. Event is stored as `REPORTED_PENDING_CONFIRMATION`.
5. Authorized confirmer reviews the mother, cycle, event facts, and calf list.
6. On successful confirmation, event becomes `CONFIRMED`; protected fields and relationships are locked for ordinary editing.

**Validations**
- Actual birth must be human-reported; no scheduler-generated birth.
- Mother must resolve to one permanent animal UUID.
- Event date is required; chronology constraints (including event date relative to IB and PKB) must be formally approved. Implausible chronology must be flagged, not silently normalized.
- One event may have one or more calves. Each calf is a separate record with its own permanent UUID.
- Calf count and partial-reporting rules must be explicit. Unknown sex/name/weight or other attributes must be represented as unknown/not provided, not fabricated.
- Calf-to-event and calf-to-mother relationships must be preserved.
- Confirmation requires an authorized confirmer and a recorded confirmation actor/time.
- If the relevant IB cycle cannot be identified confidently, preserve the birth report while marking the cycle link unresolved; do not guess.

**Exceptions**
- No calf yet identified or incomplete report: allow a pending/incomplete report only if the Owner-approved minimum birth-report contract permits it; do not create fictitious calf identities.
- Twins/multiple calves: create one birth event and a distinct child identity for each calf.
- Duplicate birth report: detect as a possible duplicate and route for review; do not auto-merge based only on name/date/location.
- Mother identity conflict: block confirmation until identity is resolved.
- Wrong IB-cycle link: preserve the report and use controlled correction before/after confirmation according to D08.
- No actual birth observed: do not create birth or calf records.

---

## 4. Repeated IB behavior and permanent animal identity

### 4.1 Repeated and same-day IB (D06)

- Every performed insemination is its own immutable event/cycle linked to the animal UUID.
- A repeat IB never overwrites, merges into, or reuses the previous IB event ID.
- Two same-day IB events remain separate when they represent separate real events.
- PKB examination, reminder, and follow-up must reference the exact cycle they concern.
- A later IB does not rewrite the history or clinical result of an earlier cycle.
- If a new IB changes the eligibility of an earlier reminder, the reminder may be superseded only under the approved eligibility rule; preserve its history and reason.
- Same-day ordering must not be guessed. Capture sufficient event sequence/time/context when available; tie-breaker rules remain TBD.
- A retry of the same request must be idempotent; a second real insemination must create a second event. The technical distinction/key is a backend design dependency.

### 4.2 Permanent animal identity (D04)

- Internal animal UUID is the canonical, immutable identity for the animal's lifetime in the system.
- Name, ear-tag text, farmer, district, village, and ownership are attributes or external identifiers; none alone replaces the UUID.
- External ear-tag/registration identifiers may be stored with issuer and scope. Their uniqueness scope and reuse policy are TBD.
- A change of animal name, farmer, village, or district must not create a new animal or sever historical IB/PKB/birth links.
- Historical records lacking UUID must be reconciled through a controlled review process.
- No fuzzy matching by animal name, farmer name, or location may automatically attach historical events to an animal.
- If multiple candidates exist, mark identity unresolved and require authorized human resolution.
- Identity merge/split, duplicate resolution, or reassignment is a privileged correction with before/after links, reason, actor, time, and impact trace. No hard deletion to hide history.

### 4.3 Verified farmer ownership (D05)

- Peternak self-service scope derives from the authenticated user profile and its verified farmer relationship.
- Staff workflows select an existing verified farmer record; staff actor identity is separately recorded from the farmer/owner identity.
- Free-text farmer name is descriptive input, not proof of ownership or access authority.
- Unverified farmer records remain pending/unassigned for ownership purposes and are not exposed to Peternak self-service.
- Ownership transfer or correction must be explicit, authorized, and audited; historical ownership context must not be silently rewritten.
- Verification source, staff authority, transfer approval, and visibility rules for shared/managed animals remain Owner decisions.

---

## 5. Multiple calves / twins within one birth event (D07)

### 5.1 Data and workflow semantics

- A birth event represents one observed delivery occurrence for one mother.
- A birth event may have N calves (N ≥ 1 when the event is complete under the approved reporting policy).
- Each calf is a distinct animal with a unique permanent UUID.
- Each calf links to the birth event and mother; the relevant IB cycle link is inherited only where the event-to-cycle relationship is confirmed and valid.
- Calf attributes are recorded independently. One calf may have known sex while another remains unknown; do not copy attributes across siblings.
- Do not model twins solely as a boolean. The event-to-calves relationship must support twins and higher-order multiple births.
- Partial reporting and later addition of another calf require explicit status and audit behavior; the system must not silently treat a partial report as a complete litter.

### 5.2 Required safeguards

- Prevent duplicate calf creation on retry using a stable per-calf submission identity/idempotency rule.
- Prevent one calf UUID from being attached to two unrelated birth events without a privileged correction.
- Preserve mother identity and parentage history.
- If the mother or birth event is corrected, recalculate/reconcile relationships through a controlled audited process; never silently rewrite genealogy.
- The exact required calf attributes, count confirmation, and partial-report closure rules remain TBD.

---

## 6. Validation catalogue and fail-closed rules

| Area | Required validation | Failure behavior |
|---|---|---|
| Animal selection | Exactly one canonical animal UUID | Block linkage; request authorized identity resolution |
| Farmer/ownership | Verified farmer relationship and permitted actor scope | Keep pending/unassigned; deny Peternak exposure |
| IB event | Required fields, valid event identity, actor, date and source | Reject incomplete/invalid event; no downstream task |
| Repeat IB | Distinct event identity for each real event | Do not merge; flag suspected duplicate for review |
| PKB reminder | Approved timing rule/version and exact IB-cycle link | No guessed due date; record configuration/processing exception |
| PKB result | Actual examination, authorized actor, explicit result, exact cycle | No clinical result without examination |
| NEGATIF | Explicit approved next-step policy | Do not invent repeat-IB or follow-up schedule |
| Follow-up | Approved eligibility and source cycle | Task only; never infer actual birth |
| Birth report | Human observation, mother identity, actual date, calf list per approved minimum | Pending or blocked according to approved completeness rule |
| Calf identity | One UUID per individual calf | Do not create duplicate or shared identities |
| Confirmation | Authorized confirmer and complete required evidence | Remain pending; no protected lock until confirmed |
| Confirmed correction | Privileged path, reason, actor, before/after and approval where required | Reject ordinary edit; preserve original confirmed record |

**General fail-closed principles**
1. Never infer clinical outcomes from elapsed time or scheduler execution.
2. Never infer identity or ownership from a matching name.
3. Never silently overwrite a historical event, result, owner, or parentage relationship.
4. Never resolve ambiguity by selecting the newest or first record without an approved deterministic rule.
5. When a required policy parameter is missing, expose the missing configuration and stop the affected automated action rather than inventing a default.

---

## 7. Audit, traceability, and idempotency requirements

The following are required business-level audit outcomes; exact technical implementation is for backend/security design and Owner approval.

- Record creation and every material amendment must identify actor, timestamp, action, reason where applicable, and source record.
- For corrections, retain before/after values and the original event/result; no silent destructive update.
- For scheduler actions, retain cycle ID, rule/version, calculated due date, execution provenance, and created/updated/cancelled/superseded outcome.
- For ownership and identity resolution, retain old/new relationship or identity mapping, authority, reason, and effective context.
- For birth confirmation and correction, retain reporter, confirmer, confirmation time, correction authority, reason, and genealogy impact.
- Scheduler retries must be idempotent for the same logical task/event.
- Concurrent submissions must not create duplicate reminders or duplicate calf identities.
- Idempotency keys and unique constraints must not collapse distinct real-world repeat IB events.
- Audit access, retention duration, tamper-resistance, and export policy are unresolved technical/security parameters.

---

## 8. Corrections after birth confirmation (D08)

### 8.1 Lock boundary

After a birth event is `CONFIRMED`, ordinary edit flows must reject changes to protected facts and relationships, including at minimum:
- confirmed birth event identity and event-to-mother link;
- confirmed event date and confirmation metadata;
- calf membership and each calf's permanent identity;
- calf-to-birth-event and calf-to-mother links;
- relevant IB-cycle linkage and genealogy/parentage links.

The final protected-field catalogue must be approved by the Owner. This minimum list must not be interpreted as permission to edit unlisted fields without policy review.

### 8.2 Controlled correction flow

1. An authorized actor opens a correction request against the confirmed event or calf.
2. Actor states the reason and identifies the exact field/relationship and proposed correction.
3. System records the request without overwriting the confirmed original.
4. A privileged reviewer/approver reviews the evidence and authorization, according to the yet-to-be-approved role/separation-of-duties policy.
5. On approval, the correction is applied as a new auditable amendment/version/event; original values and links remain retrievable.
6. Related mother, IB-cycle, calf, and genealogy references are reconciled in a controlled transaction.
7. Correction result, actor, approver (if required), timestamps, reason, before/after, and affected records are recorded.
8. If rejected, the original confirmed record remains unchanged and the rejection reason is retained.

### 8.3 Prohibited behavior

- Ordinary form edits to protected confirmed facts.
- Silent unlock or role/UI-only bypass.
- Hard-delete and recreate to conceal the original.
- Replacing a calf identity without preserving the prior identity and relationship history.
- Changing mother or IB-cycle linkage without explicit correction reason and genealogy impact review.
- Treating confirmation as reversible through a generic status dropdown.

### 8.4 Exception handling

- Suspected incorrect confirmation: freeze ordinary edits and route to privileged review; do not silently revert.
- Wrong mother or cycle: require identity/genealogy reconciliation with full before/after trace.
- One calf reported twice: determine whether it is duplicate data or two actual calves; no automatic merge by name/sex/date.
- Additional calf reported after confirmation: determine whether it is a late report for the same event or a separate event under an Owner-approved rule; append through controlled correction, not ordinary editing.
- Correction authority or evidence insufficient: reject/defer correction and preserve the confirmed state.

---

## 9. Unresolved parameters — Owner decision required

No value below is inferred or adopted by this blueprint. These are explicit blockers to a complete implementation contract.

| ID | Parameter requiring decision | Why it matters | Current status |
|---|---|---|---|
| P-01 | PKB reminder interval after IB | Determines due date and scheduler eligibility | TBD — Owner decision |
| P-02 | Calendar arithmetic for month-based intervals (calendar month vs fixed days; month-end handling) | Prevents inconsistent due dates | TBD — Owner decision |
| P-03 | Authoritative timezone for dates/scheduler (including storage/display conventions) | Prevents date-boundary errors | TBD — Owner decision |
| P-04 | Exact `DUE` boundary and overdue threshold | Determines task state transition | TBD — Owner decision |
| P-05 | Weekend/holiday handling and scheduler run/catch-up policy | Determines operational due behavior after downtime | TBD — Owner decision |
| P-06 | Whether a newer IB supersedes an earlier cycle's pending PKB reminder, and under what conditions | Avoids incorrect cancellation or duplicate reminders | TBD — Owner decision |
| P-07 | NEGATIF result follow-up: repeat IB recommendation/recording, next task, timing, and closure rules | No safe next step can be assumed from NEGATIF alone | TBD — Owner decision |
| P-08 | Roles authorized to record PKB, confirm birth, correct confirmed records, and approve corrections | Defines separation of duties and security boundary | TBD — Owner + S02 |
| P-09 | Whether second-person approval is required for selected clinical/birth corrections | Controls high-impact amendments | TBD — Owner decision |
| P-10 | IB date constraints and same-day event ordering/tie-breaker | Distinguishes valid repeat events from retries | TBD — Owner decision |
| P-11 | External animal identifier issuer/scope, uniqueness and reuse policy | Prevents collisions across villages/registries | TBD — Owner decision |
| P-12 | Legacy identity reconciliation, duplicate animal merge/split authority | Protects lifetime history and genealogy | TBD — Owner decision |
| P-13 | Farmer verification source, staff assignment authority, transfer approval and shared-animal visibility | Defines ownership and Peternak access | TBD — Owner + S02 |
| P-14 | Birth chronology constraints and handling of unknown/unlinked IB cycle | Prevents guessed conception/birth linkage | TBD — Owner decision |
| P-15 | Minimum birth report completeness, calf attributes, partial reporting, and when event is considered complete | Defines one-vs-many calf workflow | TBD — Owner decision |
| P-16 | Rules for late-added calf after event confirmation | Controls correction vs new event | TBD — Owner decision |
| P-17 | Exact protected confirmed-birth field catalogue and correction workflow/approval | Defines D08 lock boundary | TBD — Owner + S02 |
| P-18 | Audit retention, access, tamper-resistance and evidence export | Defines long-term accountability | TBD — Owner + S02/S03 |
| P-19 | Scheduler/task idempotency key, concurrency and uniqueness constraints | Prevents duplicate processing without collapsing real repeat IBs | TBD — Owner + S03 |
| P-20 | Required source/evidence attachments and retention for IB, PKB, birth and corrections | Defines evidentiary completeness | TBD — Owner decision |

### 9.1 Legacy source behavior is not a policy default

The previously inspected v11 source contained a legacy auto-PKB behavior based on IB + four calendar months and a birth follow-up calculation based on IB + nine calendar months + twelve days. Those values are historical source observations only. They are **not** adopted by this blueprint as approved KIBAR Lite 8.0 policy. D01 requires reminder-only automation and Owner approval of the timing contract. No legacy interval, timezone, or date arithmetic is silently carried forward.

---

## 10. Acceptance criteria for downstream design and QA

These criteria express expected business behavior, not evidence that current runtime already satisfies it.

| AC | Acceptance condition |
|---|---|
| AC-BIZ-01 | For an eligible IB cycle, scheduler creates at most one active PKB reminder per approved logical key; it never creates POSITIF/NEGATIF or an examination. |
| AC-BIZ-02 | Only an authorized actor recording an actual examination can create a clinical PKB result; result is linked to the exact IB cycle and corrections are auditable. |
| AC-BIZ-03 | Follow-up task and actual birth are separate; due/overdue processing cannot create a birth or calf. |
| AC-BIZ-04 | Animal history remains linked through immutable UUID after name, farmer, or location changes; ambiguous legacy identity is blocked for resolution. |
| AC-BIZ-05 | Peternak sees only records within a verified profile-to-farmer relationship; free-text name cannot grant ownership or access. |
| AC-BIZ-06 | Repeat and same-day IB events remain distinct; downstream PKB/follow-up links point to the exact cycle. |
| AC-BIZ-07 | One birth event supports multiple individually identified calves; partial/unknown attributes are not fabricated; retries do not duplicate calves. |
| AC-BIZ-08 | Ordinary edits to protected confirmed birth facts fail; authorized corrections preserve before/after history and genealogy; unauthorized bypass fails. |

### 10.1 Minimum scenario coverage

- One animal, one IB, reminder due, manual POSITIF examination, separate follow-up, reported birth, confirmation.
- One animal with repeated IB cycles; reminder/result linkage remains cycle-specific.
- Two distinct IB events on the same date; both remain separately addressable.
- Scheduler retries and catch-up; no duplicate reminder and no clinical result creation.
- NEGATIF PKB; system does not invent a repeat-IB schedule.
- Follow-up overdue with no observed birth; no birth/calf is created.
- Twins/multiple calves; one event and independent calf identities.
- Incomplete calf attributes; unknown remains unknown.
- Animal name/farmer/location changes; UUID and history remain stable.
- Ambiguous legacy animal; no fuzzy auto-link.
- Unverified farmer; no Peternak ownership visibility.
- Confirmed birth ordinary edit attempt; rejected.
- Privileged correction; reason and before/after retained.
- Unauthorized correction attempt; rejected and traceable.

---

## 11. Dependencies and handoff

| Workstream | Required follow-up |
|---|---|
| L00 / Project Owner | Decide P-01–P-20, prioritizing timing/calendar/timezone, NEGATIF follow-up, roles, identity/ownership and confirmed-birth correction authority. |
| S03 — Backend & Database | Map the business entities/relationships and audit/idempotency requirements to authorized schema evidence; identify gaps without assuming deployed implementation. |
| S02 — Authentication & Access Control | Validate role/ownership/correction authorization design against D05/D08; distinguish source evidence from runtime proof. |
| S06 — Integration & QA | Map AC-BIZ-01…08 and scenarios to test IDs, synthetic fixtures, prerequisites and evidence. Execution remains subject to separate explicit staging authorization. |
| S05 — UI/UX | Keep IB, reminder, clinical PKB result, follow-up, actual birth, confirmation and individual calves visibly distinct. |
| S04 — Business Logic & Livestock | Maintain this decision-aligned business specification; revise only against explicit Owner decisions or verified new evidence. |

---

## 12. Scope and evidence disclaimer

- This is a business-rules and operational-workflow blueprint, not a code review or runtime certification.
- No code, database, Auth, RLS, migration, secret, configuration, branch deployment, or operational record was changed as part of preparing this document.
- No login, form submission, transaction, RPC/Edge Function invocation, or Production access was performed.
- A rule written here is a target acceptance requirement, not proof of implementation.
- Any unresolved parameter remains TBD until the Owner explicitly decides it.
- Any technical mechanism proposed by downstream staff must preserve D01–D08 and return to the Owner if it requires a new business-policy decision.

**End of document — KIBAR Lite 8.0 Business Rules & Operational Workflow Blueprint, WC03.**
