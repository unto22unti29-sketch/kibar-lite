# KIBAR Lite 8.0 — Backend & Data QA Crosswalk (WC04)

**Staff:** S08 — Backend & Data QA Engineer  
**Work cycle:** WC04 Support  
**Status:** DOCUMENTATION DELIVERABLE — requirements crosswalk complete; backend readiness NOT ESTABLISHED  
**Authority:** STRICT READ-ONLY. No SQL, migration, RPC, Edge Function, database write, schema change, Production access, deployment, or runtime QA was performed.  
**Repository:** `unto22unti29-sketch/kibar-lite`  
**Branch:** `docs/s08-backend-data-qa-crosswalk-wc04`  
**Base:** `b0b70c8c6f7038da067743d915689e6d2734cb54` (reported `demo/v8-staging-reconciliation` snapshot)

## 1. Executive disposition

This artifact is a backend/data crosswalk for S06's master matrix; it is not a second master matrix and does not replace the 29 existing test IDs.

**Disposition: BACKEND/DATA READINESS = PARTIAL / BLOCKED / NOT VERIFIED.** The WC04 sources support a coherent target model, but do not establish that the target schema is installed, that the reported staging catalog is current, or that application persistence/runtime behavior passes.

Key conclusions:

1. D01–D08 are binding Owner-approved business invariants (#7768546915); operational parameters P-01…P-20 remain TBD unless the Owner has separately decided them.
2. Permanent animal UUID identity and distinct IB-cycle identities are required. An animal UUID must not be regenerated for each reproductive event; each IB is a separate event UUID, including repeated or same-day cycles.
3. D07 is **not satisfied** by the documented staging QA shape: one nullable calf UUID column on a birth row plus a UNIQUE birth-record FK on parentage structurally limits a birth event to one calf/parentage edge.
4. Four reported staging migration ledger entries remain NOT RECONCILED to exact immutable SQL sources. Similar names or later candidate SQL are not accepted as provenance.
5. Run 5 records a staging connector permission denial and no retry; Run 6 explicitly treats current staging catalog/ledger/security state as UNKNOWN. The older seven-table/four-ledger inventory is historical evidence, not current runtime truth.
6. Persistence, read-back, reload/reopen, idempotency, audit, correction, transaction atomicity, scheduler behavior and effective authorization remain NOT RUN / NOT VERIFIED unless separately supported by authoritative evidence.

## 2. Evidence and status semantics

| Label | Meaning |
|---|---|
| VERIFIED-IN-SOURCE | Directly observed in the named immutable repository document/source. Does not prove deployment. |
| VERIFIED-RUNTIME-METADATA (HISTORICAL) | Reported by an earlier read-only staging metadata snapshot; timestamp-bound and not current proof. |
| PROPOSED-TARGET | Logical model or acceptance requirement; not a claim that an object exists in staging. |
| UNKNOWN | Available evidence cannot establish presence, absence, current state or effective behavior. |
| NOT RECONCILED | Exact source-to-ledger or cross-artifact mapping is not proven. |
| NOT RUN | No runtime test was executed in this scope. |
| BLOCKED | A prerequisite is missing or authorization/evidence is unavailable; not a test failure. |

**Do not infer deployed truth from:** a design diagram, SQL candidate file, migration filename, ledger row, branch existence, successful deployment metadata, or an earlier catalog snapshot.

## 3. D01–D08 backend/data acceptance crosswalk

| Decision | Binding business invariant | Backend/data acceptance criteria | Minimum evidence for future acceptance | Current disposition |
|---|---|---|---|---|
| D01 — PKB reminder is administrative | Due reminder must not create or imply a clinical result. | Persist a reminder/task independently from examination; deterministic due key; scheduler identity cannot record clinical outcomes; reminder retries must be idempotent. | Reminder row and rule/version, scheduler run/correlation ID, no examination/result row created, duplicate retry evidence. | Separate reminder entity not evidenced in historical seven-table inventory; scheduler engine/calendar/catch-up parameters TBD; NOT VERIFIED. |
| D02 — manual PKB is clinical authority | Manual examination is authoritative; corrections are audited. | Store examination as a distinct event linked to exact IB cycle; record examiner, timestamp, result and relevant facts; correction appends an authorized correction/audit event rather than silently overwriting. | Examination UUID, IB UUID, actor/role, result, independent read-back, correction reason and before/after audit trail; direct unauthorized correction denied. | QA PKB placeholder reported; reminder/exam split, correction entity and effective authorization not established. |
| D03 — follow-up differs from actual birth | Administrative follow-up does not equal an actual birth event. | Separate follow-up task lifecycle from birth report/event lifecycle; task completion alone must not create a birth or calf. | Follow-up task ID/state; separate birth-event UUID and actual birth facts; negative assertion that task-only completion creates no birth rows. | Separate follow-up entity not evidenced in historical inventory; NOT VERIFIED. |
| D04 — permanent animal UUID | Each animal has a permanent identity; external identifiers are optional aliases. | Canonical `animals.id UUID` remains stable across IB, PKB, birth and genealogy; aliases map to one animal without replacing UUID; identity changes are auditable; every calf gets its own permanent animal UUID. | Same animal UUID across independent reads/workflows; alias resolution/collision tests; one unique UUID per calf; identity event audit. | QA animal UUID PK candidate exists in source, but operational semantics, alias lifecycle and deployed canonical table are not established. |
| D05 — verified farmer ownership | Ownership comes from verified profile/relationship, never name matching. | Animal references a verified farmer profile/ownership relation; ownership transfer is explicit and time-bounded/audited; text name/phone snapshots cannot authorize access. | FK/relationship evidence, synthetic cross-farmer negative tests, transfer history and effective RLS/authorization proof. | QA candidate stores farmer/location text snapshots; verified farmer FK and effective ownership policies not established. |
| D06 — each IB is its own cycle | Repeated and same-day IB cycles may coexist. | Each insemination has its own UUID/event row and links to permanent animal UUID; no animal+date uniqueness rule may collapse valid separate cycles; downstream reminder/exam/follow-up/birth references exact IB UUID. | Two distinct same-day IB UUIDs for same animal, correct downstream linkage, duplicate-request replay distinguished from a new clinical event. | QA IB UUID/FK/payload reported; typed fields, constraints, ordering and same-day semantics remain incomplete/TBD. |
| D07 — one birth to many calves | One birth event may have one or more calf records. | Model birth event as parent and calves as child rows with non-unique birth-event FK; each calf row references one unique permanent animal UUID; genealogy edge per calf. Atomic create/confirm/correct lifecycle. | One birth event with at least two calf rows and two distinct animal UUIDs; per-calf genealogy; FK/orphan/cardinality checks; transaction and read-back evidence. | **NOT SATISFIED** by documented QA shape; target child relation is PROPOSED only. |
| D08 — confirmed birth locked | Confirmed birth is protected; changes require authorized correction workflow and audit. | Enforce state transition and correction permissions server-side; ordinary update/delete must not bypass lock; correction includes reason, actor, approval if required, before/after and immutable audit event. | Direct-edit denial; authorized correction request and approval trace; original/corrected values plus audit read-back. | Correction authority/SoD and audit schema/effective grants remain unresolved; NOT VERIFIED. |

## 4. Proposed logical entity model and relationships

The following is a **PROPOSED-TARGET** conceptual model inferred from D01–D08 and the S03/S01/S04 cross-reviews. Names are logical entities, not assertions that matching tables are deployed.

### 4.1 Identity and ownership

- `animals(id UUID PK, ...)`: canonical permanent identity.
- `animal_identifiers(id UUID PK, animal_id FK, identifier_type, identifier_value, validity...)`: optional external aliases; enforce appropriate uniqueness without using aliases as primary identity.
- `animal_identity_events(id UUID PK, animal_id FK, actor_id, reason, before/after...)`: append-only identity history where applicable.
- `farmer_profiles(id UUID PK, auth_user_id FK, verification_state...)`: verified farmer identity.
- `farmer_ownership_events(id UUID PK, farmer_profile_id FK, animal_id FK, valid_from, valid_to, actor...)`: explicit ownership/transfer history.

Relationship constraints:
- One animal can have many identifiers and many reproductive events.
- Every operational animal must resolve to a verified ownership relation before owner-scoped access is granted.
- Farmer display-name or phone-string equality is not an ownership relationship.
- Ownership transfer must preserve historical ownership and be auditable.

### 4.2 Reproductive cycle

- `inseminations(id UUID PK, animal_id FK, actor_id, ib_at/date, typed attributes...)`: one row per actual IB cycle.
- `pkb_reminders(id UUID PK, insemination_id FK, due_at, rule_version, status, idempotency_key...)`: administrative task.
- `pkb_examinations(id UUID PK, insemination_id FK, reminder_id nullable FK, examiner_id, examined_at, result, facts...)`: manual clinical event.
- `pkb_corrections(id UUID PK, examination_id FK, reason, requested_by, approved_by, before/after...)`: correction history.
- `birth_followups(id UUID PK, insemination_id FK, task_state, due_at, ...)`: administrative follow-up.
- `birth_events(id UUID PK, insemination_id FK, mother_animal_id FK, reported_at, confirmation_state, confirmed_by/at...)`: actual birth event.

Relationship constraints:
- One animal has many IB cycles; each IB has its own immutable UUID.
- One IB may have reminder(s), examination history, follow-up task(s) and at most the business-approved birth relationship; exact multiplicity/exception rules require Owner freeze.
- Reminder generation is not an examination.
- Follow-up completion is not birth confirmation.
- Every downstream record must reference the intended IB UUID, not merely animal UUID/date.

### 4.3 Birth, calf and genealogy (D07)

Required logical cardinality:

```text
animals (mother)
   1
   |
   | mother_animal_id
   v
birth_events
   1
   |
   | birth_event_id (NON-UNIQUE FK)
   v
birth_calves
   | 1 calf row -> 1 permanent calf animal UUID
   v
animals (calf)

birth_calves 1 --- 1 animal_parentage edge
animal_parentage: mother_animal_id + calf_animal_id + birth_calf_id
```

- `birth_calves(id UUID PK, birth_event_id FK NOT UNIQUE, calf_animal_id FK UNIQUE, per-calf attributes/state...)`.
- `animal_parentage(id UUID PK, birth_calf_id FK UNIQUE, mother_animal_id FK, calf_animal_id FK, ...)`.
- A single `birth_event_id` must be allowed on multiple `birth_calves` rows.
- A calf row must identify exactly one permanent calf animal UUID.
- Each calf has one applicable mother-parentage edge for the birth event; uniqueness should be scoped to calf/birth relationship, not to the birth event as a whole.
- Do not fix D07 merely by dropping a UNIQUE constraint while retaining a single calf UUID column on the birth row. A child entity is needed for per-calf identity, attributes, status and genealogy.
- Confirmation completeness, partial/late calf additions, stillbirth/unknown-sex/unknown-count semantics, and second-person approval remain Owner decisions where listed as TBD. Do not invent defaults.

### 4.4 Integrity/support entities

Proposed support contracts:
- `audit_events`: append-only actor/action/entity/entity_id/time/reason/correlation ID/before-after evidence.
- `idempotency_requests`: unique scoped key + request fingerprint + stored result reference/status.
- `outbox_events`: durable post-commit dispatch record; retries cannot repeat domain writes.
- `scheduler_runs`: scheduler identity, run window, lease/attempt/result and reconciliation evidence.
- `correction_requests`: explicit protected correction workflow where correction cannot be represented safely as an inline update.
- `registration_attempts`: rate-limit/abuse evidence with retention and access controls.

These entities are requirements/design candidates. Their existence in the current database is UNKNOWN unless a separately cited catalog/source proves it.

## 5. Permanent UUID and distinct IB cycle contracts

### Animal identity
1. UUID is assigned once to each animal and is stable for its lifetime.
2. IB, PKB, birth and genealogy records reference the same animal UUID; they must not create replacement animal identities for each cycle.
3. External ear-tag/registration/legacy IDs are aliases with explicit type, provenance and validity; they are not canonical keys.
4. Each calf receives its own animal UUID when the authorized business workflow creates/confirms the calf identity.
5. Identity merge, alias reassignment or correction must be privileged and audited; never silently repoint historical records.

### IB cycle
1. Every real insemination is a separate `inseminations.id` UUID.
2. Two valid IBs for the same animal on the same date remain two events unless the Owner-approved duplicate-resolution rule says otherwise; the system must not deduplicate solely on `animal_id + date`.
3. Idempotency distinguishes transport retry of one command from a new real-world IB event.
4. PKB reminder, PKB examination, follow-up and birth must carry the exact `insemination_id` so cycles cannot cross-link.
5. Same-day ordering, time precision, duplicate review and calendar calculations are P-parameter decisions; do not guess.

## 6. Persistence, read-back, reopen, idempotency, audit and correction

| Concern | Required contract | Minimum acceptance evidence | Current status |
|---|---|---|---|
| Persistence | Authorized command commits canonical domain records and returns stable IDs. | Save response with request/correlation ID + server-side committed record evidence. | NOT VERIFIED; no runtime write test performed. |
| Independent read-back | Read through an independent read path, not only optimistic frontend state or mutation response. | Separate query/read response matching canonical UUID and persisted fields. | NOT RUN. |
| Reload | Reloading page must reconstruct state from backend, not browser memory. | Before/after reload record ID and field comparison. | NOT RUN. |
| Reopen/new context | Close original tab/context and open fresh browser context/session; record remains retrievable after authorized reauthentication. | Fresh-context/session IDs, same canonical UUID, sanitized field comparison. | NOT RUN. |
| Cross-session durability | Data survives logout/login and another authorized session, subject to policy. | New session and server read evidence; token/secret redacted. | NOT RUN. |
| Idempotency | Same actor+operation+key+same payload returns original result; same key with different payload is rejected; new real IB gets new event identity. | Replay trace, fingerprint conflict case, row-count/UUID assertions. | PROPOSED contract; not tested. |
| Atomicity | Multi-entity command either commits all parent/child/audit/idempotency records or none. | Approved failure injection in disposable staging, before/after row checks, rollback evidence. | NOT RUN; no failure injection authorized. |
| Audit | Domain write and audit event commit atomically; audit is append-only and access-controlled. | Audit read-back with actor/action/entity/reason/time/correlation and before/after diff. | Schema/effective policy/runtime UNKNOWN. |
| Correction | Corrections use explicit authorization, reason, approver where required, preserve original and append correction/audit. | Original + corrected state + correction event + audit + unauthorized direct-edit denial. | Owner authority parameters unresolved; NOT RUN. |
| Outbox/notifications | Side effects dispatch after commit and can retry without duplicating domain changes. | Outbox state/attempts and duplicate-dispatch test. | NOT EVIDENCED. |
| Scheduler/catch-up | Scheduler uses separate least-privilege system identity, deterministic business timezone/window, lease and idempotent due-task key. | Scheduler config/version, run log, due-task set, retry/catch-up evidence. | Not established; engine/calendar/catch-up TBD. |
| Backup/restore | Database backup is distinct from Git source snapshot; restore must be evidenced independently. | Timestamped backup metadata, retention, restore drill and integrity check. | NOT VERIFIED; no backup/restore in this workstream. |

**Important:** a UI toast, mutation response, browser local state, deployment READY flag, or Git branch is not proof of durable persistence.

## 7. Migration provenance reconciliation

### 7.1 Four reported staging ledger entries

S03 WC04 #7772672349 records these four ledger rows from the earlier staging metadata snapshot. Exact source mapping remains **NOT RECONCILED**:

| Ledger version | Ledger name | Exact matching source | Candidate/notes | Disposition |
|---|---|---|---|---|
| `20261216080143` | `kibar_v8_fast_track_qa_core` | None recovered | `20261216150000_kibar_v8_fast_track_qa_core.sql` is a different timestamp/version; not equivalent proof. | NOT RECONCILED |
| `20261216080156` | `kibar_v8_fast_track_profile_read_policy` | None recovered | No exact filename/blob identified in inspected refs. | NOT RECONCILED |
| `20261216085100` | `kibar_v71_petugas_auth_staging` | None recovered | No exact filename/blob identified; S02 owns auth-source/security provenance. | NOT RECONCILED |
| `20261216085441` | `kibar_v71_auth_profile_trigger_staging` | None recovered | No exact filename/blob identified; trigger body/owner/search_path/ACL/deployed source unknown. | NOT RECONCILED |

A migration ledger row establishes a recorded version/name, not the SQL bytes, resulting schema, or effective runtime semantics.

### 7.2 Current repository migration inventory from Run 6

Run 6 #7774610333 reports eight migration files in the inspected `demo/v8-staging-reconciliation` tree at HEAD `b0b70c8c6f7038da067743d915689e6d2734cb54`:

| File | Blob SHA | Provenance note |
|---|---|---|
| `20261208120000_kibar_reproduction_automation.sql` | `8abf008a3fa33b0d667361b91129de5de4e6b907` | Repository source inventory only. |
| `20261208143000_superadmin_animal_permanent_delete.sql` | `31e83d1044505aa57de636709d501a10a07e1b6d` | Repository source inventory only. |
| `20261208170500_kibar_reproduction_automation_v11.sql` | `5341273a53de01142b85316461839af45b11bd77` | Repository source inventory only. |
| `20261215143559_kibar_permanent_animal_identity.sql` | `423b81110035b349c9f400c4aa6be3f8a91da958` | Candidate identity source; not one of the four ledger matches. |
| `20261216014301_restrict_anon_sensitive_rpcs.sql` | `289e484e8ad4497b832e5ced574ec4f50e664692` | Candidate security source; not one of the four ledger matches. |
| `20261216100000_kibar_animal_identity_genealogy_v8.sql` | `06c827009ab4f7016a749db13420a51b766b3ff0` | Operational identity/genealogy candidate; not ledger match. |
| `20261216113000_kibar_qa_animal_identity_genealogy.sql` | `7c8e564ae782f385d5c8ef08980e2b54ce350b9f` | QA candidate retains single-calf/unique-birth limitation. |
| `20261216150000_kibar_v8_fast_track_qa_core.sql` | `ac068643c71543e52878bc8f5c2c559f31180502` | Later QA-core candidate; timestamp differs from ledger version 20261216080143. |

The seven-file count in the earlier recovery document is a historical RC1 snapshot; Run 6 reports eight files at the later inspected branch HEAD. Do not combine counts across snapshots.

### 7.3 Other source-recovery gaps

Run 5 #7772751496 records six later Production migration versions without exact source in inspected refs:
- `20261215160937_kibar_qa_isolated_storage`
- `20261215164450_kibar_qa_pkb_birth_chain`
- `20261215164522_kibar_qa_birth_list_rpc`
- `20261216010601_kibar_qa_animal_identity_genealogy`
- `20261216015753_lock_down_backup_and_qa_snapshot_rls`
- `20261216015921_harden_public_function_default_execute_privileges`

The same report references eleven foundational versions absent from the earlier seven-file RC1 chain; exact version/name list must be taken from the recovery scan rather than reconstructed here. Recovery scans cover inspected branches/PRs only and do not rule out deleted refs, forks, private archives or external backups.

Run 5 records staging connector permission denial; per stop rule no retry was made. Run 6 did not recheck staging. Consequently current table count, migration ledger, effective RLS/grants/functions and backup state are UNKNOWN in that run.

## 8. Logical schema ↔ staging evidence ↔ frontend contract gaps

| Area | Logical target requirement | Staging/source evidence | Frontend contract / gap | Required closure |
|---|---|---|---|---|
| Animal identity | Permanent UUID + alias lifecycle + verified ownership. | QA animal UUID candidate exists; farmer/location text snapshots are not verified ownership. | Search/detail UI must carry canonical animal UUID; display name/tag cannot be used as write identity. | Freeze API fields and ownership relation; prove UUID continuity and cross-owner denial. |
| IB | One event UUID per insemination, distinct same-day cycles. | QA IB table reported with UUID/FK and JSON payload; typed constraints incomplete. | IB form must submit exact animal UUID and return IB UUID; distinguish retry from new IB. | Freeze typed payload, timestamp/timezone, duplicate and idempotency contract. |
| PKB | Separate reminder task and manual clinical examination. | QA PKB placeholder reported; reminder/exam split not evidenced. | UI reminder/queue must not display or submit a clinical result automatically; examiner command requires authority. | Freeze command/read models, examiner role, NEGATIF and correction semantics. |
| Follow-up | Administrative task separate from actual birth. | Separate task entity not evidenced. | Follow-up page action must not create a birth event. | Define task states and separate birth report/confirmation commands. |
| Birth/calf | Event parent + N calf child rows + per-calf UUID/genealogy. | Single nullable calf column and unique birth FK in candidate shape. | Frontend needs repeatable per-calf collection, per-calf validation/status and event-level confirmation; one-calf form contract is insufficient. | Replace target contract with 1:N; map UI multi-calf states to transactional backend command. |
| Correction/audit | Locked confirmed event; authorized audited correction. | Audit/correction schema and effective grants not evidenced. | UI may expose correction request, not direct edit/delete; display correction state/history. | Owner role/SoD approval and backend immutable audit contract. |
| Auth/ownership | Server-side role/status/scope and verified relationship. | Staging auth provenance unresolved; earlier security review flagged auth trigger/function concerns. | UI role hiding is not authorization; all commands and reads enforce server-side checks. | S02 exact source, effective RLS/ACL and negative tests. |
| API boundary | One canonical domain authorization/validation path. | S01 identifies open choice RPC-first vs API facade over shared domain layer. | S05 page/forms map to backend commands and read projections; avoid duplicated client business rules. | L00 choose canonical command boundary; S03 freeze request/response schemas. |
| Environment | Separate Dev, QA/Staging, Client Demo, Production. | QA ref reported historically; Run 5 access denied; current status not rechecked. | Frontend host, Auth issuer, API/functions and database must target the same isolated environment. | Environment matrix with exact host/project/keys provenance (no secrets in artifact), independent isolation proof. |

S01 notes a prior reference frontend was reported as pointing to Production; this is historical staff evidence, not a fresh Production access. The clean rebuild must not inherit Production URLs/keys, legacy direct writes or production data.

S01 also identifies a stale S06 dependency: S05 WC03 was reported available at #7772261128, while earlier S06 matrix text said it was absent. S06 owns the traceability delta; S08 does not modify the master matrix.

## 9. Frontend/backend data contract acceptance

Every form/action must map to a documented backend command and every view to an authorized read model. The following are minimum contract fields to freeze; they are not a claim that endpoints already exist.

| Frontend capability | Command/read contract | Required identity/context | Server-side invariant |
|---|---|---|---|
| Session/profile shell | Profile/session read | Auth subject UID, profile UUID, role, approval/status, scope | Trust server profile, not client-supplied role/scope. |
| Dashboard/queues | Scoped read projection | Principal + approved scope + pagination/filter | RLS/authorization scopes rows; aggregate does not leak other scopes. |
| Animal search/detail | Search/read projection | Canonical animal UUID; controlled filters; cursor/page | Search results are not write authority; every detail read checks ownership/scope. |
| Input IB | Create insemination command | Animal UUID, actor, typed fields, idempotency key | Verify active animal/ownership/scope; create distinct IB UUID; atomic audit. |
| PKB reminder | Read/claim/reconcile task command as approved | Reminder UUID + exact IB UUID | Scheduler/task command cannot write clinical result. |
| PKB examination | Create examination / request correction | IB UUID, examiner identity, result, timestamp, facts | Only authorized examiner; correction is separate and audited. |
| Tindak lanjut | Create/update task command | Task UUID, exact IB UUID, actor | Task state cannot imply actual birth. |
| Birth report | Create birth event + calf collection | IB UUID, mother animal UUID, per-calf details | One event, N calf child records, one permanent UUID per calf; atomic and idempotent. |
| Birth confirmation | Confirm event/calf set | Birth event UUID, each calf UUID, confirmer | Enforce confirmation policy and lock; no direct overwrite. |
| Correction | Request/approve correction | Entity UUID, reason, before/after, actor/approver | Enforce SoD/authority; append-only audit. |
| Reports/export | Scoped read/export | Scope, fields, pagination, export intent | Field masking and export authorization; exact scope policy TBD. |

Minimum command envelope (PROPOSED):
- `request_id` / correlation ID
- authenticated actor derived server-side (never trusted from request body)
- canonical entity UUID(s)
- idempotency key for mutating commands
- typed payload with schema version
- explicit expected version/optimistic concurrency token where needed
- response containing stable created/updated UUIDs, state and server timestamp
- sanitized structured error code; no secret/token echo

Frontend must not treat optimistic state, local storage or a success toast as persistence. S05 owns page/flow UX; S03 owns backend contract; S06 owns master traceability.

## 10. Backend readiness prerequisites and evidence gate

Backend may be declared READY only after the relevant gates below are satisfied with immutable, environment-specific evidence. A design document alone is insufficient.

| Gate | Prerequisite | Evidence required | Owner / dependency | Current state |
|---|---|---|---|---|
| BQ-01 Business freeze | D01–D08 preserved; P-01…P-20 explicitly decided where required. | Owner decision log with value, rationale, approver, effective date/version. | Owner / S04 | D01–D08 approved; P-01…P-20 consolidated but TBD. |
| BQ-02 Canonical backend boundary | Select RPC-first or API facade over shared domain layer; no duplicate business logic. | L00 architecture decision + sequence/data-flow contract. | L00 / S01 / S03 | OPEN. |
| BQ-03 Logical schema freeze | Typed entities, FK, unique/check constraints, deletion/retention rules and state transitions agreed. | Versioned ERD/schema contract + DDL source review. | S03 / S04 / S02 | PROPOSED; not deployed truth. |
| BQ-04 D07 conformance | 1:N birth event to calves; permanent calf UUID and genealogy per calf. | Exact schema/constraint evidence showing non-unique birth FK and multiple calf rows per one birth event in isolated QA. | S03 / S04 / S06 | NOT SATISFIED by documented QA shape. |
| BQ-05 Migration lineage | Every applied staging ledger version maps to exact SQL bytes. | version/name → exact file → commit SHA → blob SHA; source hash and deployed migration metadata; no inferred substitutes. | S03 / S01 | Four staging entries NOT RECONCILED. |
| BQ-06 Auth and data authorization | Role/action/scope, ownership, RLS, grants, function owner/search_path/EXECUTE ACL closed. | Exact deployed Auth trigger/function/Edge source + effective policy/grant catalog evidence + positive/negative test evidence. | S02 / S03 / Owner | BLOCKED / UNKNOWN. |
| BQ-07 Persistence lifecycle | Save/read-back/reload/reopen/cross-session behavior. | Independent server read from fresh context, canonical UUID continuity and sanitized field assertions. | S03 / S05 / S06 | NOT RUN. |
| BQ-08 Atomicity/idempotency | Transaction and replay semantics for IB, PKB correction, birth+calves+audit. | Disposable staging test with approved retry/failure injection, row/constraint checks and rollback proof. | S03 / S06 | NOT RUN. |
| BQ-09 Audit/correction | Append-only audit, protected confirmed birth and PKB correction. | Schema/source + effective access rules + correction positive/negative trace. | S02 / S03 / S04 | BLOCKED by authority and schema evidence. |
| BQ-10 Scheduler | Due task, timezone, catch-up, lease and system identity approved. | Scheduler config/version/identity, run history, idempotent output and no-clinical-write assertions. | S03 / S04 / Owner | NOT ESTABLISHED; parameters TBD. |
| BQ-11 Environment isolation | Dev, QA/Staging, Client Demo and Production are separate and correctly wired. | Project/host/Auth issuer/function mapping, sanitized config provenance and isolation proof. | S01 / L00 | PARTIAL; current staging read denied in Run 5. |
| BQ-12 Backup/restore | Database backup and recovery tested independently of source backup. | Backup metadata, retention, restore drill and data integrity report. | L00 / S03 | NOT VERIFIED. |
| BQ-13 Frontend contract | All S05 forms/actions map to typed commands/read models and approved states. | Request/response schemas and page-to-endpoint crosswalk reviewed by S03/S05; no client-only authorization. | S03 / S05 / S06 | PARTIAL; S05 submitted, exact contracts not frozen. |
| BQ-14 Operational test authorization | Separate narrow written authorization for isolated synthetic staging only. | Scope, environment ref, allowed accounts/data, test window, allowed read/write actions, rollback/cleanup and stop conditions. | L00 / Owner | NOT GRANTED in S08 mandate; this report remained read-only. |

### Backend readiness rule

- **READY FOR IMPLEMENTATION** requires BQ-01..BQ-06 and BQ-11..BQ-14 to be resolved enough for safe, approved implementation.
- **READY FOR QA** additionally requires BQ-07..BQ-10 implemented and evidence captured in isolated staging, with separate authorization.
- **RUNTIME PASS** can only be claimed per acceptance test after reproducible evidence is collected; documentation crosswalk status cannot be promoted to runtime PASS.

## 11. Ownership and handoff boundaries

- **S06 owns** the master matrix, original 29 test IDs, global status vocabulary and final integration traceability. S08 does not create or amend a second master matrix.
- **S03 owns** backend logical schema, migration lineage, data contracts and backend implementation evidence.
- **S02 owns** Auth, role/action/scope, effective RLS/grants/function ACL and negative authorization evidence.
- **S04 owns** business semantics and Owner P-01…P-20 register; S08 must not silently decide TBD parameters.
- **S05 owns** page/flow/form/state/viewport and frontend UX contract.
- **S01 owns** architecture/environment topology review; L00/Owner decides canonical backend boundary and release gates.
- **S08 contribution** is the backend/data acceptance crosswalk, schema relationship review, D07 cardinality assessment, persistence evidence requirements and readiness prerequisites.

## 12. Source register

Primary WC04 inputs:
1. S03 WC04 #7772672349 — Backend Schema Gap & Migration Provenance Closure.
2. S04 WC04 #7772711367 — Owner Decision Register Finalization.
3. S06 WC03 #7772281759 — Master Traceability Integration; 29 test IDs, status semantics and AC-1…AC-4.
4. S01 WC04 #7772591676 — Architecture Integration Review.
5. Parallel Engineer Run 5 #7772751496 — migration source recovery and staging access denial.
6. Parallel Engineer Run 6 #7774610333 — eight-file repository inventory, staging evidence boundary and provenance discrepancy.
7. S06 WC04 latest checkpoint #7775069471 — current master-matrix owner/status and D07/migration/security blockers.
8. S07 WC04 progress #7775038307 — frontend QA crosswalk scope and read-only boundary.

Supporting source identities:
- S03 WC04 artifact blob: `29869cb291e178ff53abf8ed6219642d975d32f0`.
- S04 WC04 artifact blob: `5cd57836990f99828c2f9ce92f50e608d1a73114`.
- S01 WC04 artifact blob: `f8637521a779438a631bf1c6e0e32920d0abfc52`.
- S06 WC04 master matrix blob: `50c7d728cda7bf70a510cd2acfdab954de208467`.
- Run 6 branch HEAD: `b0b70c8c6f7038da067743d915689e6d2734cb54`; tree SHA `c087fbd105a57322446f7cfb3a7ca2bf0e3306eb`.

## 13. Read-only attestation and limitations

This S08 task used GitHub issue reports and documentation artifacts as its evidence base. It did not access Production or query/inspect live database catalogs, did not retry the denied staging connector path, and did not run SQL, migrations, RPCs, Edge Functions, Auth operations, database writes, schema changes, deployment, or runtime tests. No backup/restore was performed. No operational data or secrets were accessed.

The historical staging inventory is reported as historical only. The present staging catalog, effective policies/grants/function definitions, deployed Edge Function source, current migration ledger and backup state remain UNKNOWN where no current permitted evidence exists.

**Final S08 disposition: CROSSWALK DOCUMENTED; BACKEND READINESS NOT VERIFIED / BLOCKED.** No persistence PASS, runtime PASS, D07 conformance PASS, migration provenance closure, or Production readiness is claimed.
