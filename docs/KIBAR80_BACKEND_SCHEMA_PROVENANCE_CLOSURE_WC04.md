# KIBAR Lite 8.0 — Backend Schema Gap & Migration Provenance Closure (WC04)

**Staff:** S03 — Backend & Database Engineer  
**Work Cycle:** WC04  
**Status:** DOCUMENTATION DONE; SCHEMA READINESS PARTIAL; FOUR STAGING MIGRATION PROVENANCE PAIRS REMAIN NOT RECONCILED  
**Authority:** STRICT READ-ONLY. No SQL, migration, data export, Production access, Auth/RLS mutation, deployment, or merge.

## 1. Executive result

WC04 consolidates the Owner-approved D01–D08 requirements, WC03 backend target, the S04 business cross-review, S06 traceability report, repository migration-source recovery scan, and the previously reported staging metadata snapshot.

The key conclusion is that **the target model is coherent at specification level, but it is not the verified deployed schema**. The current staging inventory is a small QA-oriented schema, not proof that the normalized target entities exist.

**D07 is not satisfied by the verified staging QA schema shape.** The staging birth record exposes one nullable `calf_qa_animal_id`; the parentage table has `qa_birth_record_id UNIQUE`. Together these structures allow at most one parentage row per birth record. The target must instead use a child table with one row per calf and a non-unique FK to the birth event.

No equivalence is inferred from a migration filename, timestamp, ledger row, related candidate SQL, or a successful source fetch. All four staging ledger entries remain **NOT RECONCILED** because the exact immutable SQL source matching each ledger version/name was not recovered in the inspected repository evidence.

## 2. Authority and evidence classification

### 2.1 Owner-approved business requirements

Owner approval #7768546915 establishes D01–D08 as the authoritative business baseline:

| Decision | Required invariant |
|---|---|
| D01 | A due PKB reminder is an administrative task, not an automatic clinical POSITIF result. |
| D02 | Manual PKB examination is the authoritative clinical result; corrections are audited. |
| D03 | Administrative birth follow-up is distinct from an actual birth event. |
| D04 | Each animal has a permanent UUID identity; external identifiers are optional aliases. |
| D05 | Farmer ownership is based on a verified profile/relationship, never name matching. |
| D06 | Every IB is its own cycle; repeated and same-day cycles may coexist. |
| D07 | One birth event may have one or more calf records. |
| D08 | A confirmed birth is locked; changes require an authorized correction workflow and audit. |

Owner approval of these business rules is **not** approval to implement, access Production, modify Supabase/Auth/RLS, or run staging writes.

### 2.2 Evidence labels used in this report

- **VERIFIED-RUNTIME-METADATA:** a fact returned by the previously recorded read-only staging metadata inventory. It does not establish hidden objects, effective grants, function bodies, or application behavior.
- **VERIFIED-IN-SOURCE:** a fact directly visible in a fetched immutable repository file/commit.
- **PROPOSED-TARGET:** a schema/workflow recommendation derived from D01–D08; not represented as deployed.
- **UNKNOWN:** the available evidence does not establish either presence or absence.
- **BLOCKED / NOT RECONCILED:** a required source, policy, catalog detail, or owner contract is missing; no substitute is accepted.

## 3. Verified staging baseline

### 3.1 Project and inventory

Previously reported staging metadata snapshot (2026-12-16; read-only):

- Project: `kibar-lite-demo-staging`
- Ref: `lziabmwnnpfzzleiujdz`
- Region: `ap-southeast-1`
- Status: `ACTIVE_HEALTHY`
- PostgreSQL: 17.x
- Public tables returned: seven; all reported RLS enabled; metadata row count 0.

