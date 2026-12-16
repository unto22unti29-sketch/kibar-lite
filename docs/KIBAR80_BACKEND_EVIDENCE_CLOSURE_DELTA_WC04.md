# KIBAR Lite 8.0 — Backend Evidence Closure Delta (WC04)

**Owner:** S03 — Backend & Database Engineer  
**Work cycle:** WC04 — Consolidation & Evidence Closure  
**Status:** Repository inventory reconciled; exact four ledger source mappings NOT RECONCILED; D07 NOT SATISFIED in inspected source candidates; runtime persistence/security NOT VERIFIED.  
**Authority:** STRICT READ-ONLY. No SQL, DDL, database write, Production access, Auth/RLS mutation, deployment or merge.

## 1. Executive disposition

This delta reconciles S03 WC04 #7772672349, S08 crosswalk #7775363105, Parallel Engineer Run 5 #7772751496, and Run 6 #7774610333.

**Key distinctions:**

1. Run 6's current `demo/v8-staging-reconciliation` tree contains **eight actual migration source files** at commit `b0b70c8c6f7038da067743d915689e6d2734cb54`. Each is an immutable Git file with a verified blob SHA.
2. Those eight files are **repository-available source artifacts**. None is an exact filename/version match for the four staging ledger version/name pairs reported in the earlier Run 4 snapshot.
3. Run 5's staging metadata access was denied. Run 6 did not retry. Therefore the current staging ledger/catalog is **UNKNOWN**; the four ledger rows below remain historical reported evidence, not a current runtime assertion.
4. D07 remains unsatisfied in the relevant operational and QA source candidates: one calf field on the birth record and a unique birth-record reference in parentage; no separate per-calf child entity is defined by the inspected files.
5. S08's persistence/read-back, fresh-context durability, idempotency, atomicity, audit, correction and scheduler criteria remain acceptance requirements, not demonstrated runtime results.

No migration source was created, rewritten, renamed, applied or represented as applied by this task.

## 2. Evidence baseline and provenance

| Evidence | Exact reference | What it proves | What it does not prove |
|---|---|---|---|
| S03 prior WC04 closure | Issue #38 comment #7772672349 | Earlier four-ledger gap and D07 finding | Current staging state |
| S08 backend/data crosswalk | Issue #38 comment #7775363105; branch `docs/s08-backend-data-qa-crosswalk-wc04`; commit `9dae7889e9c170c80743c909d9b5cf44e315b9ef`; blob `4f1263000c76ba3aa6df331a6b74f04c94cfeefb` | Logical acceptance contracts and explicit NOT VERIFIED status | Schema deployment or runtime pass |
| Parallel Engineer Run 5 | Issue #38 comment #7772751496 | Staging connector permission denial; no retry; repository recovery scope | Current staging catalog |
| Parallel Engineer Run 6 | Issue #38 comment #7774610333 | Branch HEAD/tree and eight migration paths/blob SHAs; staging not rechecked | Migration application or current database state |
| Source branch HEAD | `demo/v8-staging-reconciliation`, commit `b0b70c8c6f7038da067743d915689e6d2734cb54`, parent `58c9cf3432dccb3921cf883013fd6ca09d2e0771`, tree `c087fbd105a57322446f7cfb3a7ca2bf0e3306eb` | Immutable source inventory context | Staging ledger equivalence |

### Evidence status vocabulary

- **AVAILABLE-IN-REPOSITORY:** exact source file and blob exist in the inspected commit tree.
- **NO EXACT MATCH:** no available file maps exactly to the historical ledger version/name.
- **RELATED CANDIDATE ONLY:** similar feature/name exists but version, name or content scope differs; not provenance.
- **HISTORICAL RUNTIME METADATA:** earlier read-only staging snapshot; not current.
- **UNKNOWN:** not established by available evidence.
- **PROPOSED / ACCEPTANCE REQUIREMENT:** desired logical contract, not deployed or tested.
- **NOT RUN:** no runtime test executed.

## 3. Run 6 — eight-file immutable migration inventory

