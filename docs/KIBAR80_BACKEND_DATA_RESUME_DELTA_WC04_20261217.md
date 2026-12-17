# S08 — WC04 Resume Delta: Backend/Data Evidence

**Dispatch:** K80-WC04-RESUME-20261217  
**Role:** S08 — Backend & Data QA Engineer  
**Purpose:** Delta-only supplement to S08's existing backend/data crosswalk and supplement. This is not a second master matrix; S06 remains the sole owner of the canonical 29-ID matrix.  
**Mode:** STRICT READ-ONLY.

## 1. Disposition

**S08 review result: DELTA FOUND — DOCUMENTATION-LEVEL SOURCE EVIDENCE. Backend/data readiness remains BLOCKED / NOT VERIFIED.**

The existing DATA-01…DATA-10 mapping, D07 single-calf non-conformance, four unreconciled migration ledger/source pairs, and NOT RUN persistence lifecycle evidence remain consistent with the remedial evidence. One additional data/business-contract delta should be explicitly traceable in S06: the exact v11 migration source writes automatic PKB POSITIF, conflicting with Owner-approved D01/D02.

This is verified source behavior only. It does not establish that v11 was applied, that a scheduled function ran, or that any database row was created.

## 2. Delta: v11 source conflicts with D01/D02

### Exact source identity
- Repository: `unto22unti29-sketch/kibar-lite`
- Branch: `demo/v8-staging-reconciliation`
- Containing-tree HEAD reported by Run 12/Run 14 and S03: `b0b70c8c6f7038da067743d915689e6d2734cb54`
- Path: `supabase/migrations/20261208170500_kibar_reproduction_automation_v11.sql`
- Exact GitHub read-back blob SHA: `5341273a53de01142b85316461839af45b11bd77`
- Read-back length: 228 lines.
- Direct source URL: https://github.com/unto22unti29-sketch/kibar-lite/blob/demo/v8-staging-reconciliation/supabase/migrations/20261208170500_kibar_reproduction_automation_v11.sql

### Verified source observations
- Lines 128–128: due eligibility is calculated from `ib_date + interval '4 months'`.
- Lines 152–155: inserts into `public.pkb_records` and sets `status = 'POSITIF'`, `pregnancy_age_months = 4`, `is_automatic = true`.
- Lines 138–148: excludes some existing non-superseded manual/automatic records; this is duplicate/preference logic, not a reminder-only behavior.
- Lines 159–168: creates an administrative birth-follow-up task separately from an actual birth row, but its predicate accepts a non-superseded POSITIF PKB record, including an automatically generated one.

### Rule comparison
Owner-approved D01 requires a due reminder/task only; it must not manufacture a clinical result. D02 reserves POSITIF/NEGATIF as the result of an actual manual examination by an authorized actor. The v11 automatic insertion is therefore **NON-CONFORMANT AT SOURCE LEVEL** with D01 and D02. A later manual supersession mechanism does not change the semantics of the automatic clinical row created first.

**Status:** VERIFIED-IN-SOURCE / NON-CONFORMANT.  
**Application/activation/data impact:** UNKNOWN. No environment application is inferred.

**S08 recommendation to S06:** retain D01/D02 unchanged and record this as a source-level blocker. The source owner/L00/Owner must decide the formal treatment of this migration artifact and any future evidence-based data reconciliation. S08 does not decide to edit, rename, exclude, roll back, or apply the migration.

## 3. Existing DATA-01…DATA-10 and D07 disposition — NO STATUS PROMOTION

The existing S08 supplement already maps all ten DATA IDs and separates documentation contracts from runtime proof. This recheck found no new authorized runtime evidence to promote a status.

| Area | Current evidence disposition |
|---|---|
| DATA-01 | PENDING — exact form/service/domain command/table mapping still not frozen. |
| DATA-02…DATA-10 | BLOCKED — no new runtime evidence justifying a status promotion. |
| D07 one birth → many offspring | NOT SATISFIED by the three inspected source candidates; current deployed schema remains UNKNOWN. |
| Four staging ledger/source pairs | 0/4 exact matches; NOT RECONCILED. |
| Save/read-back/reload/reopen/cross-session | NOT RUN. |
| Idempotency and atomicity | NOT RUN. |
| Audit/correction | NOT VERIFIED / NOT RUN. |
| Current staging schema/ledger/security | UNKNOWN; no current authorized target-bound catalog evidence. |

### D07 evidence retained
S03 #7786975037 inspects three source candidates, all single-calf-shaped:
1. `20261216100000_kibar_animal_identity_genealogy_v8.sql`, blob `06c827009ab4f7016a749db13420a51b766b3ff0`.
2. `20261216113000_kibar_qa_animal_identity_genealogy.sql`, blob `7c8e564ae782f385d5c8ef08980e2b54ce350b9f`.
3. `20261216150000_kibar_v8_fast_track_qa_core.sql`, blob `ac068643c71543e52878bc8f5c2c559f31180502`.

