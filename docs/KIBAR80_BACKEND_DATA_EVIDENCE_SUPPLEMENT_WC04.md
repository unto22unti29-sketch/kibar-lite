# KIBAR Lite 8.0 — Backend/Data Evidence Supplement WC04

**Workstream:** S08 — Backend & Data QA  
**Cycle:** WC04 — Consolidation & Evidence Closure  
**Purpose:** Delta supplement to the S08 backend/data crosswalk for S06 integration. This is not a second master matrix.  
**Authority:** STRICT READ-ONLY. No database writes, SQL, migrations, RPC/Edge Function invocation, Production access, or runtime testing.

## 1. Executive disposition

- **DATA-01…DATA-10 mapping completeness:** COMPLETE as a documented acceptance-ID set in the current S06 Master Traceability Matrix. All ten IDs are present exactly once in the DATA section and have a stated scope, acceptance intent, evidence expectation, dependencies, and status.
- **DATA-01:** PENDING — contract traceability remains to be integrated/frozen; this is not a runtime pass.
- **DATA-02…DATA-10:** BLOCKED in the S06 matrix. The supporting evidence reviewed here does not justify upgrading any status.
- **D07 business requirement:** NOT SATISFIED by the documented staging QA schema shape. A birth event must support one-to-many calf records.
- **Four reported staging migration ledger/source pairs:** NOT RECONCILED, unchanged.
- **Persistence, read-back, reload/reopen, idempotency, atomicity and audit:** requirements are documented; runtime evidence is NOT RUN / NOT VERIFIED.
- **Backend/data readiness:** BLOCKED / NOT VERIFIED.

The distinction is important: mapping completeness means the acceptance criteria are traceable in the matrix. It does not mean implementation, schema, persistence, or runtime acceptance has passed.

## 2. DATA-01…DATA-10 completeness and status delta

The following is a compact review of the existing S06 IDs, not a replacement matrix.

| S06 ID | Coverage reviewed | Existing status | S08 evidence disposition |
|---|---|---|---|
| DATA-01 | Frontend/service/backend/table contract; explicit form → service → domain command/table mapping. | PENDING | Mapping requirement exists. S05 page/form review and S03 API/schema contract are referenced, but exact source-to-command-to-table crosswalk is not yet proven complete or frozen. Keep PENDING. |
| DATA-02 | Permanent animal UUID, ownership model, distinct IB cycle identity, save and independent read-back. | BLOCKED | Target contract is documented. No approved isolated-schema fixture, save trace, independent read-back, or row/UUID assertion is available. |
| DATA-03 | IB reminder vs manual PKB examination/result; reminder must not create a clinical result. | BLOCKED | Separation is documented as a requirement. PKB interval/calendar/timezone/NEGATIF rules and examiner authority remain open; no scheduler/examination runtime evidence. |
| DATA-04 | Administrative follow-up vs actual birth; confirmation, per-calf identity/genealogy, correction protection. | BLOCKED | D07 1:N requirement is explicit but current QA schema shape is single-calf. Per-calf confirmation and authority parameters remain TBD; no transaction/read-back evidence. |
| DATA-05 | Durable save, independent read, browser reload, close/reopen and fresh-context/relogin retrieval. | BLOCKED | Evidence specification exists; no fresh-context server read, same-UUID comparison, reload/reopen trace, or cross-session durability proof was supplied. |
| DATA-06 | Idempotent retry vs genuinely new IB cycle, including same-day distinct cycles. | BLOCKED | Proposed semantics are documented only. No replay trace, same-key/different-payload rejection, distinct-cycle UUID evidence, or row-count proof. |
| DATA-07 | Atomic all-or-nothing multi-entity transaction, including birth event, calf rows, audit and idempotency records. | BLOCKED | Transaction boundary and failure-injection evidence are specified but NOT RUN. No rollback/partial-write proof. **DATA-07 is an S06 test ID for atomicity; it is not the D07 business rule.** |
| DATA-08 | PKB/birth correction, append-only audit, approver authority and protected confirmed birth. | BLOCKED | Audit/correction is a documented target only. Effective schema/policies/grants and positive/negative correction trace are absent; Owner authority parameters remain TBD. |
| DATA-09 | Domain validation and negative integrity cases; no partial write or fabricated clinical/birth state. | BLOCKED | Validation expectations are documented. Final constraints/status vocabulary/date rules are not frozen and no negative-case execution/zero-partial-write evidence exists. |
| DATA-10 | Scoped search/filter, verified ownership, UUID identity and separate follow-up/birth counts. | BLOCKED | Query/scope contract is documented. Geographic/ownership policy and S02/S04 definitions remain unresolved; no cross-scope denial or count-reconciliation evidence. |

### Mapping coverage against Owner-approved D01–D08