| Staging table | What is verified from inventory/source evidence | What is not established |
|---|---|---|
| `profiles` | Table exists in inventory; source candidate defines auth-user-linked profile fields and role/approval columns. | Effective role policy, authoritative provisioning contract, grants, triggers, deployed definition and farmer ownership proof. |
| `kibar_qa_animals` | QA animal table exists; candidate source uses UUID PK and text farmer/location snapshots. | Production animal identity, verified farmer-profile ownership, external ID lifecycle or deployed constraint parity. |
| `kibar_qa_ib_records` | QA IB table exists; candidate source has UUID PK, actor, animal FK, JSONB payload. | Full typed IB fields, cycle invariants and exact deployed constraints. |
| `kibar_qa_pkb_records` | QA PKB table exists; candidate source has IB FK, actor and JSONB payload. | Separate reminder entity, clinical correction history, examiner authorization and typed clinical fields. |
| `kibar_qa_birth_records` | QA birth table exists; candidate source has IB FK, payload, mother UUID and one nullable calf UUID. | Multi-calf child relation, separate follow-up task, confirmation/correction controls and exact deployed function/trigger semantics. |
| `kibar_qa_animal_parentage` | QA parentage table exists; candidate source has mother/calf UUIDs and unique birth-record FK. | Multiple parentage rows per birth, cycle-level genealogy semantics, deployed RLS policy effectiveness. |
| `kibar_registration_attempts` | Table exists in inventory. | Exact schema, retention, rate-limit semantics, Auth coupling and policy/grant behavior. |

The reported zero metadata row counts are not proof that Auth users, storage objects, non-public schemas, logs, or all database objects are empty.

### 3.2 Current staging migration ledger

The four entries below are **VERIFIED-RUNTIME-METADATA** as reported in the fresh staging listing:

| Ledger version | Ledger name | Exact matching SQL source |
|---|---|---|
| `20261216080143` | `kibar_v8_fast_track_qa_core` | **NOT RECONCILED** |
| `20261216080156` | `kibar_v8_fast_track_profile_read_policy` | **NOT RECONCILED** |
| `20261216085100` | `kibar_v71_petugas_auth_staging` | **NOT RECONCILED** |
| `20261216085441` | `kibar_v71_auth_profile_trigger_staging` | **NOT RECONCILED** |

A ledger entry proves only that the migration-history metadata contains that version/name. It does not prove which SQL bytes were applied, the resulting live definitions, or that the present repository contains the exact source.

## 4. Target schema reconciliation against D01–D08

The following is the **PROPOSED-TARGET** relational model. It is a specification recommendation, not a deployed-schema claim.

| Domain | Proposed target entity / relationship | D-rule | Current staging evidence | Assessment |
|---|---|---|---|---|
| Permanent animal identity | `animals(id UUID PK)`; external aliases in `animal_identifiers`; identity changes append to `animal_identity_events` | D04 | QA animal UUID PK exists in inventory/source candidate; no proof of operational animal table semantics | PARTIAL source shape; target semantics PROPOSED |
| Verified ownership | `farmer_profiles` plus time-bounded `farmer_ownership_events`; FK from animal to verified farmer profile | D05 | QA candidate stores `farmer_name` text; no verified farmer FK in that candidate | NOT SATISFIED by candidate shape; effective staging details UNKNOWN |
| IB cycle | `inseminations(id UUID PK, animal_id FK, ib_date, actor, typed fields)`; each IB is a distinct row | D06 | QA IB row has UUID and animal FK; payload JSONB; no same-animal/date unique constraint in fetched candidate | PARTIAL; full constraints/runtime UNKNOWN |
| PKB reminder | `pkb_reminders` as task rows linked to one IB cycle; due/reconcile/idempotency keys | D01 | No separate reminder table in seven-table inventory | NOT EVIDENCED; no claim about unlisted objects |
| PKB examination | `pkb_examinations` linked to IB/reminder; manual result, examiner, exam date; correction history separate | D02 | QA PKB record exists, JSONB payload; no reminder/exam split or correction entity in inventory | PARTIAL QA placeholder only; target PROPOSED |
| Birth follow-up | `birth_followups` task entity linked to IB/reminder/exam as appropriate | D03 | No separate follow-up table in seven-table inventory | NOT EVIDENCED |
| Actual birth event | `birth_events(id UUID PK, insemination_id, mother_animal_id, reported/confirmed state)` | D03/D07/D08 | QA birth record exists, with one nullable calf FK in candidate source | PARTIAL event placeholder; cardinality deficient |
| Calf records | `birth_calves(id UUID PK, birth_event_id FK NOT UNIQUE, calf_animal_id UUID UNIQUE/FK, per-calf attributes/status)` | D07 | No separate calf child table in seven-table inventory; one calf column on birth record | **NOT SATISFIED** |
| Genealogy | One `animal_parentage` edge per calf identity; `birth_event_id`/birth reference on each edge must not be unique across the event | D04/D07 | QA parentage table exists; candidate has `qa_birth_record_id UNIQUE` | **NOT SATISFIED** for multi-calf event |
| Audit | Append-only `audit_events` / correction events in same transaction as domain mutation | D02/D08 | No audit table in seven-table inventory | NOT EVIDENCED; function/trigger catalog UNKNOWN |
| Idempotency | `idempotency_requests` with unique actor/operation/key and stored result reference | D01/D07 and command integrity | No idempotency table in seven-table inventory | NOT EVIDENCED |
| Outbox/scheduler | `outbox_events`, `scheduler_runs`; unique due-task key, lease/attempt state | D01 | No such table in seven-table inventory; prior metadata reported pg_cron available but not installed | BLOCKED/NOT EVIDENCED |
| Registration controls | `kibar_registration_attempts` | Access/security support | Table exists in inventory | Schema/security behavior UNKNOWN pending exact source and effective-policy evidence |

