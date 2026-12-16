# KIBAR Lite 8.0 — Authentication & Authorization Remedial Evidence Report

**Staff:** S02 — Authentication & Access Control Engineer  
**Work Cycle:** WC04 — Remedial Closure  
**Scope:** Staging-specific authentication and authorization evidence  
**Disposition:** DOCUMENTATION REVIEW COMPLETE / STAGING SECURITY ASSURANCE BLOCKED  
**Authority:** STRICT READ-ONLY

## 1. Executive conclusion

This review reconciles S02 WC04 #7772630503, S09 Security Access QA Crosswalk #7775319934, S09 Security Evidence Supplement #7785775899, S06's latest fetched Master Matrix, S10 Final Integration Audit #7786570811, and S03/S04 remedial evidence #7786975037 / #7786973610.

**No authoritative, current, target-bound staging evidence package is available to establish effective authentication or authorization enforcement.** Current staging catalog state remains UNKNOWN. No staging login, database/catalog query, RPC/Edge Function call, protected HTTP probe or runtime test was performed.

Key conclusions:

1. The report titled `STAGING_AUTH_RLS_FUNCTION_SECURITY_REVIEW.md` explicitly identifies Production project `ulrkpktdtchsrcdoevum` as its target. Its reported RLS/function/Auth-trigger observations are **not staging evidence**.
2. Historical staging evidence conflicts: S03 Run 4 reported seven public QA tables, RLS enabled and four migration-ledger rows for `lziabmwnnpfzzleiujdz`; a separate dated reconciliation document reports zero public tables and empty migration history for that same project. Run 5 staging connector access was denied and Run 6 did not recheck. Current state is therefore **UNKNOWN**.
3. A direct repository-source check fetched root `index.html` from `demo/v8-staging-reconciliation` HEAD `b0b70c8c6f7038da067743d915689e6d2734cb54`, blob `a12e31803c769853df5d1274e8344cd4a670f268`. It initializes Supabase with the staging ref `lziabmwnnpfzzleiujdz`. This is positive **source-level configuration evidence for that branch**, not proof that a deployed preview host/build uses this commit or that Auth issuer, database and deployed functions align to that same target.
4. Exact Auth trigger/profile provisioning source, effective RLS policies, grants/column privileges, RPC definitions, SECURITY DEFINER owners/search_path/EXECUTE ACL, and hash-matched Edge Function deployment evidence remain BLOCKED or UNKNOWN.
5. S02/S09/S06 requirements consistently retain deny-by-default. Enforcement is not verified. N-AUTH-01…10 remain NOT RUN.
6. P-08, P-09, P-13 and P-17 remain Owner TBD. D01–D08 are approved business semantics only, not role/action permission grants. PETERNAK remains INACTIVE in the cited baseline.
7. Exact v11 source contains an automatic PKB POSITIF insert that conflicts with D01/D02. This is a source-level non-conformance, not proof that the migration/function is deployed in staging.

**Security sign-off: NOT ISSUED.** This report does not certify staging as safe, isolated, or ready for runtime/client testing.

## 2. Evidence baseline and provenance