| Business decision | S06 DATA IDs covering it |
|---|---|
| D01 — reminder vs clinical PKB separation | DATA-03, DATA-09 |
| D02 — manual PKB / protected correction | DATA-03, DATA-08, DATA-09 |
| D03 — follow-up distinct from actual birth | DATA-04, DATA-10 |
| D04 — permanent animal identity | DATA-02, DATA-04, DATA-05, DATA-10 |
| D05 — verified farmer ownership | DATA-10 (and authorization dependency) |
| D06 — distinct IB cycles | DATA-02, DATA-03, DATA-06 |
| D07 — one birth to many calves | DATA-04 |
| D08 — protected confirmation/correction and audit | DATA-04, DATA-08, DATA-09 |

This coverage map is traceability only. It does not assert that each business rule has been implemented or tested.

## 3. D07 and migration provenance consistency

### 3.1 D07 — one birth event to many calves

S03 WC04 #7772672349 states that the documented staging QA shape has:
- one nullable `calf_qa_animal_id` on the birth record; and
- a `qa_birth_record_id UNIQUE` parentage reference.

That shape restricts the relationship to one calf per birth record and does **not** satisfy the Owner-approved D07 requirement.

Required target:
- one `birth_events` parent;
- one-to-many `birth_calves` child rows with a **non-unique** birth-event foreign key;
- one permanent canonical animal UUID per calf;
- genealogy/parentage recorded per calf;
- event-level and per-calf validation/confirmation as approved;
- atomic persistence and idempotent retry semantics.

Removing a UNIQUE constraint alone is insufficient if the parent birth row still stores only one calf UUID. The data model and command/read contract must represent a collection of calf child records.

**Disposition: D07 NOT SATISFIED / DATA-04 BLOCKED.** No DDL change or staging verification was attempted.

### 3.2 Four staging migration ledger entries

The same four version/name pairs remain unreconciled. No candidate with a different timestamp or similar name is accepted as a match.

| Reported ledger version | Reported ledger name | Exact source mapping | Status |
|---|---|---|---|
| `20261216080143` | `kibar_v8_fast_track_qa_core` | No exact source recovered. `20261216150000_kibar_v8_fast_track_qa_core.sql` has a different timestamp/version. | NOT RECONCILED |
| `20261216080156` | `kibar_v8_fast_track_profile_read_policy` | No exact filename/blob established. | NOT RECONCILED |
| `20261216085100` | `kibar_v71_petugas_auth_staging` | No exact filename/blob established; S02 security/auth provenance dependency. | NOT RECONCILED |
| `20261216085441` | `kibar_v71_auth_profile_trigger_staging` | No exact filename/blob established; trigger body, owner, search_path and ACL not evidenced. | NOT RECONCILED |

Run 6 #7774610333 inventories eight migration files in `demo/v8-staging-reconciliation` at HEAD `b0b70c8c6f7038da067743d915689e6d2734cb54`. That repository inventory is not a ledger-to-source match and is not evidence that any of those files are currently applied in staging.

Run 5 #7772751496 records a staging connector permission denial and explicitly stops without retry. Run 6 did not recheck staging. The current staging catalog, ledger, effective security state and backup state therefore remain UNKNOWN. The earlier seven-table/four-ledger snapshot is historical evidence only; it must not be restated as current runtime state.

**Disposition: BQ-05 / migration provenance remains BLOCKED.**

## 4. Persistence and runtime evidence review

The evidence currently available is a documented contract and a list of required proofs, not execution evidence.

| Evidence dimension | Required proof to claim acceptance | Evidence found in reviewed sources | Status |
|---|---|---|---|
| Save/persistence | Authorized staging write; server-generated canonical UUID; committed state; sanitized response correlated to request. | Requirements only; no approved write trace. | NOT RUN |
| Independent read-back | New server-side read, independent of mutation response/local UI state; exact UUID and fields compared. | Required in DATA-02/DATA-05; no read trace. | NOT RUN |
| Browser reload | Reload after save and refetch from server; same UUID and values. | Requirement mentioned in S08 lifecycle contract; no browser/network evidence. | NOT RUN |
| Reopen/fresh context | Close original browser context; open clean context/relogin; retrieve same record by canonical UUID. | DATA-05 acceptance expectation; no context IDs, read result or comparison. | NOT RUN |
| Cross-session durability | Authorized second session reads same committed record under expected scope. | Requirement only; no evidence. | NOT RUN |
| Idempotency | Same actor + operation + key + same payload returns original logical result; same key + different payload rejected; new genuine IB gets a new event UUID. | Proposed contract only; no replay/fingerprint/row-count trace. | NOT RUN |
| Atomicity | Approved disposable-staging failure injection proves all-or-nothing parent/child/audit/idempotency persistence and rollback. | Contract only; no failure injection authorized or executed. | NOT RUN |
| Audit | Domain write and audit commit atomically; append-only audit records actor/action/entity/reason/time/correlation and before/after. | Audit target only; effective schema/access and read-back absent. | NOT VERIFIED |
| Correction | Authorized correction preserves original, captures reason/approver and appends audit; unauthorized direct edit denied. | Authority and implementation evidence absent; Owner parameters remain TBD. | NOT RUN |

A successful UI toast, mutation response, browser-local state, branch commit, migration filename, deployment READY flag or historical staging snapshot is not independent proof of durable database persistence.

## 5. Documentation contract vs runtime evidence