### 4.1 D07: required cardinality correction

**Verified current QA shape from fetched candidate SQL and staging inventory:**

- `kibar_qa_birth_records.calf_qa_animal_id` is a single nullable FK column.
- `kibar_qa_animal_parentage.qa_birth_record_id` is declared `UNIQUE`.
- The candidate `20261216113000_kibar_qa_animal_identity_genealogy.sql` repeats the same one-calf column and unique birth FK.
- The candidate `20261216150000_kibar_v8_fast_track_qa_core.sql` defines the same one-calf shape.

This is a structural cardinality cap: one birth row has one calf FK, and a birth row can be referenced by at most one parentage row. It cannot represent twins/triplets as multiple child records under one birth event.

**Required target shape (PROPOSED-TARGET):**

```text
birth_events
  id PK
  insemination_id FK
  mother_animal_id FK
  confirmation_state
  confirmed_at / confirmed_by

birth_calves
  id PK
  birth_event_id FK -> birth_events.id   -- deliberately NOT UNIQUE
  calf_animal_id FK -> animals.id         -- one permanent animal per calf
  per_calf attributes and confirmation state

animal_parentage
  id PK
  mother_animal_id FK -> animals.id
  calf_animal_id FK -> animals.id
  birth_calf_id FK -> birth_calves.id     -- unique per calf edge, not per birth event
  created_at / created_by
```

Cardinality invariants:

1. One birth event has one or more `birth_calves` rows once its confirmed calf set is complete.
2. Each calf row has exactly one permanent calf animal UUID.
3. Each calf identity has exactly one mother-parentage edge for that birth event.
4. Multiple calf rows and parentage edges may share the same `birth_event_id`.
5. A birth event must not be treated as confirmed-complete until the authorized actor has declared the calf set complete; the policy for later-added calves/partial confirmation is still an Owner decision.
6. Confirmed event/calf changes use D08 correction workflow; no ordinary update or delete bypass.

Do not solve D07 by merely removing the unique constraint from parentage while keeping a single calf FK on the birth row. The separate calf child entity is required to store multiple calf identities and per-calf attributes.

### 4.2 IB → PKB → follow-up → birth workflow

- **IB:** one immutable cycle record per insemination; never deduplicate by animal/date. Same-day cycles require a distinct event identity and explicit ordering/relationship policy.
- **PKB reminder:** scheduler creates/updates an administrative due task only. It must not write a clinical result.
- **PKB examination:** an authorized human examiner records POSITIF/NEGATIF and examination facts; correction is a separate audited operation.
- **Follow-up:** administrative follow-up is its own task/state and cannot create an actual birth.
- **Birth event:** a report/actual event linked to the relevant IB and mother identity.
- **Calves:** one row per calf, all children of the same birth event; each calf receives a permanent animal UUID when the authorized workflow confirms it.
- **Genealogy:** parentage edge per calf; the same mother may have many calves and a calf may later become a mother in another birth event.
- **Audit/idempotency:** domain mutation, idempotency result and audit event commit atomically. Notifications are emitted after commit through an outbox; retry must not duplicate domain rows.