All eight paths below were fetched from `demo/v8-staging-reconciliation`; their blob SHAs match the Run 6 inventory. Source commit for this inventory is `b0b70c8c6f7038da067743d915689e6d2734cb54`.

| # | Exact available file | Blob SHA | Source-level scope / relevance | Ledger mapping |
|---:|---|---|---|---|
| 1 | `supabase/migrations/20261208120000_kibar_reproduction_automation.sql` | `8abf008a3fa33b0d667361b91129de5de4e6b907` | PKB/birth manual-override metadata; update audit trigger; explicitly describes PKB due as reminder, no cron installation in this file. | No exact match |
| 2 | `supabase/migrations/20261208143000_superadmin_animal_permanent_delete.sql` | `31e83d1044505aa57de636709d501a10a07e1b6d` | Adds approved SUPERADMIN delete policy on inseminations; comments describe cascading deletion of dependent reproduction history. | No exact match |
| 3 | `supabase/migrations/20261208170500_kibar_reproduction_automation_v11.sql` | `5341273a53de01142b85316461839af45b11bd77` | Adds `kibar_birth_followups`, audit triggers, automatic PKB POSITIF creation, catch-up trigger and cron schedule. Contains material D01/D02 semantic conflict (see §6). | No exact match |
| 4 | `supabase/migrations/20261215143559_kibar_permanent_animal_identity.sql` | `423b81110035b349c9f400c4aa6be3f8a91da958` | Creates operational `animals`, adds nullable `inseminations.animal_id`, animal access policies and permanent identity linkage. Farmer profile FK is nullable. | No exact match |
| 5 | `supabase/migrations/20261216014301_restrict_anon_sensitive_rpcs.sql` | `289e484e8ad4497b832e5ced574ec4f50e664692` | Revokes anon/public execute on listed sensitive RPCs; authenticated execute retained for staff functions; purge RPC restricted. | No exact match |
| 6 | `supabase/migrations/20261216100000_kibar_animal_identity_genealogy_v8.sql` | `06c827009ab4f7016a749db13420a51b766b3ff0` | Operational identity/genealogy candidate; adds one `calf_animal_id` field on `birth_records`; parentage insert uses unique `birth_record_id`. | No exact match |
| 7 | `supabase/migrations/20261216113000_kibar_qa_animal_identity_genealogy.sql` | `7c8e564ae782f385d5c8ef08980e2b54ce350b9f` | QA-only identity/genealogy candidate; one `calf_qa_animal_id` on birth row; unique `qa_birth_record_id`; confirmation RPC creates one calf. | No exact match |
| 8 | `supabase/migrations/20261216150000_kibar_v8_fast_track_qa_core.sql` | `ac068643c71543e52878bc8f5c2c559f31180502` | QA transactional core; one nullable calf FK on birth row, unique birth FK on parentage, one-calf confirm RPC. | Related candidate only for ledger #1; timestamp/version differs |

**Inventory result:** 8/8 files are available in the inspected repository tree. This is not an assertion that all are safe, complete, applied, or part of one executable fresh-install chain.

## 4. Four historical staging ledger entries vs exact source inventory

The four ledger version/name pairs were reported by the earlier staging metadata snapshot referenced in S03 WC03/WC04 and Run 4. Run 5 access was denied; Run 6 explicitly did not retry. Current ledger state is UNKNOWN.

| Historical ledger version | Historical ledger name | Exact source file in Run 6 inventory? | Related candidate | Final provenance status |
|---|---|---|---|---|
| `20261216080143` | `kibar_v8_fast_track_qa_core` | **NO** — no file with version `20261216080143` or exact ledger filename | `20261216150000_kibar_v8_fast_track_qa_core.sql`, blob `ac068643c71543e52878bc8f5c2c559f31180502`; same broad purpose/name stem but version differs | **NO EXACT MATCH — NOT RECONCILED** |
| `20261216080156` | `kibar_v8_fast_track_profile_read_policy` | **NO** | None of the eight paths is an exact profile-read-policy migration | **SOURCE NOT FOUND — NOT RECONCILED** |
| `20261216085100` | `kibar_v71_petugas_auth_staging` | **NO** | No exact Petugas Auth staging migration among the eight files | **SOURCE NOT FOUND — NOT RECONCILED; S02 dependency** |
| `20261216085441` | `kibar_v71_auth_profile_trigger_staging` | **NO** | No exact Auth profile-trigger staging migration among the eight files | **SOURCE NOT FOUND — NOT RECONCILED; S02 dependency** |