### Documented / traceable
- S06 contains DATA-01 through DATA-10 and their acceptance intent, evidence expectations, dependencies and status.
- S08 crosswalk describes the logical entities, API/data contracts, persistence lifecycle and backend readiness prerequisites.
- S03 identifies D07's single-calf schema gap and the four unreconciled ledger/source pairs.
- Run 6 identifies the current eight-file repository migration inventory and distinguishes it from the earlier seven-file RC1 snapshot.
- Run 5 records staging access denial; Run 6 confirms no retry/recheck.

### Not established by runtime evidence
- Current staging schema or migration ledger.
- Effective RLS policies, grants, function owner/search_path/EXECUTE ACL, trigger definitions or deployed Edge Function source.
- Successful save, durable persistence, independent read-back, reload/reopen or cross-session behavior.
- Idempotent replay, same-key conflict handling, atomic rollback or audit append-only behavior.
- D07 multi-calf persistence and per-calf genealogy.
- Current backup existence, restore capability or recovery integrity.
- Any application/runtime acceptance PASS.

## 6. Recommended S06 matrix delta

S06 owns the master matrix and the original 29 test IDs. S08 recommends only the following status/traceability clarifications:

1. Preserve DATA-01 as **PENDING** until the S03/S05 form → service/API → domain command → table/read-model mapping is explicit and reviewed. Do not call it runtime PASS.
2. Preserve DATA-02…DATA-10 as **BLOCKED** (or NOT RUN where the matrix status vocabulary distinguishes execution state); do not promote from documented contracts.
3. Keep D07 business conformance explicitly **NOT SATISFIED** under DATA-04 until an isolated QA schema/source proves 1:N birth-to-calves with per-calf permanent UUIDs.
4. Keep the four ledger version/name pairs **NOT RECONCILED**; require exact version/name → SQL filename → immutable commit SHA → blob SHA, with deployed ledger evidence from an authorized non-Production source.
5. Record DATA-05 save/read-back/reload/reopen/cross-session as **NOT RUN**, DATA-06 idempotency as **NOT RUN**, DATA-07 atomicity as **NOT RUN**, and DATA-08 audit/correction as **NOT VERIFIED / NOT RUN**.
6. Do not treat Run 6's eight-file repository inventory as proof of the current staging migration ledger.
7. Keep the original 29 test IDs unchanged. This supplement creates no new test IDs and does not amend S06's matrix.

## 7. Evidence register

| Reference | Evidence used | Limitation |
|---|---|---|
| S08 WC04 #7775363105 | Existing S08 crosswalk commit/read-back and prior scope attestation. | Documentation artifact only. |
| S03 WC04 #7772672349 | D07 schema gap and exact four ledger entries. | Historical read-only staging snapshot; no current catalog access. |
| S06 WC04 #7775069471 | Master matrix checkpoint; DATA-01…DATA-10 statuses; 29-ID preservation; runtime NOT RUN/BLOCKED. | Master matrix documentation/read-back, not runtime evidence. |
| S04 WC04 #7772711367 | D01–D08 retained as Owner-approved; P-01…P-20 remain TBD. | Business decision register; no operational execution. |
| Parallel Engineer Run 5 #7772751496 | Repository source-recovery findings and staging connector permission denial. | No fresh staging metadata; no retry. |
| Parallel Engineer Run 6 #7774610333 | Eight-file repository tree inventory and evidence-timestamp discrepancy. | Repository-only evidence; staging was not rechecked. |
| S01 WC04 #7772591676 | Backend boundary/environment/security dependencies and cross-workstream blockers. | Architecture review; no approval/runtime pass. |

### Immutable artifact identities already reported
- S08 crosswalk blob: `4f1263000c76ba3aa6df331a6b74f04c94cfeefb`
- S03 WC04 artifact blob: `29869cb291e178ff53abf8ed6219642d975d32f0`
- S06 master matrix blob: `50c7d728cda7bf70a510cd2acfdab954de208467`
- S04 decision register blob: `5cd57836990f99828c2f9ce92f50e608d1a73114`
- Run 6 inspected branch HEAD: `b0b70c8c6f7038da067743d915689e6d2734cb54`

## 8. Read-only attestation and final disposition

This supplement was prepared from GitHub issue reports and documentation/source metadata already referenced by the workstream. It did not access Production, retry the denied staging connector path, query a database catalog, run SQL/migrations/RPC/Edge Functions, write data, alter schema/Auth/RLS, inspect secrets, deploy, merge, or execute runtime tests.

**S08 disposition: DATA-01…DATA-10 DOCUMENTATION MAPPING COMPLETE; DATA-01 CONTRACT INTEGRATION PENDING; DATA-02…DATA-10 BLOCKED; D07 NOT SATISFIED; FOUR STAGING LEDGER/SOURCE PAIRS NOT RECONCILED; PERSISTENCE/IDEMPOTENCY/ATOMICITY/AUDIT RUNTIME EVIDENCE NOT RUN OR NOT VERIFIED. BACKEND READINESS REMAINS BLOCKED / NOT VERIFIED.**