### 4.3 Audit, correction, idempotency and scheduler boundary

**PROPOSED-TARGET:**

- Append-only audit records include actor, action, entity, entity ID, timestamp, correlation/request ID, reason, and before/after representation or immutable diff.
- D02 examination corrections preserve original result and record the authorized correction as a new event; no silent overwrite.
- D08 confirmed-birth corrections require explicit correction request, reason, authority/approval policy, before/after values and audit evidence.
- Idempotency key uniqueness is scoped to actor + command/operation + key; same key/same request returns the original committed result, while same key/different payload is rejected.
- Scheduler has a separate least-privilege SYSTEM identity and cannot inherit clinical examination, birth confirmation or correction permissions.
- Due-task generation uses deterministic business-date/timezone rules, catch-up windows, leases and idempotency. Scheduler implementation choice and calendar parameters remain TBD.

No runtime evidence currently verifies these behaviors in staging.

## 5. Four staging migration provenance gaps

### 5.1 Search/recovery method and limits

The repository recovery record `docs/MIGRATION_SOURCE_RECOVERY_SCAN.md` (blob `149430a29a03920464cd41bf6af37c807ab3d2be`) documents:

- Selected v8/historical branch tree scans, including RC1 and `demo/v8-staging-reconciliation`.
- Additional branch/commit tree scans and PR changed-file inventories for PRs #25, #26, #27, #28, #30, #33, #34 and #35.
- Exact-name code/commit/PR searches described in that scan.
- No exact source recovered for the six separately identified Production migration entries.
- No exact source found for the four staging ledger pairs in the additional exact-name default-branch code searches performed for WC04.

The GitHub code-search connector searches the default branch only. The branch/PR recovery scan broadens evidence, but it cannot rule out deleted refs, forks, inaccessible repositories, local-only files, or external archives. Therefore the result is “not recovered in inspected evidence,” not a universal claim that the source never existed.

### 5.2 Per-entry reconciliation

| Ledger entry | WC04 exact-source result | Related candidate(s) | Closure status / reason |
|---|---|---|---|
| `20261216080143 / kibar_v8_fast_track_qa_core` | No exact version/name SQL file recovered | `20261216150000_kibar_v8_fast_track_qa_core.sql`, blob `ac068643c71543e52878bc8f5c2c559f31180502` | **NOT RECONCILED.** Candidate differs in timestamp/version; similarity of name/content is not proof of the bytes applied. |
| `20261216080156 / kibar_v8_fast_track_profile_read_policy` | No exact source recovered | No exact file/blob identified in inspected refs | **NOT RECONCILED.** Effective policy definitions/grants also not verified from catalog. |
| `20261216085100 / kibar_v71_petugas_auth_staging` | No exact source recovered | No exact file/blob identified in inspected refs | **NOT RECONCILED.** Requires S02 source/provisioning/security contract and exact staging source. |
| `20261216085441 / kibar_v71_auth_profile_trigger_staging` | No exact source recovered | No exact file/blob identified in inspected refs | **NOT RECONCILED.** Trigger/function source, ownership, search_path and grants are unknown. |

### 5.3 Related source artifacts — not accepted as ledger provenance

These files are **VERIFIED-IN-SOURCE**, but are not exact matches for the four ledger versions:

| Candidate artifact | Blob SHA | Why it is not a ledger match |
|---|---|---|
| `20261216100000_kibar_animal_identity_genealogy_v8.sql` | `06c827009ab4f7016a749db13420a51b766b3ff0` | Operational identity/genealogy candidate. Different timestamp/name and different scope from the four staging ledger entries. Not evidence of a staging ledger migration. |
| `20261216113000_kibar_qa_animal_identity_genealogy.sql` | `7c8e564ae782f385d5c8ef08980e2b54ce350b9f` | QA identity/genealogy candidate. It adds one calf FK and unique birth parentage reference; it is not exact source for any of the four ledger pairs. |
| `20261216150000_kibar_v8_fast_track_qa_core.sql` | `ac068643c71543e52878bc8f5c2c559f31180502` | QA-core candidate with one calf per birth row; timestamp differs from ledger version `20261216080143`. Not accepted as the exact applied source. |