### Exact-source conclusion

- There are **zero exact version/name matches** between the Run 6 eight-file inventory and the four historical ledger entries.
- Ledger #1 has a related later QA-core candidate, but it is not an exact source match.
- Ledger #2–#4 have no exact source among the eight files.
- Do not rewrite ledger history, rename a candidate, or infer semantic equivalence from a filename.
- The earlier checked-in `docs/STAGING_MIGRATION_RECONCILIATION.md` reports a zero-table/empty-ledger staging snapshot, while Run 4/S03 WC03 report seven tables/four ledger rows. Run 5/6 access constraints mean neither historical state can be asserted as current. Preserve the discrepancy as timestamp/provenance conflict; do not pick one as current truth.

## 5. D07 offspring cardinality — source-level conformance

**Owner invariant:** one birth event must support one or more offspring (D07, Owner approval #7768546915).

### Inspected source findings

| Source | Birth representation | Calf representation | Genealogy cardinality | D07 result |
|---|---|---|---|---|
| `20261216100000_kibar_animal_identity_genealogy_v8.sql` | Existing operational `birth_records` row | Single `calf_animal_id` column | Parentage insert uses `birth_record_id`; source comment/constraint path is unique per birth record | **NOT SATISFIED** |
| `20261216113000_kibar_qa_animal_identity_genealogy.sql` | QA birth record | Single `calf_qa_animal_id` column | `qa_birth_record_id UNIQUE`; confirmation RPC returns one calf UUID | **NOT SATISFIED** |
| `20261216150000_kibar_v8_fast_track_qa_core.sql` | QA birth record | Single nullable `calf_qa_animal_id` FK | `qa_birth_record_id UUID NOT NULL UNIQUE`; one-calf confirm RPC | **NOT SATISFIED** |
| S03/S08 logical target | `birth_events` parent | Separate `birth_calves` child table; one row per offspring | Non-unique FK `birth_calves.birth_event_id`; one genealogy edge per calf | **PROPOSED — NOT IMPLEMENTED/VERIFIED** |

### Required logical shape (not DDL)

```text
birth_events (one parent event)
  id UUID PK
  insemination_id FK
  mother_animal_id FK
       |
       | 1:N, FK is NOT UNIQUE
       v
birth_calves (one row per offspring)
  id UUID PK
  birth_event_id FK
  calf_animal_id UUID FK UNIQUE
       |
       | one per-calf identity
       v
animals (permanent calf UUID)

animal_parentage
  one edge per calf
  birth_calf_id FK UNIQUE (per calf, not per birth event)
```

D07 must not be “fixed” by dropping only the unique parentage constraint while retaining one calf UUID column on the parent birth row. A child entity is required for per-calf identity, attributes, status and correction history.

**D07 blocker:** no file in the eight-file inventory defines the required `birth_calves` child relation. No staging catalog inspection was authorized/available to establish whether another unlisted object exists. Runtime D07 = UNKNOWN/NOT VERIFIED; inspected source-candidate D07 = NOT SATISFIED.

## 6. Backend logical contract vs available source evidence

| Contract | Required behavior from D01–D08/S08 | Available source evidence | Gap / status |
|---|---|---|---|
| Permanent animal identity | Stable UUID reused across IB, PKB, birth and genealogy; external IDs are aliases | File #4 creates `animals.id UUID` and nullable `inseminations.animal_id`; file #6 adds operational identity/genealogy functions | **PARTIAL IN SOURCE.** No proof deployed; ownership FK remains nullable and aliases/identity history not established. |
| Verified ownership | Verified farmer profile/ownership relationship; never name-match authorization | File #4 has nullable `farmer_profile_id`; IB RPC path shown in file #6 creates animal with `farmer_profile_id = null` | **GAP.** No verified ownership contract in these sources. |
| Distinct IB cycle | Each IB is a separate UUID event, including same-day cycles; no animal+date collapse | Files #4/#6 link IB to animal and create an IB row; no exact same-day policy/idempotency acceptance proof in source | **PARTIAL IN SOURCE; runtime NOT VERIFIED.** |
| PKB reminder vs exam | Reminder is a task; manual examination is clinical authority; reminder must not create a result | File #1 comments reminder semantics; file #3 creates an automatic POSITIF row in `pkb_records` on IB+4 months | **CONFLICT.** File #3 behavior contradicts D01/D02 as currently approved; Owner/S04 decision required before any implementation. |
| Birth follow-up vs birth | Follow-up task cannot be mistaken for actual birth | File #3 creates separate `kibar_birth_followups`; actual birth remains separate `birth_records` | **PARTIAL IN SOURCE.** No deployment/current runtime evidence. |
| Birth event → offspring | One event has N calf child records | Files #6–#8 keep one calf field and/or unique birth FK | **NOT SATISFIED** in inspected source candidates. |
| Genealogy | One parentage edge per calf; many offspring can share event | Files #6–#8 insert one edge keyed to birth record; unique birth key blocks another edge for same event | **NOT SATISFIED** for D07. |
| Persistence | Server commits canonical domain records and returns stable IDs | SQL functions include INSERT/RETURNING in candidates | **SOURCE-LEVEL ONLY.** A function body or RETURNING clause is not runtime persistence proof. |
| Independent read-back | Separate read path returns committed canonical UUID and fields | QA list RPCs exist in file #8; no paired runtime read-back evidence | **NOT RUN / NOT VERIFIED.** |
| Reload / reopen / cross-session | Data survives browser reload and a new authenticated context | No browser/session evidence in these migration files or Runs 5–6 | **NOT RUN.** |
| Idempotency | Same actor+operation+key+same payload returns original result; different payload under same key rejected | File #7/#8 confirmation function returns existing calf if birth already has calf ID; no generic idempotency ledger/key/fingerprint contract is shown | **PARTIAL LOCAL GUARD ONLY; NOT FULL IDEMPOTENCY.** One-calf return does not meet D07. |
| Atomicity | Parent, child, genealogy, idempotency and audit commit together or none | Functions/triggers use database transaction context by design; no approved failure-injection/rollback evidence | **NOT VERIFIED.** |
| Audit | Domain mutation and audit event commit atomically; append-only evidence with actor/action/reason/before-after | Files #1/#3 add update audit trigger to PKB/birth rows and old/new JSON values | **PARTIAL.** Append-only immutability, full coverage, actor attribution under scheduler, access controls and runtime read-back unverified. |
| Correction | Protected correction request, reason, authority/approval, preserved original and before/after | Files #1/#3 add `is_manual_override`, `correction_reason`, `updated_by`; file #6 guards some confirmed-birth updates | **PARTIAL / GAP.** No complete D08 privileged correction-request/approval workflow proven. |
| Outbox | External effects dispatched post-commit with retry deduplication | No outbox source among eight files | **NOT FOUND IN INVENTORY / NOT VERIFIED.** |
| Scheduler | Least-privilege system identity, deterministic timezone, catch-up, task idempotency and run log | File #3 defines daily cron schedule and catch-up trigger; Run 6 cannot verify installed scheduler or runtime | **SOURCE CANDIDATE ONLY.** No installed/runtime evidence; schedule behavior not tested. |
| Backup/restore | Independent database backup provenance and successful restore drill | No backup proof in migration inventory; Run 6 says backup unknown | **UNKNOWN / NOT VERIFIED.** Git source snapshot is not database backup. |

### Critical semantic conflict: automatic PKB result

File #3 (`20261208170500_kibar_reproduction_automation_v11.sql`) contains a function that inserts `pkb_records.status = POSITIF` with `is_automatic = true` once the four-month due condition is met. The same file comments that it creates a PKB positive result, not merely a task.

That is inconsistent with D01 (PKB reminder is administrative, not a clinical result) and D02 (manual examination is authoritative), as represented in Owner-approved D01–D08 and S08 crosswalk. This is a source-level conflict, not evidence that this file is deployed. L00/S04 must decide the canonical rule before implementation; S03 will not silently reinterpret it.

## 7. Reconciliation of historical staging claims

| Claim | Provenance | Current treatment |
|---|---|---|
| Seven public tables and four ledger entries | Earlier Run 4 / S03 WC03 read-only staging metadata snapshot | HISTORICAL ONLY; not revalidated |
| Zero public tables and empty migration history | `docs/STAGING_MIGRATION_RECONCILIATION.md` blob `585c850edff6dafaaad947ea811b93a77d93a5fc` | Conflicting historical document; stale/current applicability unknown |
| Staging connector permission denied | Run 5 #7772751496 | VERIFIED report of access denial; no retry |
| No fresh staging read; current staging catalog/ledger/security unknown | Run 6 #7774610333 | Current evidence boundary |
| Eight files in Git branch tree | Run 6 #7774610333 and fetched immutable source blobs | VERIFIED-IN-REPOSITORY only |

Do not describe either historical table/ledger snapshot as the current staging state. Do not use Git migration files to infer current applied migrations.

## 8. Evidence gaps and blockers for S06 / L00

| Gap ID | Gap | Evidence needed to close | Owner/dependency |
|---|---|---|---|
| BE-01 | Four ledger-to-source mappings missing | Exact immutable SQL blob/commit/PR for each historical ledger pair, or Owner decision declaring source unrecoverable | L00 / migration source owner |
| BE-02 | Current staging ledger/schema unknown | Explicitly permitted read-only connector path or Owner-provided sanitized schema/ledger artifact with timestamp and provenance | L00 / platform owner |
| BE-03 | D07 multi-offspring model absent in eight-file source inventory | Approved target child entity and per-calf genealogy contract; later separately authorized implementation/evidence | L00, S03, S04 |
| BE-04 | D01/D02 conflict in v11 automation candidate | Owner/S04 decision: reminder task must not synthesize clinical POSITIF unless Owner formally revises D01/D02 | L00 / S04 |
| BE-05 | Farmer ownership proof incomplete | Verified farmer profile and ownership/transfer contract; no text matching | S02 / S04 / L00 |
| BE-06 | Idempotency is not generalized | Actor/operation/key/fingerprint/result contract and independent replay evidence | S03 / S06 |
| BE-07 | Audit/correction coverage incomplete | Append-only audit semantics, actor attribution, D08 correction authority/approval contract | S02 / S03 / S04 |
| BE-08 | Persistence/read-back/reopen not demonstrated | Authorized synthetic staging test: mutation result, independent read-back, reload, new context/session read-back | S06 / L00 authorization |
| BE-09 | Atomicity and outbox behavior not demonstrated | Approved disposable-staging failure/rollback and duplicate-dispatch tests | S03 / S06 / L00 authorization |
| BE-10 | Scheduler installed state/identity/run log unknown | Read-only scheduler metadata and run evidence, once permitted; no invocation under this task | S03 / S02 / L00 |
| BE-11 | Backup/restore provenance unknown | Timestamped database backup metadata plus isolated restore drill/integrity proof | L00 / platform owner |
| BE-12 | Security catalog/effective grants unknown | Authoritative role, policy, function owner/search_path/EXECUTE ACL evidence | S02 / L00 |

## 9. S06 handoff — retain all 29 existing test IDs

This delta is evidence input for S06's existing master matrix. It does not replace, renumber or create the 29 test IDs.

S06 should map these explicit acceptance assertions to the existing IDs/subcases:

1. D07: one birth event with at least two offspring rows, distinct permanent calf UUIDs and two corresponding genealogy edges.
2. D07: a third offspring under the same birth event; parent event FK is non-unique in the child relation.
3. D07: no orphan calf, duplicate calf identity, duplicate per-calf genealogy edge or cross-event parentage.
4. D01/D02: due reminder does not create PKB examination/result; manual examiner action is authoritative.
5. IB: two valid same-day IB cycles on the same animal remain distinct; retries of one command do not create duplicates.
6. Persistence: returned IDs independently read back, then survive reload, fresh context and new authorized session.
7. Idempotency: same key/same fingerprint replays original result; same key/different fingerprint rejects; retry does not duplicate calf/genealogy/audit.
8. Atomicity: failed multi-entity operation leaves no partial birth/calf/genealogy/audit state (only under separately approved disposable staging test).
9. Audit/correction: actor, action, reason, timestamp, correlation, before/after are independently retrievable; ordinary confirmed-birth edit denied; authorized correction follows approval contract.
10. Negative authorization: wrong role/farmer, anon RPC, direct table update/delete and scheduler-as-clinical-actor are denied.

**Current disposition for all runtime assertions:** NOT RUN / NOT VERIFIED. S06 remains owner of the 29-ID matrix and must preserve existing IDs.

## 10. Required next actions

1. **L00:** decide whether the four historical staging ledger sources are recoverable from another authoritative archive or must be declared unrecoverable. Do not patch history from candidates.
2. **L00/S04:** resolve the v11 auto-POSITIF conflict with D01/D02 and finalize the multiple-offspring confirmation/late-calf semantics.
3. **S02:** deliver Auth/profile trigger, role and effective security provenance; the two `kibar_v71_*_staging` ledger sources are not in Run 6 inventory.
4. **L00:** provide a permitted read-only staging evidence path or sanitized catalog/ledger artifact if current runtime reconciliation is still required. Do not retry the denied connector path without authorization.
5. **S06:** consume this delta into the existing master traceability matrix and preserve all 29 test IDs; keep runtime status NOT RUN.
6. **S03:** remain source/documentation-only until L00 supplies exact provenance and the separate implementation/runtime gate.

## 11. WC04 delta completion status

| Output | Status |
|---|---|
| Eight Run 6 migration files inventoried with exact blob SHA | DONE |
| Four historical ledger versions mapped against all eight paths | DONE — zero exact matches; all four NOT RECONCILED |
| Available files separated from missing exact source | DONE |
| D07 offspring cardinality source audit | DONE — source candidates NOT SATISFIED |
| Logical contract vs persistence/read-back/idempotency/audit/correction | DONE — requirements/gaps recorded; runtime NOT VERIFIED |
| Gap list and evidence for S06 | DONE |
| Current staging schema/ledger verification | BLOCKED — Run 5 denial; Run 6 no retry |
| Runtime QA / SQL / DDL / database write | NOT AUTHORIZED; NOT PERFORMED |

**Overall status:** DOCUMENTATION DELTA DONE; BACKEND EVIDENCE CLOSURE PARTIAL / BLOCKED. The eight repository files are available, but the four historical ledger sources remain unmatched; D07 remains unsatisfied by inspected source candidates; current staging runtime state and persistence/security acceptance remain unknown or not run.

## 12. Read-only attestation

- Read GitHub Issue #38 comments #7772672349, #7775363105, #7772751496 and #7774610333.
- Read S08 crosswalk and Run 6 branch migration sources / reconciliation document.
- Wrote only this Markdown artifact to an isolated documentation branch.
- No SQL, DDL, database write, RPC, Edge Function, migration, Auth/RLS mutation, Production access/query/export, backup/restore, deployment, PR or merge.
- No attempt to retry the denied staging connector access.
- No source file was edited, renamed, reconstructed or represented as applied.
- No runtime PASS is claimed.

**Prepared by:** S03 — Backend & Database Engineer  
**Work cycle:** WC04 — Consolidation & Evidence Closure