| Evidence | Immutable reference | Evidence class and limitation |
|---|---|---|
| S02 WC04 Security Authorization Closure | Issue #7772630503; commit `ae735563c419d68f63a16837bcc60dfa8ad58d94`; blob `d9e74fa3c2ba004b34302b500877be60a1dfb405` | Source-document verified; establishes deny-by-default disposition and gaps, not runtime enforcement. |
| S09 Security Access QA Crosswalk | Issue #7775319934; commit `5e7b464d491026ca0012ef2af9db143dac4f796c`; blob `d88a139a6a3aed22b57ff0aa3ff7be51132975a5` | Source-document verified; defines AC-2/AC-3, trust boundaries and N-AUTH evidence requirements. |
| S09 Security Evidence Supplement | Issue #7785775899; commit `c6159dffc4d55cfa49f9bf6d9693df82e4452d4d`; blob `b3117b50c3d3b7e01fc23a7a307e3d4a18ce798d` | Source-document verified; corrects Production-vs-staging classification and N-AUTH status. |
| S06 latest Master Matrix | Branch `docs/s06-wc04-master-traceability`; latest fetched blob `cae1ad250d2c42a5552608979f5d2c375b1dff9e` | Exact current branch file fetched; newer than checkpoint #7775069471. S06 remains sole matrix owner. |
| S10 Final Integration Audit | Issue #7786570811; commit `c2f9235d20936f3c16d2dbbd6711b7314cfc1b31`; blob `3ac1bddb149dc39a8b392eca897c30d3d6b7d04b` | Source-document verified; confirms provenance conflict and current staging UNKNOWN. |
| S03 Backend Schema/Provenance Closure | Issue #7772672349; commit `362bb1d517d7ea298435d1c69cf3cf3a0292726b`; blob `29869cb291e178ff53abf8ed6219642d975d32f0` | Historical staging metadata and source gaps; not current live catalog proof. |
| S03 Remedial Evidence Closure | Issue #7786975037 | Exact expected migration paths reportedly returned 404; staging connector denied in Run 5; no current staging recheck. |
| S04 D01/D02 Remedial Review | Issue #7786973610 | Confirms v11 source-level conflict; does not establish deployment/application. |
| Isolated QA branch root frontend | `demo/v8-staging-reconciliation`, containing-tree commit `b0b70c8c6f7038da067743d915689e6d2734cb54`; `index.html` blob `a12e31803c769853df5d1274e8344cd4a670f268` | VERIFIED-IN-SOURCE: root HTML references staging project ref. Does not prove deployed host/build alignment or effective backend security. |
| v11 migration source | Same branch; `supabase/migrations/20261208170500_kibar_reproduction_automation_v11.sql`; blob `5341273a53de01142b85316461839af45b11bd77` | VERIFIED-IN-SOURCE only; contains automatic POSITIF insert, not proof of migration application/execution. |

Evidence vocabulary: **VERIFIED** means exact source/report identity was fetched; **PARTIAL** means historical or incomplete evidence; **BLOCKED** means required authoritative evidence absent or unavailable; **UNKNOWN** means current live state cannot be established; **NOT RUN** means no runtime test was performed.

## 3. Staging target identity and frontend/backend alignment

### 3.1 Conflicting staging snapshots

The repeatedly reported staging ref is `lziabmwnnpfzzleiujdz` (project label `kibar-lite-demo-staging`, region `ap-southeast-1`). This is a reported target identity, not proof it is the currently active staging project or the backend used by a deployed preview.

| Historical source | Reported observation | Correct classification |
|---|---|---|
| S03 Run 4 / WC04 backend evidence | Seven public QA tables; all seven RLS-enabled; four migration-ledger rows; zero metadata rows | REPORTED HISTORICAL STAGING METADATA; no effective policy/grant proof |
| `STAGING_MIGRATION_RECONCILIATION.md`, dated 2026-12-16 | Same staging ref reported with zero public tables and empty migration history | REPORTED HISTORICAL STAGING SNAPSHOT; not revalidated |
| Run 5 #7772751496 | Staging connector permission denied | No current catalog evidence obtained |
| Run 6 #7774610333 | Staging was not rechecked | No new state evidence |
| S10 #7786570811 / S03 #7786975037 | Current staging catalog/ledger/security state UNKNOWN | Latest consolidated disposition |

The conflicting snapshots cannot be reconciled from available evidence. Do not assume either state is current.

### 3.2 Production-vs-staging correction

The report `STAGING_AUTH_RLS_FUNCTION_SECURITY_REVIEW.md` (blob `06ba8b40219efe0a1198e53f1602b3f390a4c42f`) names Production project `ulrkpktdtchsrcdoevum` in its own “Target inspected” line. Its reported 15-table/26-policy/function summary and Auth-trigger concern are **reported historical Production observations only**. They are not staging assurance, not independently re-run current Production findings, and not evidence of current staging behavior.

The reported Production Auth trigger reading user-editable `raw_user_meta_data.requested_role` and auto-approving PETUGAS is a **CRITICAL REPORTED SOURCE RISK**. Exact DDL/body, source hash, owner/security mode and deployment mapping remain missing. Do not copy or attribute that behavior to staging.