**No source was renamed, reconstructed, or substituted. No migration success/application claim is made.**

## 6. Verified / proposed / unknown / blocked register

| Item | Classification | Evidence / consequence |
|---|---|---|
| Owner D01–D08 | VERIFIED — OWNER APPROVED | Owner comment #7768546915. |
| Staging project identity/status and seven public tables | VERIFIED-RUNTIME-METADATA (historical snapshot) | Parallel Engineer Run 4 #7771058254; not a fresh WC04 database inspection. |
| Four staging migration ledger version/name rows | VERIFIED-RUNTIME-METADATA (historical snapshot) | Run 4 #7771058254. |
| All seven listed tables RLS-enabled | VERIFIED-RUNTIME-METADATA | Does not establish effective policies or grants. |
| QA birth single-calf structure | VERIFIED-IN-SOURCE; staging column inventory reported | Candidate SQL blobs; staging inventory described in Run 4. |
| QA parentage birth FK unique | VERIFIED-IN-SOURCE | Candidate SQL blobs; incompatible with multiple parentage edges per birth event. |
| D07 target child table `birth_calves` | PROPOSED-TARGET | Required to support one-to-many calves. Not verified deployed. |
| Separate PKB reminder and manual examination | PROPOSED-TARGET | D01/D02 requirement; no reminder table in visible seven-table inventory. |
| Separate birth follow-up and actual birth | PROPOSED-TARGET | D03 requirement; no follow-up table in visible inventory. |
| Verified farmer ownership relation | PROPOSED-TARGET / UNKNOWN in staging | QA candidate uses farmer name text; effective staging schema/policies not fully inspected. |
| Audit/idempotency/outbox/scheduler tables | PROPOSED-TARGET / NOT EVIDENCED | No such tables in seven-table inventory. Other schemas/catalog objects not established. |
| Effective RLS policies, grants, role memberships | UNKNOWN / BLOCKED | RLS enabled is insufficient; no catalog query or exact migration sources. |
| Auth/profile trigger and `register-staff` trust boundary | BLOCKED — S02 dependency | Do not infer safety from function/table names or metadata status. |
| Exact SQL source for each of four ledger entries | BLOCKED — NOT RECONCILED | No exact source blob matched. |
| Runtime D01–D08 tests | NOT RUN | S06 report #7772281759; no PASS/FAIL inferred. |

## 7. Database implementation dependencies and required closure order

The following must be completed before implementation can be considered safe:

1. **L00/source owner — migration provenance package:** provide exact immutable SQL blobs/commit SHAs/PR references for all four staging ledger versions, or explicitly declare them unrecoverable and authorize a separate clean-room staging rebuild plan. Do not repair migration history by guessing.
2. **L00 — target architecture freeze:** approve the normalized target entity boundaries and migration order, including D07's `birth_events` 1:N `birth_calves` model. This document is a proposal, not the approval itself.
3. **L00/S04 — unresolved business semantics:** PKB and birth intervals; timezone/date arithmetic; NEGATIF follow-up; same-day IB ordering vs retry; later IB supersession; partial/multiple calf completion and late calf addition; per-calf vs event-level confirmation.
4. **L00/S02 — authorization contract:** map examiner, reporter, confirmer, correction approver, farmer verifier and SYSTEM scheduler to explicit roles/actions; settle second-person approval; provide authoritative provisioning and ownership verification contracts.
5. **S02 — security evidence:** exact definitions for profile triggers and registration function; effective table/sequence grants, RLS policies, function owner, SECURITY DEFINER search_path, EXECUTE ACLs and trust boundary. Metadata-only RLS-enabled status is insufficient.
6. **S03 — schema source freeze:** after dependencies 1–5, produce a deterministic migration dependency graph and exact source-to-ledger reconciliation. Do not alter deployed ledger or schema under this read-only task.
7. **S06 — acceptance mapping:** ensure explicit tests for one birth event with multiple calves, multiple genealogy edges, duplicate/idempotent confirmation, per-calf correction and D08 bypass denial; runtime remains NOT RUN until separately authorized.
8. **S01/S05 — application contract:** staging-only endpoint/credentials and UI payloads must map to the frozen backend contract; no Production literals for client QA.
9. **L00 — separate implementation gate:** any staging DDL/data test requires a new, narrowly scoped written authorization, a verified backup/restore plan and synthetic-only test dataset. This WC04 dispatch does not grant that authorization.

