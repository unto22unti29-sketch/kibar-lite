
# KIBAR80 Backend & Database Blueprint — Work Cycle 03

**Staff:** S03 — Backend & Database Engineer  
**Project:** KIBAR Lite 8.0  
**Status:** DESIGN BLUEPRINT — review required; not an implementation specification freeze  
**Authority:** Owner-approved business decisions D01–D08 (L00 comment #7768546915)  
**Safety:** STRICT READ-ONLY. No Production access, SQL execution, migration, RPC invocation, transaction, Auth mutation, backup, restore, or configuration change was performed.

---

## 1. Executive summary

This document defines a proposed normalized backend/data model for a clean KIBAR Lite 8.0 rebuild. It is a target design, not a statement about the schema currently deployed.

Governing invariants:

1. Every animal has one immutable internal UUID. Ear tags and registration numbers are optional, scoped external identifiers.
2. Farmer ownership is a verified relationship to a farmer profile. Names, phone strings, village, and district are not proof of ownership.
3. Every IB is a distinct insemination cycle, including multiple IBs for one animal on the same date.
4. A PKB reminder is an administrative task; a PKB examination is a clinical event. Scheduler execution must never create POSITIF or NEGATIF.
5. A birth follow-up is a task; an observed birth report and its confirmation are separate business events.
6. One birth event has one-to-many calf rows. Each calf receives its own permanent animal UUID.
7. Confirmed birth and genealogy changes require controlled, reasoned, audited correction—not ordinary edits.
8. Every write operation is authorized server-side, atomic, idempotent, and auditable.

**Recommended architecture:** browser reads use RLS-protected views or narrowly scoped read APIs. Business writes use a small set of authenticated PostgreSQL RPC commands (or a trusted backend that calls the same transactional domain layer). Do not expose unrestricted table writes for core livestock events. Edge Functions are reserved for external integrations, scheduled dispatch, and non-transactional orchestration; they are not a substitute for database constraints or row authorization.

---

## 2. Evidence baseline and confidence labels

### 2.1 Owner business decisions

L00 approved D01–D08 in [Issue #38 comment #7768546915](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768546915). S04's decision register is [comment #7768876552](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768876552).

| Decision | Binding design implication |
|---|---|
| D01 — PKB reminder, not auto-result | Reminder/task storage and clinical examination storage must be separate. |
| D02 — Manual PKB authoritative | Clinical result requires authorized examination; correction is versioned/audited. |
| D03 — Follow-up separate from actual birth | Reminder/follow-up never creates a birth event or calf. |
| D04 — Permanent animal identity | Internal UUID is canonical; no name/location auto-matching. |
| D05 — Verified farmer ownership | Farmer access derives from verified profile relation; unassigned records are withheld from farmer scope. |
| D06 — Every IB is its own cycle | No uniqueness on (animal, date) that collapses same-day IBs. Downstream records point to exact IB UUID. |
| D07 — One birth event, multiple calves | Separate birth-event parent and child calf rows; one-to-many cardinality. |
| D08 — Confirmed birth locked; controlled correction | Protected confirmed facts require privileged correction workflow with immutable before/after audit. |

Open business parameters are deliberately not invented: PKB and birth-follow-up intervals, timezone/calendar arithmetic, overdue threshold, NEGATIF follow-up, same-day IB ordering tie-breaker, farmer verification source, role/approval matrix for corrections, external-ID uniqueness scope, and audit retention/access.

### 2.2 Repository and staging evidence

**VERIFIED-IN-SOURCE**
- Owner-designated reference commit: 1afec92eca0878a9a9cc16353babbc360757c4f3. Frontend source includes operational tables such as profiles, inseminations, pkb_records, birth_records, kibar_villages, kibar_audit_logs, kibar_repair_queue, and kibar_spam_items. Source configuration is not proof of deployed runtime.
- Proposed identity/genealogy source: [20261216100000_kibar_animal_identity_genealogy_v8.sql](https://github.com/unto22unti29-sketch/kibar-lite/blob/demo/v8-staging-reconciliation/supabase/migrations/20261216100000_kibar_animal_identity_genealogy_v8.sql), blob 06c827009ab4f7016a749db13420a51b766b3ff0.
- Proposed QA identity/genealogy source: [20261216113000_kibar_qa_animal_identity_genealogy.sql](https://github.com/unto22unti29-sketch/kibar-lite/blob/demo/v8-staging-reconciliation/supabase/migrations/20261216113000_kibar_qa_animal_identity_genealogy.sql), blob 7c8e564ae782f385d5c8ef08980e2b54ce350b9f.
- Proposed QA-core source: [20261216150000_kibar_v8_fast_track_qa_core.sql](https://github.com/unto22unti29-sketch/kibar-lite/blob/demo/v8-staging-reconciliation/supabase/migrations/20261216150000_kibar_v8_fast_track_qa_core.sql), blob ac068643c71543e52878bc8f5c2c559f31180502.
- Migration source recovery record: [MIGRATION_SOURCE_RECOVERY_SCAN.md](https://github.com/unto22unti29-sketch/kibar-lite/blob/demo/v8-staging-reconciliation/docs/MIGRATION_SOURCE_RECOVERY_SCAN.md), blob 149430a29a03920464cd41bf6af37c807ab3d2be.

**VERIFIED-RUNTIME — staging metadata only, read-only**
- Staging project: kibar-lite-demo-staging, ref lziabmwnnpfzzleiujdz, region ap-southeast-1, status ACTIVE_HEALTHY, PostgreSQL 17.12.0.002.
- Current migration ledger has four entries: 20261216080143, 20261216080156, 20261216085100, 20261216085441.
- Seven public tables were listed: profiles, kibar_qa_animals, kibar_qa_ib_records, kibar_qa_pkb_records, kibar_qa_birth_records, kibar_qa_animal_parentage, kibar_registration_attempts. All report RLS enabled and zero rows in metadata listing.
- QA schema has a single nullable calf_qa_animal_id on each QA birth row and a unique qa_birth_record_id on parentage. This shape does not implement D07's one-birth-to-many-calves relationship.
- Extension metadata reports pg_cron available but installed_version=null; scheduler activation is not established. Installed metadata includes pgcrypto 1.3, uuid-ossp 1.1, pg_stat_statements 1.11, and supabase_vault 0.3.2.
- Edge Function metadata lists register-staff ACTIVE v1 with verify_jwt=false; it is not a livestock domain endpoint. Its source SHA-256 was recorded in WC02 as ef8c00e05b911b1be6103907223c689bad9fc4df655948ccc04a35800feecdb1. It was not invoked.

**HISTORICAL-EVIDENCE:** staging metadata and branch artifacts are time-bound. A source file existing in a branch does not prove it was applied to staging or Production. The older reconciliation document's “empty staging” statement is stale relative to the fresh seven-table/four-ledger metadata.

**NOT RECONCILED:** exact SQL provenance for all four current staging ledger versions. See Section 10.

---

## 3. Target logical schema

The names below are proposed logical names. They are not deployed objects. Use UUID primary keys for domain entities, timestamptz for event/audit timestamps, and date for business dates where the Owner confirms date-only semantics.

### 3.1 Identity, profile, and ownership

| Proposed table | Key columns / constraints | Purpose |
|---|---|---|
| profiles | id UUID PK REFERENCES auth.users(id) ON DELETE RESTRICT; role; approval_status; phone; full_name; work_district | Application identity and role/approval projection. No password/credential data. |
| farmer_profiles | id UUID PK; profile_id UUID UNIQUE FK profiles; verification_status; verified_at; verified_by FK profiles; verification_source_ref | Explicit verified farmer identity; one farmer account maps to one farmer profile unless Owner approves another model. |
| farmer_ownership_events | id UUID PK; animal_id FK; from_farmer_profile_id nullable FK; to_farmer_profile_id FK; event_type; actor_id FK; reason; occurred_at | Append-only ownership assignment/transfer history. |
| animals | id UUID PK DEFAULT gen_random_uuid(); farmer_profile_id nullable FK; created_by FK; lifecycle_status; created_at; updated_at; archived_at nullable | Permanent canonical animal identity. UUID never changes or gets reused. |
| animal_identifiers | id UUID PK; animal_id FK; identifier_type; issuer/scope; identifier_value; valid_from/to; created_by; UNIQUE(issuer, identifier_type, identifier_value) where scope semantics approved | Ear tag, registration number, legacy code. External IDs may change and may be absent. |
| animal_identity_events | id UUID PK; animal_id FK; event_type; before/after JSONB allowlisted; reason; actor_id; created_at; correlation_id | Audited alias/merge/split/identity corrections. No automatic fuzzy identity matching. |

**Ownership invariant:** a Peternak-visible animal must have a non-null farmer_profile_id whose farmer profile is VERIFIED and whose profile_id = auth.uid(). An unassigned/pending animal is not visible to a Peternak. Staff assignment must reference an existing verified farmer profile and record the acting staff separately. Do not use farmer_name or phone text as authorization.

### 3.2 Reference geography

| Proposed table | Key columns / constraints | Purpose |
|---|---|---|
| kibar_districts | id UUID PK; code; name; active | Controlled district reference. |
| kibar_villages | id UUID PK; district_id FK; code; name; administrative_type; active; UNIQUE(district_id, normalized_name/code) | Controlled village list; avoids free-text filter inconsistencies. |

Migration from legacy text district/village must preserve original values as migration evidence until reviewed; do not guess mappings.

### 3.3 Insemination and clinical PKB

| Proposed table | Key columns / constraints | Purpose |
|---|---|---|
| inseminations | id UUID PK; animal_id FK animals; farmer_profile_id FK nullable; created_by FK profiles; ib_date/date or ib_at/timestamptz per Owner decision; district_id/village_id FK; source_snapshot JSONB allowlisted; dam_type; dam_age_years numeric CHECK >=0; bull; batch; cycle_sequence nullable | One row = one IB cycle. No unique(animal_id, ib_date). |
| pkb_examinations | id UUID PK; insemination_id FK; examined_at; result CHECK IN (POSITIF, NEGATIF); examiner_profile_id FK; created_by; notes; corrected_from_id nullable self-FK; created_at | Clinical result entered only by authorized examiner after actual examination. Multiple examinations can exist if business policy permits; do not impose one-result-per-IB until Owner decides. |
| pkb_examination_corrections | id UUID PK; examination_id FK; old/new result; reason; requested_by; approved_by nullable; created_at | Controlled correction record. Preserve original examination event; no silent overwrite. |

### 3.4 Reminder and follow-up (not clinical facts)

| Proposed table | Key columns / constraints | Purpose |
|---|---|---|
| pkb_reminders | id UUID PK; insemination_id FK; due_at; rule_version; status; generated_at; completed_by_exam_id nullable FK; cancelled_reason; superseded_by nullable self-FK; unique(insemination_id, reminder_kind, rule_version) | Administrative PKB reminder lifecycle. No clinical result column. |
| birth_followups | id UUID PK; insemination_id FK; due_at; rule_version; status; generated_at; reported_birth_event_id nullable FK; cancelled/superseded metadata | Administrative birth follow-up. It must never create a birth event/calf. |

D01/D03 interval arithmetic remains a configuration contract pending Owner parameters: timezone, date/time basis, calendar-month semantics, overdue threshold, weekend/holiday policy and rule version. The worker can only create/update task rows.

### 3.5 Birth event, calves, and genealogy (D07)

| Proposed table | Key columns / constraints | Purpose |
|---|---|---|
| birth_events | id UUID PK; insemination_id FK; mother_animal_id FK animals; observed_birth_at/date; report_status; confirmation_status; reported_by FK; confirmed_by FK nullable; confirmed_at nullable; created_at; correction_version | One observed birth event. Do not put a single calf FK here. |
| birth_calves | id UUID PK; birth_event_id FK; calf_animal_id UUID UNIQUE FK animals; calf_name_snapshot; sex nullable/check; per_calf_status; created_at; UNIQUE(birth_event_id, calf_animal_id) | One row per calf; one birth event can have N rows. |
| animal_parentage | id UUID PK; mother_animal_id FK animals; calf_animal_id UNIQUE FK animals; birth_event_id FK; created_at; created_by FK; CHECK(mother_animal_id <> calf_animal_id); UNIQUE(birth_event_id, calf_animal_id) | Genealogy edge. One calf cannot silently acquire multiple biological birth parents; multiple calves may share one birth_event_id. |
| birth_correction_requests | id UUID PK; birth_event_id FK; requested_changes JSONB allowlisted; reason; requested_by; approved_by; status; resolved_at | Privileged D08 correction process; final changes and genealogy reconciliation occur atomically. |

**Critical D07 cardinality:** birth_events 1-to-many birth_calves; each birth_calves.calf_animal_id references a permanent animals.id; each calf has one parentage edge. Do not use UNIQUE(birth_event_id) on calf/parentage. Do not use a boolean twins flag as a substitute for child rows.

A reported but unconfirmed event must not mint confirmed calf identity or parentage. Confirmation should create the calf animal rows and parentage rows in one transaction. If a single event can be partially confirmed calf-by-calf, the Owner must decide whether confirmation is event-level or per-calf; until then, model event status and per-calf status separately without auto-confirmation.

### 3.6 Reliability, audit, and asynchronous work

| Proposed table | Key columns / constraints | Purpose |
|---|---|---|
| audit_events | id UUID PK; actor_id nullable FK; actor_role_snapshot; action; entity_type/id; occurred_at; source; reason; correlation_id; idempotency_request_id nullable; before/after allowlisted JSONB | Append-only business/security audit. |
| idempotency_requests | id UUID PK; actor_id; operation; idempotency_key; request_hash; status; response_reference; created_at/completed_at; UNIQUE(actor_id, operation, idempotency_key) | Deduplicate client retries and concurrent requests. |
| outbox_events | id UUID PK; event_type; aggregate_type/id; payload allowlisted; created_at; available_at; attempts; status; processed_at; last_error_code | Reliable post-commit scheduler/notification dispatch. |
| scheduler_runs | id UUID PK; job_name; rule_version; started_at; finished_at; status; counts; error_code; correlation_id | Job-level observability without storing sensitive payloads. |
| record_correction_events | id UUID PK; entity_type/id; reason; old/new allowlisted values; actor/approver; created_at; correlation_id | Explicit correction history where domain audit needs a typed workflow. |

Do not store full request bodies, Auth tokens, secret values, or unrestricted row snapshots in audit/outbox payloads. Define retention and privileged read access with L00.

---

## 4. PK, FK, CHECK, UNIQUE and index design

### 4.1 Referential rules
- Use ON DELETE RESTRICT for animals, IB cycles, PKB exams, birth events/calves, ownership history and audit-referenced entities. Domain records are archived/corrected, not cascaded away.
- Use ON DELETE CASCADE only for disposable idempotency/outbox child data where retention policy explicitly allows it; never cascade from a farmer/profile to livestock history.
- All domain FKs should be indexed on referencing columns where joins/deletes/authorization predicates need them.
- Avoid circular FK dependencies between birth event and follow-up; keep follow-up's reported event FK nullable and update after event creation in one command.
- Use CHECK constraints for nonnegative age, valid enumerations/status transitions where feasible, event chronology, non-self parentage and required fields.
- Prefer typed columns for searchable/validated domain facts. JSONB only for allowlisted snapshots/metadata, not as a replacement for core columns.

### 4.2 Candidate indexes
1. animals(farmer_profile_id, lifecycle_status) — farmer ownership lists.
2. animal_identifiers(issuer, identifier_type, identifier_value) UNIQUE — scoped external ID lookup.
3. inseminations(animal_id, ib_date DESC, created_at DESC) — animal cycle history; not unique.
4. inseminations(farmer_profile_id, ib_date DESC) — farmer/staff filters.
5. pkb_examinations(insemination_id, examined_at DESC).
6. Partial index on pkb_reminders(due_at) for statuses DUE/OVERDUE.
7. Partial index on birth_followups(due_at) for pending/overdue statuses.
8. birth_events(mother_animal_id, observed_birth_at DESC).
9. birth_calves(birth_event_id), birth_calves(calf_animal_id) UNIQUE.
10. animal_parentage(mother_animal_id); animal_parentage(calf_animal_id) UNIQUE.
11. audit_events(entity_type, entity_id, occurred_at DESC); audit_events(actor_id, occurred_at DESC).
12. outbox_events(status, available_at) partial index for pending dispatch.
13. idempotency_requests(actor_id, operation, idempotency_key) UNIQUE.

Validate query plans and workload using synthetic staging data before adding every proposed index. Avoid duplicate indexes already implied by UNIQUE/PK constraints.

---

## 5. Backend/API command contract

The contract below is proposed. Names/signatures are logical API operations, not evidence that these functions currently exist.

| Command | Input | Atomic writes | Authorization / validation |
|---|---|---|---|
| animal.create | verified farmer reference (or pending assignment), animal attributes, idempotency key | animals + identity event + audit + outbox | Staff role; farmer reference must be verified; UUID generated server-side. |
| animal.assign_owner | animal UUID, farmer_profile UUID, reason | ownership event + current owner projection + audit | Authorized staff/admin; farmer must be VERIFIED; no free-text ownership. |
| ib.create_cycle | animal UUID, IB date/time, controlled location IDs, facts, idempotency key | insemination + audit + reminder/follow-up scheduling event | Approved staff; animal accessible; every call creates a distinct cycle; duplicate retry returns same result. |
| pkb_reminder.reconcile | cycle UUID or scheduler batch/rule version | reminder row status/due changes + audit/outbox | Trusted scheduler or authorized staff; never accepts a clinical result. |
| pkb_examination.record | exact IB UUID, exam time, POSITIF/NEGATIF, idempotency key | examination + reminder completion/reconciliation + audit | Approved examiner role; actual examination facts required; exact cycle relationship checked. |
| pkb_examination.correct | examination UUID, corrected fields, reason, approval evidence | correction event + versioned result + audit | Privileged role/approval; preserve original and reason. |
| birth_followup.reconcile | IB UUID or scheduled batch/rule version | follow-up task only + audit/outbox | Trusted scheduler; must not create birth/calf. |
| birth.report | IB UUID, observed event date/time, mother UUID, reporter, calf observations (may be partial) | birth event + per-calf reported rows + audit | Authorized reporter; mother must match exact IB animal; no confirmed calf identity unless confirmation step. |
| birth.confirm | birth event UUID, selected reported calf rows, idempotency key | confirmation state + N animal UUIDs + N birth_calves + N parentage edges + audit/outbox | Authorized confirmer; row lock; all FK/ownership/chronology checks; one transaction. |
| birth.correct_confirmed | event UUID, proposed correction, reason, approval | correction event + revised projections/parentage + audit/outbox | Privileged correction route only; ordinary update rejected; preserve before/after. |
| animal.history.read | animal UUID, cursor/filter | read only | RLS enforces ownership/staff scope; return cycle, PKB, birth and genealogy by UUID. |

### 5.1 Response and failure semantics
- Every command returns a stable domain result identifier and correlation ID; do not equate HTTP 200/toast with persistence proof.
- On retry with the same idempotency key and same canonical request hash, return the original committed result.
- Same key with different request hash returns conflict; never reuse key for a different payload.
- A failed transaction must leave no partial animal/IB, no partial confirmed birth/calves/parentage, and no success audit event. A failure audit may be recorded separately only if it does not claim the business write committed.
- Client validation improves UX; server validation and DB constraints remain authoritative.
- Return safe error codes (validation, forbidden, conflict, not found, retryable) without SQL, secrets, PII, or internal stack traces.

### 5.2 Persistence evidence standard
A write is considered persisted only after: (1) command returns committed ID, (2) independent read-back by authorized scope finds the row and expected relationships, and (3) a fresh session/context read confirms it remains. For birth confirmation, verify event, every calf, parentage, and audit references. A source INSERT statement or success toast alone is not proof.

---

## 6. Triggers, functions, RPC, Edge Functions and trust boundaries

### 6.1 Database triggers — narrow responsibilities
Recommended trigger use:
- set_updated_at for mutable projection rows.
- append-only audit trigger for protected domain tables, using allowlisted fields and transaction correlation context.
- reject UPDATE/DELETE on immutable event/audit rows except through privileged correction functions.
- guard confirmed birth protected fields against ordinary mutation.
- enforce cross-row invariants only where a trigger is the clearest safe mechanism.

Do not hide multi-entity business workflows in a chain of side-effect triggers that mint calves, create parentage and update reminders without an explicit command contract. Prefer one domain RPC transaction with explicit ordered writes; triggers are guardrails, not orchestration.

### 6.2 Functions/RPC
- Place privileged implementation functions in a non-exposed schema (for example app_private) and expose only thin, explicitly granted RPC wrappers.
- Every write RPC derives actor from auth.uid(); never trust client-supplied actor, role, owner, approval, confirmation timestamp, or calf UUID.
- Check profile approval and role on every command, then check record-level scope and verified ownership.
- Revoke EXECUTE from PUBLIC and anon; grant only exact signatures to required roles.
- For SECURITY DEFINER: dedicated least-privilege owner, fixed safe search_path, fully schema-qualified object references, no unsafe dynamic SQL, explicit role/ownership checks, no broad grants. Do not copy candidate SET search_path=public,pg_temp without security review.
- Keep read functions separate from write commands and paginate/limit every list.

### 6.3 RLS and role model
| Role | Proposed scope |
|---|---|
| SUPERADMIN | Global administration; privileged access is explicit and audited. |
| ADMIN | Project/business scope as defined by Owner; not implicitly equivalent to service_role. |
| PETUGAS | Assigned work district/authorized operational scope; actor remains attributed on every event. |
| PETERNAK | Only animals and downstream records linked to the authenticated, VERIFIED farmer profile. |
| anon | No access to private profile, livestock, registration attempts, audit or domain RPCs. |

Enable RLS on every exposed table and view. Add policies for SELECT with role and row-scope checks. Revoke direct INSERT/UPDATE/DELETE on core domain tables from browser roles; writes go through narrowly granted RPC. Test both positive and negative access. RLS-enabled alone is not proof of safe policies. Views must use invoker semantics or be explicitly reviewed for owner bypass.

### 6.4 Edge Functions
Use Edge Functions only where server-side secrets or external APIs are required: WhatsApp/notification delivery, external webhook verification, scheduled worker dispatch if chosen. Domain transactions stay in PostgreSQL RPC or a trusted backend using one database transaction.

- Require JWT for user-scoped endpoints unless there is a documented, independently authenticated machine-to-machine design.
- For webhooks, verify provider signature and replay window; do not treat CORS/Origin as authentication.
- Never expose service-role keys to browser.
- Validate payload and scope before invoking RPC; use service-role only in trusted server execution.
- Log correlation IDs and safe error codes, not tokens or payload PII.
- Current staging register-staff has verify_jwt=false and is a registration/auth path, not the desired domain API. Its security is a separate S02 gate; do not reuse it as a template.

### 6.5 Trust boundary diagram

    Browser / UI
      | user JWT; untrusted payload; idempotency key
      v
    RLS-protected read API + narrow authenticated RPC
      | auth.uid() + profile approval + row scope
      v
    PostgreSQL domain transaction
      | constraints + FK + atomic audit + outbox
      +------> audit_events (append-only)
      +------> outbox_events (post-commit dispatch)
                      |
                      v
            Trusted worker / Edge Function
                      |
               provider signature/API
                      v
          WhatsApp / external notification

---

## 7. Atomicity, idempotency, audit, scheduler and correction

### 7.1 Idempotency contract
For each mutating command require a client-generated high-entropy idempotency key scoped to actor and operation. Persist a canonical request hash and status under a unique constraint. Acquire the unique row before domain writes; handle concurrent conflicts by returning the already committed result or a retryable in-progress state. A different request hash for the same key is a hard conflict.

Use additional domain uniqueness where justified:
- one parentage edge per calf;
- one reminder per IB + reminder kind + rule version;
- unique external animal identifier within issuer/type/scope;
- no unique IB-per-animal-per-day constraint;
- no unique birth-event-per-IB until Owner confirms that cardinality.

### 7.2 Atomic business transactions
- IB command: idempotency claim → validate actor/animal/verified farmer → create IB cycle → create due task/outbox intent → audit → commit.
- PKB examination: idempotency claim → validate exact IB and examiner → insert clinical exam → reconcile only related reminder → audit → commit.
- Birth confirmation: lock event and reported calf rows → validate mother/IB/actor → mint one UUID per confirmed calf → insert birth_calves and parentage edges → mark confirmed → audit/outbox → commit.
- Correction: authorize request/approval → lock affected entities → record before snapshot → update permitted fields/links → validate genealogy and dependent records → append correction/audit → outbox → commit.

No external network call belongs inside a database transaction. Notifications are dispatched from outbox after commit and retried safely.

### 7.3 Audit trail
Audit at minimum:
- actor ID, role snapshot, source/channel, event timestamp;
- entity type/UUID and command/correlation/idempotency IDs;
- action, reason, before/after allowlisted values;
- approval actor where required;
- rule version and scheduler run for generated tasks;
- ownership changes, identity resolution, confirmation, correction and supersession.

Audit table must be append-only for application roles; no delete/update grants. Restrict reads to explicitly authorized roles. Audit log is not a replacement for database backups or an immutable external security archive.

### 7.4 Scheduler design
The staging metadata lists pg_cron as available but not installed. Do not assume any scheduler is active.

Recommended model:
1. Store due rules as versioned configuration after Owner fixes intervals/timezone.
2. Worker selects due IBs using bounded batches and row locking/claim semantics.
3. Insert/update reminder/follow-up tasks under deterministic unique keys.
4. Write scheduler_run and audit/outbox records.
5. Use SKIP LOCKED or equivalent claim semantics to avoid concurrent duplicate processing.
6. Catch-up uses the same idempotent operation; it must not backfill clinical outcomes or actual birth.
7. Monitor last successful run, lag, retry count and dead-letter/error state.

Scheduler engine (pg_cron, external scheduler, or Edge scheduled invocation) is an architecture decision after environment/cost review. Database logic must remain correct if a job runs twice, late, or after downtime.

---

## 8. Validation matrix and failure cases

| Area | Server/DB validation | Failure behavior |
|---|---|---|
| Animal identity | UUID server-generated; external ID scoped/unique; no fuzzy auto-match | Conflict/pending identity resolution; no guessed merge |
| Ownership | farmer profile exists and VERIFIED; actor authorized to assign | Reject or leave unassigned; no Peternak visibility |
| IB | animal exists; actor approved; date and required fields valid; same-day cycles remain distinct | Atomic rollback; no orphan animal or cycle |
| PKB reminder | exact IB; rule version; due calculation config present | Do not schedule if rule config unresolved; record safe error |
| PKB examination | authorized examiner; result enum; exam date valid; exact IB | Reject invalid/unapproved; reminder unchanged if exam fails |
| Birth report | exact IB/mother link; observed date valid; calf rows can be partial | Keep pending; no calf UUID before confirmation |
| Birth confirmation | event lock; one UUID per calf; no duplicate calf; mother != calf; FK valid | All-or-nothing rollback |
| Correction | privileged actor/approval; reason; protected field list; genealogy validation | Reject ordinary edits; preserve original record |
| Idempotency | actor+operation+key unique; request hash equal | Replay original result or conflict; no duplicate event |
| Audit | same transaction as domain write; actor/correlation mandatory | Domain transaction rolls back if required audit insert fails |
| Scheduler | rule version; deterministic key; bounded retry | Task-only changes; never clinical result/birth creation |

Additional checks: dates and timestamps use an agreed timezone; avoid implicit server-local time. Preserve original source date/time and normalized UTC instant where needed. Numeric age/range checks and enum checks must be explicit. JSON payloads need schema validation and should not be the only persisted representation of required business fields.

---

## 9. Staging-only QA plan (no Production)

No tests were run as part of this blueprint. The following is a gated test plan for a dedicated disposable staging environment, after Owner approval and after schema/source provenance review.

### Gate 0 — Environment isolation
- Dedicated staging Supabase project and staging-only frontend URL/key.
- Verify project ref and allowlist before any test; fail closed if Production host/key is detected.
- Disable or mock all external notification endpoints; use synthetic phone numbers only.
- No copied Production rows, Auth users, secrets, storage objects, or identifiers.
- Separate test accounts for SUPERADMIN, ADMIN, PETUGAS, and PETERNAK, created only after separate authorization.

### Gate 1 — Schema and security
- Apply reviewed clean-install chain only after explicit migration authorization (not part of this task).
- Verify PK/FK/CHECK/UNIQUE/index catalog.
- Verify RLS positive/negative matrix for each role, including cross-farmer and cross-district denial.
- Verify direct browser INSERT/UPDATE/DELETE denied on core domain tables.
- Verify anon cannot read profiles/livestock or execute domain RPC.
- Inspect SECURITY DEFINER owner, search_path, object qualification and EXECUTE ACL.
- Confirm no secrets in frontend assets or logs.

### Gate 2 — Synthetic domain lifecycle
Use generated fixture IDs and synthetic data only:
1. Create one synthetic verified farmer and two unassigned animals; assign only one animal to that farmer.
2. Create two IB cycles for the same animal on the same date; verify two distinct UUIDs.
3. Run PKB reminder worker twice and concurrently; verify one reminder per cycle/rule and no clinical result.
4. Record manual POSITIF or NEGATIF examination; verify only that action creates clinical outcome.
5. Report one birth event with two synthetic calves; leave it pending and verify no confirmed animal/parentage yet.
6. Confirm birth; verify one birth event, two calf rows, two unique animal UUIDs, and two parentage edges sharing one birth_event_id.
7. Retry each command with same idempotency key; verify same result/no duplicate.
8. Retry with same key/different payload; expect conflict.
9. Attempt unauthorized ownership, cross-farmer reads, direct writes, and ordinary confirmed-birth edit; expect denial.
10. Perform approved synthetic correction; verify before/after audit and genealogy consistency.
11. Force controlled failure in disposable staging between logical steps; verify full transaction rollback and no orphan rows.
12. Simulate scheduler downtime/catch-up and duplicate dispatch; verify task idempotency only.

### Gate 3 — Persistence and evidence
For each test capture command ID, correlation ID, independent read-back, fresh-session read-back, relevant FK graph, audit event, and negative-test result. A toast or SQL source statement alone is insufficient.

**Execution status:** NOT RUN. Requires separate Owner authorization for isolated staging login/write tests and a reviewed clean-install migration chain. No Production access is ever required.

---

## 10. Migration dependency map and provenance blockers

### 10.1 Proposed clean-install dependency order

This is a design dependency graph, not a numbered executable migration list:

1. **M00 — Baseline / extensions / schemas:** PostgreSQL prerequisites; approved installed extensions; private schema; safe grants/default privileges.
2. **M01 — Types and profiles:** role/approval enums; profiles; farmer_profiles; role/approval constraints.
3. **M02 — Geography:** district/village reference data from an authoritative source, reviewed and deterministic.
4. **M03 — Permanent animal identity:** animals; animal_identifiers; identity events; verified ownership events.
5. **M04 — IB cycles:** inseminations referencing animals, farmer profiles and geography.
6. **M05 — Clinical PKB:** pkb_examinations and correction history.
7. **M06 — PKB reminders and birth follow-ups:** task lifecycle and rule version; no clinical result fields.
8. **M07 — Birth events and calves:** birth_events, birth_calves, parentage; one-to-many event-to-calves.
9. **M08 — Reliability and audit:** idempotency_requests, audit_events, outbox_events, scheduler_runs, correction requests.
10. **M09 — Domain functions/RPC/triggers:** transactional commands, narrow guards and audit appenders.
11. **M10 — RLS, policies, grants and ACL:** after object ownership and function signatures are stable; explicit role matrix.
12. **M11 — Edge Function manifests and scheduler wiring:** staging-only secrets/config by authorized operator; verify_jwt/auth and external signatures.
13. **M12 — Seed/reference and QA fixtures:** synthetic-only staging seed; deterministic cleanup by test-run ID.

Dependency edges: profiles/types → farmer_profiles → animals/ownership → IB → PKB and birth follow-up → birth events/calves/parentage; all writes depend on idempotency/audit; RPC depends on schema; RLS/grants must be reviewed against final functions and roles; scheduler depends on rule config and outbox.

### 10.2 Four staging ledger entries — exact source remains NOT RECONCILED

Fresh staging list_migrations reported:

| Version | Ledger name | Exact SQL source in inspected repository tree | Status |
|---|---|---|---|
| 20261216080143 | kibar_v8_fast_track_qa_core | Exact timestamp/name not found. Related candidate 20261216150000_kibar_v8_fast_track_qa_core.sql, blob ac068643c71543e52878bc8f5c2c559f31180502. | **NOT RECONCILED** |
| 20261216080156 | kibar_v8_fast_track_profile_read_policy | Exact timestamp/name not found; related policy statements in candidate file do not prove applied source. | **NOT RECONCILED** |
| 20261216085100 | kibar_v71_petugas_auth_staging | Exact timestamp/name not found. | **NOT RECONCILED** |
| 20261216085441 | kibar_v71_auth_profile_trigger_staging | Exact timestamp/name not found; function/trigger source fragments elsewhere are not proof of exact applied migration. | **NOT RECONCILED** |

Do not rename the 16:00 QA-core candidate to the 08:01:43 ledger version. Do not repair migration history manually. Do not infer semantic equivalence without original source or an authorized schema-only catalog comparison.

### 10.3 Additional missing historical Production sources

The repository recovery scan reports six later Production migration versions not recovered in the inspected refs/PRs:
- 20261215160937_kibar_qa_isolated_storage
- 20261215164450_kibar_qa_pkb_birth_chain
- 20261215164522_kibar_qa_birth_list_rpc
- 20261216010601_kibar_qa_animal_identity_genealogy
- 20261216015753_lock_down_backup_and_qa_snapshot_rls
- 20261216015921_harden_public_function_default_execute_privileges

The scan also records eleven foundational Production migration versions absent from the seven-file RC1 chain; exact version list must be recovered from the authoritative migration ledger/catalog before this blueprint can enumerate them safely.

Related artifact 20261215090000_kibar_qa_ib_isolated_storage.sql is not the exact 20261215160937 source. Identity/genealogy files 20261216100000 and 20261216113000 are branch candidates, not proof of applied migrations.

Recovery scan: [docs/MIGRATION_SOURCE_RECOVERY_SCAN.md](https://github.com/unto22unti29-sketch/kibar-lite/blob/demo/v8-staging-reconciliation/docs/MIGRATION_SOURCE_RECOVERY_SCAN.md). Its scope is inspected repository refs/PRs, not forks, deleted refs, private archives or external backups.

### 10.4 Minimum authoritative input needed
- Exact original migration blobs/commit SHAs/PR refs for all four staging ledger entries and missing Production chain.
- Or Owner-approved schema-only export for the designated non-Production source, containing DDL, constraints, indexes, triggers, functions, RLS policies, grants/ACL, installed extension versions and Auth trigger metadata; excluding all rows, Auth users, secrets and storage objects.
- Exact current source/manifest for Edge Functions and Auth triggers, without secret values.
- No Production access by S03. Any Production-origin metadata must be provided through an Owner-authorized, sanitized export path and reviewed without operational rows.

---

## 11. Known gaps and implementation risks

| Risk | Evidence / impact | Required resolution |
|---|---|---|
| Four staging migration sources missing | Current ledger does not map to exact source files | Owner provides originals or approved schema-only catalog; keep NOT RECONCILED |
| Eleven foundational + six later Production sources absent from inspected RC1 chain | Clean-install reproducibility cannot be certified | Recover exact sources/catalog; build deterministic chain only in separate authorized cycle |
| Existing QA birth shape is one-calf-per-birth | calf_qa_animal_id on birth row and unique birth FK in parentage conflict with D07 | Target normalized birth_events + birth_calves; do not reuse current QA cardinality |
| Existing QA payload JSONB has only object-type checks | Core field semantics/ranges/chronology may not be DB-enforced | Promote business fields to typed columns and add explicit constraints |
| Proposed SECURITY DEFINER source uses search_path=public,pg_temp | Object-resolution risk; deployed owner/ACL unknown | Re-design with dedicated owner, safe fixed path, qualified refs, exact EXECUTE ACL |
| Current staging register-staff is verify_jwt=false | Public registration path and role approval require separate security review | S02/L00 decision; do not reuse as domain API |
| pg_cron not installed in staging metadata | No evidence that DB scheduler is available/active | Choose scheduler after environment review; do not assume installed |
| PKB/birth timing parameters unresolved | Due dates cannot be safely frozen | Owner supplies interval, timezone and calendar rules |
| Farmer verification/transfer rules unresolved | Ownership-based RLS cannot be finalized | Owner/S02 defines trusted verification and approval source |
| Audit retention/access and correction approvals unresolved | Compliance/security lifecycle incomplete | Owner sets retention, read roles, correction approvers |
| Runtime persistence untested | Metadata/source does not prove end-to-end save/read-back | Isolated synthetic staging QA after explicit authorization |

---

## 12. Owner decisions and dependencies

**L00 / Project Owner**
1. Confirm whether the proposed entity names and separation (PKB reminder vs exam; birth event vs calves) are accepted as the clean-rebuild target.
2. Freeze unresolved business parameters: due intervals, timezone, overdue thresholds, NEGATIF follow-up, same-day IB ordering, per-calf confirmation, farmer verification, ownership transfer, correction roles/approvals and audit retention.
3. Provide exact migration sources or authorize a sanitized schema-only export path.
4. Approve a dedicated disposable staging environment and a separate later test/write authorization before QA execution.
5. Decide scheduler engine and operational SLA after cost/free-tier and deployment review.

**S02 — Authentication & Access Control**
- Provide trusted profile provisioning, farmer verification, role/approval source, Auth trigger and Edge Function manifests.
- Review RLS, SECURITY DEFINER owner/search_path/ACL and registration endpoint boundary.

**S04 — Business Logic & Livestock**
- Confirm date/time semantics, one birth event confirmation semantics, per-calf attributes/status and cycle tie-breaker.

**S05 — Frontend & UX**
- Align forms to verified farmer selection, exact animal UUID selection, separate reminder/clinical result, reported/confirmed birth, multi-calf entry and correction workflow.

**S06 — Integration & QA**
- Convert this model to AC/test mapping; test D01–D08, idempotency/concurrency, multi-calf cardinality, rollback, role boundaries and persistence read-back in synthetic staging only.

**S01 — Architecture / Deployment**
- Ensure staging host and credentials are isolated from Production; no client demo may silently point to Production.

---

## 13. Status and next checkpoint

- **DONE (design draft):** entity map, relationship cardinality, proposed constraints/indexes, backend command contract, RLS/trust boundaries, trigger/RPC/Edge Function boundaries, audit/idempotency/atomicity, scheduler approach, correction path, staging QA plan, migration dependency graph and provenance register.
- **PARTIAL:** exact migration chain and final constraints cannot be frozen until missing original migration sources/schema-only evidence and unresolved Owner parameters arrive.
- **BLOCKED:** implementation and runtime validation are not authorized in this task; no Production access or write testing.
- **NOT RECONCILED:** all four staging ledger versions remain exact-source NOT RECONCILED; six later Production sources and eleven foundational versions remain unrecovered in the inspected repository evidence.
- **Next checkpoint:** L00 review of this document and resolution of schema/business parameters + source provenance. No database action is queued.

**S03 READ-ONLY ATTESTATION:** No Production connection/query/export; no operational rows/Auth users/secrets read or copied; no SQL execution; no migration; no RPC/Edge Function invocation; no Auth provisioning; no backup/restore; no database/config/deployment change. The only repository deliverable action is this documentation file on an isolated documentation branch.