### 3.3 Frontend source delta

The dated migration-reconciliation document describes an RC1 `index.html` containing a literal Production Supabase target. However, the exact root `index.html` fetched from the later isolated branch HEAD `b0b70c8c...` references the staging ref `lziabmwnnpfzzleiujdz`. S10 reports that the containing HEAD changed only the two-line frontend configuration.

Correct reconciled status:
- Historical RC1 Production wiring: **VERIFIED AS A REPORTED HISTORICAL SOURCE FINDING**.
- Later isolated branch root HTML staging ref: **VERIFIED-IN-SOURCE**.
- Actual deployed preview host/build commit: **UNKNOWN / NOT VERIFIED**.
- Deployed Auth issuer, database, Edge Function target and secret boundary matching the same staging project: **BLOCKED / NOT VERIFIED**.
- Production isolation at runtime/network level: **NOT TESTED**.

This is source-level progress, not proof the deployed preview is safe. The Petugas path in this branch is a redirect stub to the root portal, not an independent backend environment.

## 4. Authentication and authorization evidence status

| Control area | Evidence available | Status | Missing authoritative proof |
|---|---|---|---|
| Auth trigger and profile provisioning | Historical ledger row `20261216085441 / kibar_v71_auth_profile_trigger_staging` reported by Run 4; S03 says exact expected SQL path returned 404 and no exact source commit was found. Production-target report has a separate historical `requested_role` concern. | **BLOCKED** | Exact staging trigger DDL/body, source/blob, owner/security mode, search_path, grants, deployed version/hash, trigger attachment, profile uniqueness and trusted role assignment contract. |
| `register-staff` Edge Function / profile creation | Earlier S02/S03 reports say staging function ACTIVE v1, `verify_jwt=false`; it was not invoked. | **PARTIAL metadata only; assurance BLOCKED** | Exact current staging function identity, source/SHA-256, deployed version, JWT setting, independent caller/M2M authentication, authorization checks, service-role custody, trigger linkage and denial evidence. |
| RLS enabled flags | Run 4 historically reported seven QA tables RLS-enabled; another historical snapshot reports zero tables. | **PARTIAL historical metadata; current UNKNOWN** | Current authorized inventory; RLS enabled/forced state for every exposed table/view; full USING/WITH CHECK policy definitions and policy composition. |
| Effective RLS behavior | S02/S09/S03 define row/parent/child scope controls; no current staging catalog output or negative request evidence. | **BLOCKED** | Effective policy/grant evaluation for anon, authenticated wrong-role, correct-role/out-of-scope and machine identity; parent/child enforcement. |
| Table/schema/sequence grants and role attributes | Requirements and historical Production-only summary exist; no complete current staging grant inventory. | **BLOCKED** | Effective schema/table/sequence/default privileges, role membership/inheritance, PUBLIC grants and SUPERUSER/BYPASSRLS/CREATEROLE attributes. |
| Column-level privileges | S02/S09 specify protection for profile role/status/active/region/farmer linkage and confirmed-birth fields; no effective staging column grants. | **BLOCKED** | Per-role column SELECT/INSERT/UPDATE, table-level interactions, default privileges and denial proof. |
| RPC inventory and source | S03/S09 provide target design/logical command vocabulary; historical Production report summarizes functions but is not staging evidence. | **BLOCKED** | Complete staging RPC inventory, schema exposure, signatures/bodies, deployed provenance, grants and caller/role/scope checks. |
| SECURITY DEFINER / INVOKER | Requirements call for least-privilege owner, safe search_path, schema qualification, explicit grants and internal authorization. | **BLOCKED** | Every function's security mode, owner/owner attributes, fixed search_path, dynamic SQL review, schema-qualified references, EXECUTE ACL and negative traces. |
| Function owner and EXECUTE ACL | Historical Production-only summary is insufficient; no complete staging function-level catalog payload. | **BLOCKED** | Current staging owner per function, owner role attributes/BYPASSRLS, exact ACL by signature and effective callable roles. |
| JWT trust boundary | Design requires signature/issuer/audience/expiry validation and actor from verified JWT subject/auth.uid(); no deployed config/source bundle. | **BLOCKED** | Staging Auth issuer/JWT settings, endpoint verification config, auth.uid() binding, profile uniqueness, caller identity and cross-environment token rejection. |
| Session/revocation | N-AUTH-05 and lifecycle requirements exist; no implementation source or stale-token evidence. | **BLOCKED** | Suspension/recovery/offboarding contract, current-state recheck or revocation/version mechanism and post-revocation denial. |
| Default deny / role enforcement | Explicit S02/S09/S06 requirement: unknown role/action/resource/scope denied; authenticated status/UI visibility alone grants nothing. | **PARTIAL as specification; enforcement BLOCKED** | Signed Owner matrix, effective RLS/grants/ACL and wrong-role/out-of-scope/anonymous negative evidence. |
| Scheduler/service identity | Proposed separate reminder-only machine identity; S03 historical report says pg_cron available but not installed in cited snapshot. | **BLOCKED / NOT VERIFIED** | Current scheduler engine/job, identity, credentials, grants and proof it cannot write clinical PKB/birth/correction. |