## 8. Specific S06 traceability recommendations

S06 reports 29 test IDs in its WC03 matrix; all are NOT RUN. The following D07/backend cases must be explicit acceptance subcases (test IDs should be assigned by S06, not invented here):

- One birth event with two calves, each with a distinct permanent animal UUID.
- Same birth event with three calves; all child rows and genealogy edges persist.
- Reject a duplicate calf identity or duplicate parentage edge for the same calf.
- Ensure the birth-event FK is not unique in the calf child table or per-calf parentage reference.
- Retrying the same confirmation idempotency key returns the original result without another calf/parentage row.
- Same key with a different payload is rejected.
- Incomplete calf set remains pending until the authorized completion rule is satisfied.
- Confirmed event cannot be edited through ordinary update; correction path records reason, actor, approval and before/after audit.
- Cross-role/cross-farmer reads and writes are denied unless a verified ownership/assignment relation permits them.
- PKB reminder generation never creates or changes a clinical examination result.

These are acceptance expectations only. No test was run and no PASS is claimed.

## 9. WC04 closure status

| Deliverable criterion | Status |
|---|---|
| Compare target schema with D01–D08 | DONE — specification and evidence matrix included |
| Reconcile IB, PKB reminder/exam, follow-up, birth, calves, genealogy, audit and idempotency | DONE — target/current gap register included |
| Explicit D07 one-to-many analysis | DONE — current structural cap and target model documented |
| Target vs verified staging schema matrix | DONE — inventory/source limitations called out |
| Close four migration provenance gaps using exact source | BLOCKED — no exact source matched |
| Document all four gaps with evidence and next dependency | DONE |
| Separate VERIFIED / PROPOSED / UNKNOWN / BLOCKED | DONE |
| Runtime validation / schema changes | NOT AUTHORIZED; NOT PERFORMED |

**Overall:** WC04 documentation is complete. The schema/provenance closure is **PARTIAL / BLOCKED**. Four ledger-to-source pairs remain NOT RECONCILED. D07 remains unsatisfied by the verified QA schema shape. No implementation readiness or runtime success is claimed.

## 10. Evidence references

- Owner D01–D08 approval: Issue #38 comment #7768546915.
- Parallel Engineer Run 4 staging metadata: Issue #38 comment #7771058254.
- S03 WC03 blueprint: Issue #38 comment #7772172232; file `docs/KIBAR80_BACKEND_DATABASE_BLUEPRINT_WC03.md`, commit `0e97603ba4fbd7441051ad80ca0d069477b7d8af`, blob `6e461b4b14dd115cd65306f07e72b0d30e314eaf`.
- S04 business cross-review: Issue #38 comment #7772190066.
- S06 master traceability: Issue #38 comment #7772281759.
- Recovery scan: `docs/MIGRATION_SOURCE_RECOVERY_SCAN.md`, blob `149430a29a03920464cd41bf6af37c807ab3d2be`.
- Candidate operational identity/genealogy SQL: blob `06c827009ab4f7016a749db13420a51b766b3ff0`.
- Candidate QA identity/genealogy SQL: blob `7c8e564ae782f385d5c8ef08980e2b54ce350b9f`.
- Candidate QA core SQL: blob `ac068643c71543e52878bc8f5c2c559f31180502`.

## 11. Read-only attestation

For WC04, only GitHub Issue #38 comments and repository documentation/migration source files were read. The only repository write in this task is this Markdown document on an isolated documentation branch.

- No Production connection, query, export or operational data access.
- No Supabase SQL, catalog query, RPC, migration, transaction or database write.
- No Auth provisioning/action, RLS/policy/grant mutation or Edge Function invocation.
- No backup/restore, deployment, application configuration change, PR, merge or main-branch update.
- No migration file was fabricated, renamed, edited or represented as applied.
- Staging evidence is explicitly attributed to the prior read-only snapshot; no fresh runtime verification is claimed.

**Prepared by:** S03 — Backend & Database Engineer  
**Work Cycle:** WC04