The candidate shapes retain one calf reference on the birth record and a UNIQUE birth-record parentage reference. Target still requires a birth parent plus N calf child rows with a non-unique birth-event FK, permanent UUID per calf, and per-calf genealogy. These are source facts, not proof of current deployed schema.

### Four historical staging ledger/source pairs retained
| Version | Migration name | Exact source status |
|---|---|---|
| `20261216080143` | `kibar_v8_fast_track_qa_core` | NOT RECONCILED — exact expected source path returned 404; later `20261216150000` candidate is not equivalent. |
| `20261216080156` | `kibar_v8_fast_track_profile_read_policy` | NOT RECONCILED — exact path/source not found. |
| `20261216085100` | `kibar_v71_petugas_auth_staging` | NOT RECONCILED — exact path/source not found. |
| `20261216085441` | `kibar_v71_auth_profile_trigger_staging` | NOT RECONCILED — exact path/source not found. |

S03 #7786975037 reports exact expected-path fetches returned 404 and exact commit searches returned no match. Run 5 staging connector denial and Run 6 no-recheck mean these historical rows are not asserted as the current staging ledger. Run 14 #7788188141 confirms repository snapshot evidence does not change the 0/4 result.

## 4. Persistence evidence boundary

No newly reviewed evidence establishes:
- an authorized save with a server-generated canonical UUID;
- independent server read-back after mutation;
- persistence after browser reload;
- close/reopen in a fresh browser context or re-login;
- same-record retrieval across an authorized second session;
- idempotent same-key replay and same-key/different-payload rejection;
- atomic commit/rollback across parent, child, audit and idempotency records;
- append-only audit read-back or correction authorization.

All remain NOT RUN / NOT VERIFIED. UI feedback, local state, migration source, branch commit or deployment metadata is not a substitute for independent database read evidence.

## 5. Delta requested from S06

S06 remains sole Master Matrix owner. Recommended integration:
1. Add the exact v11 path/blob and line references as a **source-level D01/D02 non-conformance blocker**, not as deployment or data-impact evidence.
2. Keep D01–D08 unchanged; P-01…P-20 remain subject to Owner decisions.
3. Preserve DATA-01 as PENDING and DATA-02…DATA-10 as BLOCKED unless S06's status semantics distinguish an individual NOT RUN substate.
4. Preserve D07 NOT SATISFIED at source-candidate level and current staging schema UNKNOWN.
5. Preserve all four ledger pairs as NOT RECONCILED (0/4 exact source matches).
6. Preserve persistence, read-back, reload/reopen, idempotency, atomicity and audit runtime statuses as NOT RUN / NOT VERIFIED.
7. Do not add or remove canonical Test IDs; no S08 replacement matrix is created.

## 6. Evidence register

| Ref | Evidence |
|---|---|
| S08 original crosswalk #7775363105 | D01–D08 backend acceptance mapping, logical data contracts and readiness gates. |
| S08 prior evidence supplement #7776853028 | DATA-01…DATA-10 mapping; D07, ledger, persistence and runtime distinction. |
| S03 remedial evidence #7786975037 | Exact 0/4 ledger result; three single-calf source candidates; v11 source finding. |
| Run 12 #7785172552 | Exact v11 source identity/blob and D01/D02 source-level conflict. |
| Run 14 #7788188141 | S06 current matrix provenance and source/runtime boundary. |
| S06 remedial consolidation #7787238685 | Canonical matrix ownership, 29 IDs, 0/4, D07 and runtime blockers. |
| S06 monitor/read-back #7788815918 | Current matrix read-back and evidence attribution gap. |
| S04 business conflict review #7786973610 | Owner D01/D02 unchanged; v11 source conflict disposition BLOCKED; no application/data impact claim. |

## 7. Read-only attestation

This delta used GitHub Issue #38 comments and exact repository source/document reads only. No branch or file was changed, no commit/PR/merge was created, no SQL/migration was executed, and no database catalog, staging or Production environment was accessed. No Auth/RLS, RPC/Edge Function, login, CRUD, operational data, deployment, secret or configuration was touched.

**Final S08 disposition: DELTA FOUND — V11 SOURCE-LEVEL D01/D02 NON-CONFORMANCE ADDED TO EVIDENCE MAP; DATA-01…DATA-10 AND D07/MIGRATION/PERSISTENCE STATUSES NOT PROMOTED; CURRENT STAGING AND ALL RUNTIME OUTCOMES REMAIN UNKNOWN / NOT RUN. BACKEND READINESS BLOCKED / NOT VERIFIED.**