## 5. N-AUTH-01…10 remedial evidence reconciliation

All ten cases remain **NOT RUN**.

| N-AUTH | Threat / expected control | Evidence available | Status / blocker |
|---|---|---|---|
| N-AUTH-01 | User-controlled `requested_role` cannot self-assign role/approval. | Historical Production-target trigger-risk report; no exact staging trigger source. | **BLOCKED** — exact staging trigger/provisioning source, hash, metadata handling and authoritative profile assertion required. |
| N-AUTH-02 | Direct self-update of role/status/active/region/farmer linkage denied. | Policy requirement documented; no effective staging column grants/RLS. | **BLOCKED** — current grants, column ACL, RLS, denial and unchanged-profile evidence required. |
| N-AUTH-03 | Anonymous/invalid caller cannot provision/approve privileged staff. | `register-staff` ACTIVE v1 / `verify_jwt=false` is historical reported metadata only. | **BLOCKED** — deployed staging source/version/config, caller boundary, M2M auth if applicable and no-side-effect denial evidence required. |
| N-AUTH-04 | Self-approval, replay and concurrent approval race denied. | S09 test contract exists; P-09 unresolved. | **BLOCKED** — Owner SoD/actor≠target policy, atomic transition source and synthetic concurrency trace required. |
| N-AUTH-05 | Stale token cannot retain access after suspension/role/scope revocation. | Requirement exists; no session lifecycle/revocation evidence. | **BLOCKED** — token/session policy, current-state recheck/revocation mechanism and denial trace required. |
| N-AUTH-06 | Authenticated wrong business role cannot call protected RPC/command. | Design requires server-side role/action/scope; no exact staging RPC source/ACL. | **BLOCKED** — function source, owner/security mode, EXECUTE ACL, internal checks and wrong-role denial required. |
| N-AUTH-07 | PUBLIC/anon/wrong role cannot invoke SECURITY DEFINER or exploit search_path. | Historical Production-only catalog summary; no staging function-level details. | **BLOCKED** — exact DDL/body, owner attributes, search_path, schema qualification, EXECUTE ACL and negative trace required. |
| N-AUTH-08 | ADMIN/PETUGAS cannot forge region/farmer/parent/child IDs to cross scope. | P-13 TBD; no effective staging parent/child policy or two-principal fixture evidence. | **BLOCKED** — signed relationship/scope policy, current RLS/function evidence and synthetic disjoint-farmer denial trace required. |
| N-AUTH-09 | Inactive PETERNAK or same-name unverified farmer gets no protected access. | PETERNAK is INACTIVE in source baseline; this is policy/source fact only. | **PARTIAL policy baseline; runtime BLOCKED** — Owner inactive-state confirmation, no-session/no-data evidence and verified relationship policy under P-13 required. |
| N-AUTH-10 | Ordinary actor cannot direct UPDATE/DELETE or generic-RPC bypass confirmed birth/calf/genealogy correction. | D08 semantics approved; P-08/P-09/P-17 unresolved; D07 QA schema nonconformant. | **BLOCKED** — protected-field catalogue, requester/executor/approver decisions, effective direct-write denial, correction RPC source and audit proof required. |

## 6. Owner decisions and business-rule constraints

| Decision | State | Authorization consequence |
|---|---|---|
| D01–D08 | OWNER-APPROVED business semantics (#7768546915) | Do not reinterpret. These do not grant role permissions. |
| P-08 | TBD | Examiner, birth reporter/confirmer, identity/ownership and correction roles cannot be assigned. |
| P-09 | TBD | Second-person approval, self-approval prohibition and emergency exception policy not finalized. |
| P-13 | TBD | Farmer verification source, verifier, Petugas assignment, transfer approver and shared visibility not authorized. |
| P-17 | TBD | Protected confirmed-birth fields and correction requester/executor/approver/reconfirmation policy not finalized. |
| P-01…P-20 | S06 latest register retains OPEN/TBD | No parameter or positive permission inferred from source candidates. |
| PETERNAK | INACTIVE in cited baseline | No login/data permission may be inferred. |

### 6.1 D01/D02 v11 source conflict

Exact source `20261208170500_kibar_reproduction_automation_v11.sql`, blob `5341273a53de01142b85316461839af45b11bd77`, inserts a `pkb_records` row with status POSITIF and `is_automatic=true` at IB + four calendar months (source lines 128–156). S04 #7786973610 confirms conflict with D01 reminder-only and D02 manual clinical examination.

- **VERIFIED-IN-SOURCE:** source contains automatic clinical POSITIF behavior.
- **NOT VERIFIED:** whether migration is in any current staging/Production ledger or whether its function/trigger/cron is active.
- **Required:** keep this source path blocked from acceptance until L00/Owner records migration disposition and S03 establishes exact target-specific application status through separately authorized evidence.
- No migration, function or data was changed or queried by S02.

## 7. Migration and schema provenance affecting Auth assurance

S03 #7786975037 reports exact expected source paths for the four historical staging ledger rows returned 404 and exact version/name commit searches found no match in inspected evidence:

| Version / ledger name | Exact expected source | Result |
|---|---|---|
| `20261216080143 / kibar_v8_fast_track_qa_core` | `supabase/migrations/20261216080143_kibar_v8_fast_track_qa_core.sql` | **NOT RECONCILED** |
| `20261216080156 / kibar_v8_fast_track_profile_read_policy` | `supabase/migrations/20261216080156_kibar_v8_fast_track_profile_read_policy.sql` | **NOT RECONCILED** |
| `20261216085100 / kibar_v71_petugas_auth_staging` | `supabase/migrations/20261216085100_kibar_v71_petugas_auth_staging.sql` | **NOT RECONCILED** |
| `20261216085441 / kibar_v71_auth_profile_trigger_staging` | `supabase/migrations/20261216085441_kibar_v71_auth_profile_trigger_staging.sql` | **NOT RECONCILED** |

Similar later candidates are not exact provenance. Ledger rows themselves are historical metadata and current presence is UNKNOWN. S03 also confirms the inspected QA birth schema has one nullable calf FK and a UNIQUE birth-record reference in parentage; this does not satisfy D07's 1:N requirement and prevents assurance of child-row scope and D08 correction controls.

## 8. Required evidence package to unblock staging review

S03 / authorized staging evidence owner must provide, without Production access or mutation:

1. Current staging project identity and capture timestamp; preview host/build commit → Supabase URL/project ref → Auth issuer → database → deployed Edge Function target.
2. Exact deployed Auth trigger DDL/body, trigger attachment, owner/security mode, search_path, grants, profile uniqueness and trusted role/status assignment.
3. Exact source + deployed hash/version for `register-staff` and all provisioning/admin Edge Functions; JWT/caller contract; service-role custody.
4. Complete current staging schema inventory: exposed schemas, tables, views, materialized views, triggers, sequences and functions.
5. Effective RLS enabled/forced state, full policy definitions and view security semantics.
6. Effective schema/table/column/sequence/default privileges, role memberships/inheritance and role attributes including BYPASSRLS/SUPERUSER.
7. Complete RPC inventory with exact signatures/bodies, owner attributes, SECURITY DEFINER/INVOKER mode, safe search_path, schema-qualified references and EXECUTE ACL by PUBLIC/anon/authenticated/service role.
8. Session lifecycle, suspension/recovery/offboarding and stale-token revocation design with source evidence.
9. Scheduler identity/job/grants, if installed; reminder-only capability and no clinical/birth/correction authority.
10. Exact ledger-to-source mapping for all four historical entries, or explicit source-unrecoverable declaration and separately approved recovery plan.
11. Owner-signed actor × action × resource × scope matrix, including P-08/P-09/P-13/P-17 and PETERNAK state.
12. Only after prerequisites: separate written L00 authorization for synthetic-only staging negative tests, listing exact endpoints/operations, fixtures, window, evidence handling, cleanup/rollback and stop conditions.

A report title, ledger label, RLS-enabled flag, function ACTIVE label, deployment READY status or historical Production catalog summary is not a substitute.

## 9. Delta handoff to S06

S06 remains the sole owner/editor of `KIBAR80_WC04_MASTER_TRACEABILITY_MATRIX.md`. This report supplies a delta; it does not modify the matrix or add top-level test IDs:

- Preserve N-AUTH-01…10 and existing parent IDs.
- Add this report as the latest S02 remedial evidence source.
- Distinguish historical Production-target catalog report, conflicting historical staging snapshots, exact isolated-branch root HTML source referencing staging, current deployed frontend/backend alignment UNKNOWN, and v11 source-level conflict (not applied-state evidence).
- Keep N-AUTH-01…08 and N-AUTH-10 BLOCKED / NOT RUN; N-AUTH-09 PARTIAL policy baseline / runtime BLOCKED / NOT RUN.
- Keep AC-2 identity, eligibility, role/scope, session, effective RLS/grants, RPC/SECURITY DEFINER and Edge Function enforcement BLOCKED.
- Keep runtime authorization NOT GRANTED and all security tests NOT RUN.
- Keep DEP-03 provenance-only; do not promote it to environment-isolation or security PASS.
- Preserve P-08/P-09/P-13/P-17 as Owner TBD and D01–D08 as approved business semantics only.

## 10. Final disposition

| Work item | Status |
|---|---|
| S02/S09/S06/S10 artifact reconciliation | **DONE — source documents fetched and compared** |
| Current isolated branch root HTML target | **VERIFIED-IN-SOURCE — staging ref in branch source** |
| Current deployed frontend/backend environment alignment | **UNKNOWN / BLOCKED** |
| Auth trigger/profile provisioning | **BLOCKED** |
| Effective staging RLS and grants | **UNKNOWN / BLOCKED** |
| Column-level privileges | **BLOCKED** |
| RPC / SECURITY DEFINER / owner / search_path / EXECUTE ACL | **BLOCKED** |
| Edge Function source/deployment/JWT boundary | **PARTIAL metadata only; BLOCKED for assurance** |
| Role/action/resource/scope enforcement | **SPECIFICATION PARTIAL; runtime enforcement BLOCKED** |
| N-AUTH-01…10 | **NOT RUN**; N-AUTH-09 policy baseline PARTIAL, runtime evidence absent |
| Owner P-08/P-09/P-13/P-17 | **OPEN / TBD** |
| Staging security sign-off | **NOT ISSUED** |

### STRICT READ-ONLY attestation

This report was prepared from GitHub Issue #38 comments and repository source/document files only. S02 did not access Production, connect to Supabase, inspect current live staging catalogs, log in, sign up, provision accounts, invoke RPC/Edge Functions, issue SQL, inspect secrets, mutate Auth/RLS/grants/migrations, query or alter operational data, deploy, merge, or change application configuration. No runtime security test was run. No backup, rollback, or security PASS is claimed.

**End of S02 Authentication & Authorization Remedial Evidence Report.**
