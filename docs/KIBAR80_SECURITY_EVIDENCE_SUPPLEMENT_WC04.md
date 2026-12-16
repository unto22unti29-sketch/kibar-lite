# KIBAR Lite 8.0 — S09 Security Evidence Supplement (WC04)

**Work cycle:** WC04 — Consolidation & Evidence Closure  
**Staff:** S09 — Security & Access QA Engineer  
**Reporting:** L00 — Project Commander  
**Artifact type:** Security evidence delta / residual risk register  
**Authority:** STRICT READ-ONLY  
**Runtime security tests:** NOT RUN  
**Security PASS / sign-off:** NOT ISSUED

## 1. Purpose and scope

This supplement reconciles the existing S09 Security & Access QA Crosswalk (#7775319934), S02 WC04 Security Authorization Closure (#7772630503), and S06 WC04 Master Traceability Matrix (#7775069471).

It is a delta/evidence supplement only. S06 remains the sole owner of the Master Traceability Matrix. This document does not add, rename, remove, or own any test ID; it records security relevance, evidence quality, residual risk and closure dependencies for the existing 29 IDs.

### Read-only boundary

This work performed repository and Issue #38 documentation reads only. It did not log into Production or staging, query Supabase, inspect Auth users, execute SQL/catalog queries, invoke RPC/Edge Functions, access secrets, change Auth/RLS/grants/policies, mutate data, run migrations, change configuration/deployment, or run runtime security tests. No live environment was accessed as part of this supplement.

## 2. Evidence and provenance baseline

| Artifact | Immutable identity | What it establishes | What it does NOT establish |
|---|---|---|---|
| S09 WC04 Crosswalk | Issue #7775319934; branch docs/s09-security-access-qa-crosswalk-wc04; commit 5e7b464d491026ca0012ef2af9db143dac4f796c; blob d88a139a6a3aed22b57ff0aa3ff7be51132975a5 | Prior security relevance map, N-AUTH cases, role/action/resource/scope requirements and evidence gaps. | Effective deployed authorization or test execution. |
| S02 WC04 Security Authorization Closure | Issue #7772630503; branch docs/s02-security-authorization-closure-wc04; commit ae735563c419d68f63a16837bcc60dfa8ad58d94; blob d9e74fa3c2ba004b34302b500877be60a1dfb405 | Owner-decision distinction, DENY/NOT GRANTED rule, P-08/P-09/P-13/P-17, N-AUTH and backend evidence checklist. | Runtime enforcement; it explicitly says effective Auth/RLS/grants/RPC/Edge Function behavior remains UNKNOWN/BLOCKED. |
| S06 WC04 Master Matrix | Issue #7775069471; branch docs/s06-wc04-master-traceability; commit fc3d3185ec7083f682c1aa4cd5c5d3aa02b39b89; blob 50c7d728cda7bf70a510cd2acfdab954de208467 | Canonical 29 IDs, acceptance criteria, dependencies, required evidence and execution gates. | Runtime PASS. S06 states all 29 tests NOT RUN; DEP-03 VERIFIED is limited to release/deployment provenance. |
| STAGING_AUTH_RLS_FUNCTION_SECURITY_REVIEW.md | Blob 06ba8b40219efe0a1198e53f1602b3f390a4c42f; read from S06/S02/S09 documentation branches | A report dated 2026-12-16 describing a read-only catalog inspection whose stated target is Production project ulrkpktdtchsrcdoevum. It reports 15 public tables with RLS enabled, 26 policies, 18 catalogued functions (anon EXECUTE denied in the inspected query; 14 executable by authenticated), and a production Auth-trigger concern. | It is not evidence about the isolated staging project, not an independently re-run observation by S09, and not proof of current deployed state unless capture provenance, exact query output, timestamp and source/target mapping are independently validated. |
| STAGING_MIGRATION_RECONCILIATION.md | Blob 585c850edff6dafaaad947ea811b93a77d93a5fc; read from S06/S02/S09 documentation branches | A documentation report dated 2026-12-16 stating staging project lziabmwnnpfzzleiujdz had zero public tables and empty migration history at its inspection; it also records missing migration-source lineage and a reference frontend wired to a Production project. | It does not establish current staging state or authorize staging access. The source report's snapshot must be revalidated by an authorized evidence owner before runtime testing. |

**Evidence-quality rule:** A repository document is SOURCE-DOCUMENT evidence that a report made a statement. It is not automatically SOURCE-VERIFIED evidence of the live system. A catalog snapshot in a report may be described as a reported historical observation, but must not be upgraded to current runtime truth without provenance and authorized revalidation.

## 3. Reconciliation findings

### 3.1 Owner-approved business rules are not permission grants

S02 explicitly distinguishes D01–D08 (Owner-approved business semantics) from role/action/resource/scope permissions. P-08 (action authority), P-09 (second-person approval / separation of duties), P-13 (farmer verification, assignment, transfer and sharing) and P-17 (protected birth fields and correction authority) remain unresolved in the reviewed source set.

Until signed by the Owner, positive operational permission is **DENY / NOT GRANTED for acceptance design**. This is a conservative policy disposition, not a claim that the live database currently denies all such requests.

PETERNAK remains INACTIVE / no access grant in the cited baseline.

### 3.2 Default-deny and least privilege

The prior S09/S02 requirements are consistent and retained:

- Unknown actor, role, action, resource or scope: deny.
- Authenticated status alone is insufficient.
- UI route/menu/control visibility is not backend authorization.
- Client-supplied role, actor UID, profile ID, region, assignment, ownership or metadata cannot establish authority.
- Direct table/API/RPC paths must not bypass approved domain commands.
- Parent-row access does not automatically grant arbitrary child-row access.
- PUBLIC/anon EXECUTE and broad grants require explicit review; no implicit grant is accepted.
- SECURITY DEFINER is a privileged boundary and requires source, owner, safe search_path, ACL and internal authorization review.
- Machine/scheduler identity must be separate and narrowly scoped; reminder generation cannot inherit human clinical authority.
- Least privilege applies to principal, action, table/column, row, tenant/geography, lifecycle and time.

**Disposition:** requirements are SOURCE-DOCUMENT VERIFIED in S02/S09. Effective implementation remains UNKNOWN/BLOCKED.

### 3.3 Evidence classification correction

The earlier S09 crosswalk used some phrases such as “S03 reports” and “staging metadata snapshot.” This supplement tightens classification:

1. S02/S09/S06 Markdown artifacts are directly fetched repository sources with immutable blob identities.
2. The separate staging security review is a source document that says it inspected Production, not staging. Its findings are therefore reported historical Production-catalog observations, not staging assurance.
3. The migration reconciliation report says staging was empty at its 2026-12-16 snapshot. This conflicts with any assumption that staging is ready for runtime security tests; current state remains UNKNOWN until authorized evidence is supplied.
4. S06 DEP-03 VERIFIED means deployment provenance/control-plane linkage only. It is not an authorization, RLS, Auth, or security control PASS.
5. No runtime security result can be derived from a document, a policy-enabled flag, a function ACTIVE label, a source diagram or a deployment READY status.

## 4. Security relevance map — all 29 S06 test IDs

**Relevance legend:** DIRECT = authorization/security behavior is an explicit acceptance concern; INDIRECT = security boundary or exposure condition is relevant but test is not a direct authorization test; NONE = no material authorization assertion in the stated test. NONE does not remove the test from S06. Evidence state is about what exists in the reviewed source set, not runtime outcome.

| S06 Test ID | Security relevance | Security concern / mapping | Required evidence class | Evidence status / residual |
|---|---|---|---|---|
| STR-01 | INDIRECT | Public app shell, redirect and host/environment identity must not expose private data or route to an unintended backend. | Source provenance + authorized anonymous runtime route trace. | BLOCKED; target/environment classification and public route evidence incomplete. |
| STR-02 | INDIRECT | Petugas entry route/assets are not authorization; protected APIs must remain gated and assets must not expose credentials. | Source asset inspection + authorized anonymous route/network evidence. | BLOCKED; route/asset manifest and host boundary incomplete. |
| STR-03 | DIRECT | Role navigation and page/action map must match Owner-approved permissions; hidden/visible UI cannot grant backend access. | Owner-signed role/action/scope policy + frontend source map; backend enforcement evidence separately. | PENDING; Owner matrix and final page/action mapping not closed. |
| STR-04 | DIRECT | Active roles' session eligibility and inactive PETERNAK denial; role dashboard does not prove API authorization. | Auth/profile source + isolated synthetic runtime session assertions. | BLOCKED; approved role policy, trigger/profile evidence and test authorization absent. |
| STR-05 | INDIRECT | Responsive UI must not accidentally reveal restricted fields/actions or bypass controls; visual review is not authorization proof. | Source/component map + authorized viewport evidence. | PENDING; visual/runtime evidence and Owner freeze incomplete. |
| STR-06 | DIRECT | Core negative authorization: wrong role, wrong scope/owner, direct table/API/RPC bypass and anonymous access. | Effective RLS/grants/ACL/function source + isolated negative runtime traces. | BLOCKED; authoritative backend evidence and runtime authorization absent. |
| AUTH-01 | DIRECT | Auth subject ↔ exactly one authoritative SUPERADMIN profile, role and active/approved state. | Auth trigger DDL/body, profile constraints/grants, issuer/audience and synthetic Auth assertions. | BLOCKED; authoritative trigger/profile evidence not closed. |
| AUTH-02 | DIRECT | ADMIN identifier normalization/collision must not bind an identity to the wrong profile, role or scope. | Canonicalization source/contract + collision-negative runtime fixtures. | BLOCKED; Owner normalization decision and authoritative Auth/profile evidence incomplete. |
| AUTH-03 | DIRECT | PETUGAS provisioning/approval/assignment must be trusted and scoped; no client self-promotion. | Edge Function/RPC source+hash, trigger DDL, caller/JWT contract, profile grants and synthetic assertions. | BLOCKED; register-staff provenance and P-08/P-13 unresolved. |
| AUTH-04 | DIRECT | Anonymous, unknown, invalid, disabled, unapproved and profile-less identities must not obtain protected sessions; errors must not enumerate accounts. | Auth lifecycle source + sanitized negative runtime outcomes and no-session assertions. | BLOCKED / NOT RUN. |
| AUTH-05 | DIRECT | Refresh, restore, logout, expiry, suspension and revocation must remove stale authority. | Session/revocation contract + redacted session event timeline and stale-token negative trace. | BLOCKED / NOT RUN; recovery/offboarding policy and runtime authorization absent. |
| AUTH-06 | DIRECT | Role/action/resource/scope enforcement; direct table/API/RPC denial; protected correction boundary. | Signed Owner matrix + effective RLS/grants/function owner/SECURITY DEFINER/search_path/EXECUTE ACL + negative tests. | BLOCKED; P-08/P-09/P-17 and backend evidence incomplete. |
| AUTH-07 | DIRECT | Farmer/animal relationship and region/assignment scope; parent and child rows independently authorized. | P-13 decision + relationship schema/policies/functions + two-principal synthetic isolation trace. | BLOCKED; relationship/assignment policy and effective backend evidence incomplete. |
| AUTH-08 | DIRECT | Provisioning, approval, role/status changes, self-approval and audit integrity cannot be escalated or spoofed. | Trusted trigger/provisioning source, grants/ACL, actor-target separation, audit schema and negative traces. | BLOCKED; Owner approval and effective function/trigger evidence incomplete. |
| DATA-01 | INDIRECT | Form-to-service command mapping must not let UI invoke unapproved operations or send caller-controlled authority fields. | Frontend/service source map + backend command allowlist/authorization contract. | PENDING; S05/S03 integration and signed permission map incomplete. |
| DATA-02 | DIRECT | Animal identity, IB association and ownership must not be forged or cross-linked across farmers/regions. | Canonical identity/relationship schema, effective RLS/function checks, synthetic cross-owner denial. | BLOCKED; P-13, lineage and backend evidence gaps. |
| DATA-03 | DIRECT | Reminder scheduler must not create clinical PKB result; manual examiner action requires explicit authority. | Machine identity/grants/job source + examiner permission decision + negative RPC/write trace. | BLOCKED; scheduler not verified/deployed and P-08 unresolved. |
| DATA-04 | DIRECT | Follow-up, birth report, birth confirmation and per-calf genealogy are distinct authorized actions. | Owner action policy, 1:N schema/FK/source, child-row policies, audited correction workflow. | BLOCKED; P-08/P-17 and D07 schema conformance gap. |
| DATA-05 | DIRECT | Read-back/reopen/relogin must not expose another user's records or stale cached private data. | Scoped read source/RLS + two-principal fresh-context negative trace. | BLOCKED / NOT RUN; effective row-scope and runtime evidence absent. |
| DATA-06 | INDIRECT | Idempotency/replay must not bypass approval, duplicate a privileged action or let retries change actor/scope. | Transaction/idempotency source + correlation/audit trace and controlled replay test. | PENDING/BLOCKED; operational contract and runtime authorization incomplete. |
| DATA-07 | DIRECT | Multi-row transaction must enforce authorization for every child and avoid partial/orphan records on failure. | Transaction/function source, FK/child RLS, atomicity evidence and authorized failure-injection trace. | BLOCKED; D07 schema and transaction evidence incomplete. |
| DATA-08 | DIRECT | Confirmed birth/protected facts can only be corrected through approved, reasoned and audited workflow; ordinary writes denied. | P-08/P-09/P-17/P-18 decisions + exact RPC/trigger/ACL + before/after audit trace. | BLOCKED; correction authority and backend evidence absent. |
| DATA-09 | DIRECT | Invalid or forged payload/status/FK/duplicate/actor fields must be rejected without partial writes or privilege side effects. | Validation/function source + effective grants/RLS + sanitized no-side-effect negative traces. | BLOCKED; runtime authorization and no-partial-write evidence absent. |
| DATA-10 | DIRECT | Search, filters, counts and child joins must obey server-derived region/ownership scope; forged filters cannot widen access. | RLS/query/RPC source + P-13 decision + two-region/two-farmer isolation traces. | BLOCKED; scope policy and effective enforcement not verified. |
| DEP-01 | INDIRECT | Anonymous deployment route must target the intended isolated environment; route reachability does not imply data permission. | Immutable deployment/environment provenance + authorized anonymous route/network evidence. | BLOCKED; environment classification and route proof incomplete. |
| DEP-02 | DIRECT | Petugas route and critical assets must not expose service-role credentials or bypass server-side authorization. | Built asset/source scan + environment config provenance + authorized network evidence. | BLOCKED; no current asset/secret-boundary proof in this supplement. |
| DEP-03 | INDIRECT | Release provenance links project/repo/branch/commit; necessary to identify which security source is deployed, but not a security PASS. | Control-plane deployment record + immutable Git commit/blob + environment mapping. | S06 marks provenance VERIFIED only; authorization security remains NOT VERIFIED. |
| DEP-04 | INDIRECT | Anonymous stability probe must stay within approved public routes and not inadvertently test protected endpoints or touch data. | Probe scope approval + sanitized anonymous route traces. | BLOCKED; public path and test authorization absent. |
| DEP-05 | DIRECT | Client demo must be isolated from Production, use synthetic identities/data, and avoid leaking private data or secrets. | Host/project/Auth issuer alignment, frontend config/source, synthetic fixture manifest and authorized network trace. | BLOCKED; staging/frontend isolation unresolved. |

### 4.1 Coverage conclusion

- 29/29 S06 IDs have an explicit security relevance classification.
- Direct relevance: STR-03, STR-04, STR-06, AUTH-01…AUTH-08, DATA-02…DATA-05, DATA-07…DATA-10, DEP-02, DEP-05.
- Indirect relevance: STR-01, STR-02, STR-05, DATA-01, DATA-06, DEP-01, DEP-03, DEP-04.
- No IDs are removed or renamed. The indirect/none distinction is not used to downgrade any S06 acceptance criterion.
- This is mapping completeness only, not evidence completeness and not test execution.

## 5. N-AUTH-01…N-AUTH-10 preservation and evidence mapping

The ten N-AUTH identifiers are retained exactly from S02/S09. They remain negative subcases attached to existing S06 IDs, not new top-level test IDs.

| N-AUTH ID | Negative authorization scenario | Existing S06 linkage | Evidence needed for closure | Current disposition |
|---|---|---|---|---|
| N-AUTH-01 | Client-controlled requested_role attempts self-promotion during signup/provisioning. | AUTH-08 | Exact Auth trigger/provisioning source, metadata handling, authoritative role assertion, no privilege side effect. | NOT RUN; trigger source/deployment provenance BLOCKED. |
| N-AUTH-02 | User attempts direct self-update of role/status/active/region/farmer linkage. | AUTH-08, STR-06 | Effective column grants/RLS, denied API write, unchanged authoritative profile. | NOT RUN; effective grants/policies BLOCKED. |
| N-AUTH-03 | Anonymous/invalid caller attempts privileged staff provisioning/approval. | AUTH-03, AUTH-04, AUTH-08 | Edge Function/RPC source/hash, JWT/caller contract, EXECUTE ACL, sanitized denial/no side effect. | NOT RUN; function and deployment evidence BLOCKED. |
| N-AUTH-04 | Self-approval, actor=target, replay or concurrent approval race. | AUTH-08, AUTH-05 | Owner SoD decision, actor-target checks, atomic state transition, correlation/audit and race trace. | NOT RUN; P-09 and runtime authorization absent. |
| N-AUTH-05 | Stale token after suspension, role removal or scope revocation. | AUTH-05 | Revocation/current-state mechanism, redacted token/session timeline, post-revocation denial. | NOT RUN; lifecycle contract and runtime authorization absent. |
| N-AUTH-06 | Authenticated user with wrong business role calls protected RPC/command. | AUTH-06, STR-06 | Function source, owner, SECURITY mode, ACL, internal role/action/scope checks and denied trace. | NOT RUN; RPC catalog/source and effective ACL not closed. |
| N-AUTH-07 | PUBLIC/anon/wrong-role caller invokes SECURITY DEFINER or exploits unsafe search_path. | AUTH-06, AUTH-08 | Exact function DDL/body, owner attributes, fixed search_path, schema qualification, EXECUTE ACL and negative trace. | NOT RUN; only a reported historical catalog summary exists; exact function-level evidence is incomplete. |
| N-AUTH-08 | ADMIN/PETUGAS forges region filter, parent UUID or child UUID to cross scope. | AUTH-07, DATA-10, STR-06 | P-13 decision, two-region/two-farmer synthetic fixtures, parent+child policy/function proof and denial trace. | NOT RUN; scope policy and runtime authorization absent. |
| N-AUTH-09 | Inactive PETERNAK or unverified same-name farmer attempts access. | STR-04, AUTH-07 | Owner inactive-state confirmation, no-session/no-data assertions, verified relationship source and negative trace. | NOT RUN; PETERNAK inactive in source baseline; no runtime proof. |
| N-AUTH-10 | Ordinary actor attempts direct UPDATE/DELETE/generic RPC on confirmed birth/calf/genealogy. | AUTH-06, AUTH-08, DATA-08 | Protected-field decision, direct-path effective denial, approved correction workflow source and audit trace. | NOT RUN; P-17/P-08 and effective backend enforcement absent. |

**Preservation rule:** S06 may link these subcases to its existing IDs and evidence columns, but must not create N-AUTH-11 or replace the canonical IDs.

## 6. Source vs runtime claim audit

| Claim / statement | Correct evidence type | Present source evidence | Runtime status | Allowed wording |
|---|---|---|---|---|
| D01–D08 are Owner-approved business semantics | Owner decision source | S02 cites Owner decision #7768546915 | Not applicable to runtime | OWNER-APPROVED BUSINESS SEMANTICS; NOT A ROLE GRANT |
| P-08/P-09/P-13/P-17 unresolved | Issue/decision register source | S02 WC04 and S06 dependency register | No runtime conclusion | OPEN / PENDING OWNER DECISION |
| 29 S06 IDs and N-AUTH-01…10 exist | Immutable matrix/crosswalk source | S06 blob 50c7…; S09 blob d88a… | Tests NOT RUN | SOURCE-DOCUMENT VERIFIED |
| RLS enabled / policy count / function ACL summary | Catalog observation in referenced report | STAGING_AUTH_RLS_FUNCTION_SECURITY_REVIEW.md says target was Production and reports a historical catalog query | Not independently re-run by S09; not staging evidence | REPORTED HISTORICAL PRODUCTION-CATALOG OBSERVATION; REVALIDATION REQUIRED |
| Staging has zero tables / empty migration history | Catalog snapshot reported in migration reconciliation | STAGING_MIGRATION_RECONCILIATION.md dated 2026-12-16 | Not revalidated; current staging unknown | REPORTED HISTORICAL STAGING SNAPSHOT; CURRENT STATE UNKNOWN |
| Auth trigger trusts requested_role / auto-approves PETUGAS | Reported production function-source finding | Same staging security review reports the Production trigger body reads raw_user_meta_data.requested_role and approves PETUGAS | No invocation by S09; exact source hash/DDL and current version not attached to this supplement | REPORTED SOURCE FINDING — CRITICAL; EXACT SOURCE/DEPLOYMENT HASH REQUIRED |
| register-staff Edge Function verify_jwt=false | Prior S09/S02 metadata report | S09/S02 documentation reports ACTIVE v1 and verify_jwt=false in a staging register | No invocation; caller/auth contract not proven | REPORTED CONFIGURATION METADATA ONLY; SAFETY UNKNOWN |
| All 15 public tables have RLS / 26 policies / 18 functions catalogued | Reported catalog summary | STAGING_AUTH_RLS_FUNCTION_SECURITY_REVIEW.md | Not current staging; no exact table-by-table policy/ACL payload attached here | HISTORICAL REPORTED SUMMARY; NOT SECURITY PASS |
| DEP-03 VERIFIED | S06 deployment provenance row | S06 source says deployment ID/project/repo/branch/commit/alias linkage verified | Does not test Auth/RLS or private data access | DEPLOYMENT PROVENANCE VERIFIED ONLY |
| SECURITY DEFINER functions enforce correct authorization | Function body + owner/ACL + runtime negative evidence required | Report summary mentions selected function checks; complete inventory absent | NOT RUN | UNKNOWN / NOT VERIFIED |
| anon cannot execute privileged RPCs | Effective ACL plus current target and negative request evidence | Historical catalog report says anon denied for 18 inspected functions | Not revalidated and not staging | REPORTED HISTORICAL ACL OBSERVATION; CURRENT EFFECTIVE ACL UNKNOWN |
| No secrets in browser assets | Build artifact scan + deployed asset evidence | Not supplied by S02/S06/S09 source baseline | NOT RUN | UNKNOWN / NOT VERIFIED |
| Staging is isolated from Production | Frontend config, project ref, Auth issuer, DB/function target and network evidence | Migration reconciliation reports reference frontend source had literal Production project URL/key | No authorized network/runtime inspection by S09 | BLOCKED; DO NOT CONNECT OR TEST UNTIL ISOLATION PROVEN |

### 6.1 Critical evidence-quality issue

The document named STAGING_AUTH_RLS_FUNCTION_SECURITY_REVIEW.md is titled as a staging security review but its own “Target inspected” line names Production Supabase project `ulrkpktdtchsrcdoevum`. S09 therefore does not treat its 15-table/26-policy/function findings as staging evidence. The report also describes the production Auth trigger reading user-editable `raw_user_meta_data.requested_role` and auto-approving PETUGAS. This is a **critical reported source risk** that must be reconciled by S03/L00 with exact trigger DDL/body, owner/security mode, source hash and target environment before any staging implementation or test. S09 did not access Production or invoke the trigger.

The migration reconciliation report separately identifies staging `lziabmwnnpfzzleiujdz` as empty at its dated snapshot and reports that the reference frontend source hard-codes a Production project URL/publishable key. Until a dedicated staging frontend config and host/project/Auth/database/function alignment are proven, no transactional demo or runtime security test should be pointed at that frontend.

## 7. Default-deny / least-privilege control checklist

| Control | Source-level acceptance requirement | Current evidence status |
|---|---|---|
| Identity | Verified JWT sub/auth.uid() maps to one authoritative profile; actor is never client-selected. | BLOCKED — trigger/profile source and issuer/audience evidence incomplete. |
| Eligibility | Active/approved account and approved role required; missing/disabled/unapproved fails closed. | BLOCKED — lifecycle source and runtime assertions absent. |
| Role/action | Explicit Owner-signed action grants only; unapproved action is not granted. | OPEN — P-08 and complete permission matrix unsigned. |
| Resource/scope | Server-derived farmer/region/assignment scope on every read/write; parent and child independently checked. | OPEN/BLOCKED — P-13 and effective policies/functions absent. |
| RLS | Effective policy expressions, command, USING/WITH CHECK, role targets, FORCE state, view behavior and grants. | BLOCKED — exact current target catalog evidence missing. |
| Grants | Role attributes/membership, schema/table/column/sequence/default privileges, function EXECUTE ACL. | BLOCKED — effective complete grant inventory absent. |
| SECURITY DEFINER | Exact body, owner attributes, search_path, schema qualification, EXECUTE allowlist and internal auth checks. | BLOCKED — function-level evidence incomplete. |
| Edge Function | Source/deployed hash, JWT verification, caller policy, secret custody, machine/user separation and safe errors. | BLOCKED — current source/deployment proof absent. |
| Auth trigger | No privilege assignment from user-editable metadata; trusted server provisioning only. | CRITICAL REPORTED RISK — exact current target/source reconciliation required. |
| Session/revocation | Stale tokens cannot retain revoked role/scope; logout/recovery behavior deterministic. | BLOCKED — lifecycle contract and runtime evidence absent. |
| Audit | Server-generated, append-only, actor/approver/correlation data, atomic with protected writes, restricted read/export. | OPEN/BLOCKED — schema and effective ACL evidence absent. |
| Environment | Frontend host, Supabase project, Auth issuer, DB and Edge Functions are the same approved isolated staging target. | CRITICAL BLOCKER — source report flags Production literal wiring; current isolation not proven. |
| Machine identity | Scheduler has narrow reminder-only grants; cannot create clinical PKB result, confirm birth or correct data. | BLOCKED — scheduler engine/job/identity/grants not verified. |

## 8. Residual risk register

| Risk ID | Severity | Residual risk | Affected tests | Closure owner / evidence |
|---|---|---|---|---|
| RR-01 | CRITICAL | Reported Production Auth trigger trusts user-editable requested_role and auto-approves PETUGAS; current source/deployment mapping not attached. | AUTH-01/03/04/08; N-AUTH-01/03 | S03 + L00: exact DDL/body/hash/target and trusted replacement design; no Production change by S09. |
| RR-02 | CRITICAL | Reference frontend source reportedly contains a literal Production Supabase target, while staging snapshot is reported empty. | DEP-01/02/05; STR-01/02; AUTH-01..08; DATA-01..10 | S01/S03/L00: dedicated staging frontend build config and verified host/project/Auth/DB/function alignment. |
| RR-03 | HIGH | No signed role × action × resource × scope permission matrix; P-08/P-09/P-13/P-17 remain open. | STR-03/04/06; AUTH-03/06/07/08; DATA-02..10 | Owner/L00: explicit action-level decisions, second-person rule, relationship and protected-correction policy. |
| RR-04 | HIGH | Effective current RLS, FORCE state, policies, role memberships, table/column grants and default privileges not evidenced for approved staging target. | STR-06; AUTH-06/07; DATA-02/04/05/07/08/10 | S03: authorized sanitized catalog export with project ref, capture time and complete definitions. |
| RR-05 | HIGH | SECURITY DEFINER function inventory/owners/search_path/EXECUTE ACL and complete source not evidenced. | STR-06; AUTH-06/08; N-AUTH-06/07/10 | S03: exact function definitions, owners/attributes, ACL and negative tests after authorization. |
| RR-06 | HIGH | register-staff verify_jwt=false metadata reported without full caller contract, exact deployed source or environment provenance. | AUTH-03/04/08; N-AUTH-03 | S02/S03: source/hash/config, independent caller auth, narrow scope and safe denial evidence. |
| RR-07 | HIGH | Staging snapshot reports empty schema/migration history and four ledger/source mismatches; migration lineage incomplete. | AUTH-01/03/06/08; DATA-01..10 | S03: exact migration files/ledger mapping, full clean-install chain and approved staging evidence. |
| RR-08 | HIGH | D07 one-birth-to-many-calves target conflicts with reported single-calf QA shape; child authorization/correction semantics incomplete. | DATA-04/07/08/10; AUTH-07/08 | S03/S04/Owner: approved normalized schema, child-scope policies and per-calf authority. |
| RR-09 | HIGH | Session expiry/revocation/recovery/offboarding behavior not evidenced. | AUTH-04/05/08; N-AUTH-04/05 | S02/S03/Owner: lifecycle contract, current-state/revocation mechanism and stale-token tests. |
| RR-10 | HIGH | Audit append-only behavior, atomicity, protected reads/export and retention not verified. | AUTH-08; DATA-06/07/08/09 | S02/S03/S04: schema, grants, trigger/function source and authorized audit evidence. |
| RR-11 | MEDIUM | UI route/menu and responsive layout may be mistaken for backend authorization or may expose controls/fields. | STR-02/03/05; DATA-01; DEP-02 | S05/S01: role/action/source map and sanitized authorized viewport/asset review. |
| RR-12 | MEDIUM | DEP-03 deployment provenance VERIFIED could be misread as security assurance. | DEP-03 | S06: preserve explicit “provenance only, not security PASS” qualification. |
| RR-13 | MEDIUM | Anonymous stability checks could drift into protected endpoint probes without an explicit scope. | STR-01/02; DEP-01/04 | L00/S01/S06: approved public-route allowlist and stop conditions. |
| RR-14 | HIGH | Scheduler/service principal privileges and separation from human actor are not proven. | DATA-03/06/09; AUTH-06 | S03/S04: distinct machine identity, least-privilege grants, exact job source and reminder-only negative assertions. |

## 9. Runtime authorization and evidence dependencies

No runtime authorization is granted by this task. Before any runtime security test, L00 must separately approve all of the following:

1. Exact isolated staging project ref and proof the app host, Supabase URL, Auth issuer, database and deployed Edge Functions all target it.
2. Exact commit/build and configuration provenance; no hard-coded Production target or browser-exposed service-role secret.
3. Synthetic-only identities and fixtures, including two disjoint region/farmer principals for isolation checks; no operational/client data.
4. Exact permitted endpoints, operations and read/write scope; no broad “security testing” authorization.
5. Test owner, time window, evidence capture/redaction, cleanup/rollback and stop conditions.
6. Explicit confirmation that Production, approved Beta baseline, client live data and unrelated projects are excluded.

Until then: no login, signup, password recovery, role switching, table query, RPC/Edge Function call, HTTP probe to protected paths, migration, policy/grant inspection against live DB, or write-capable test.

## 10. Delta requested from S06

S06 should incorporate the following as references/notes in its existing Master Matrix, retaining sole matrix ownership:

1. Attach this supplement as the evidence-quality/security relevance companion to the 29-ID matrix.
2. Mark all 29 IDs with the DIRECT/INDIRECT classification in Section 4. No test IDs are added or removed.
3. Preserve N-AUTH-01…10 and their existing S06 linkages in Section 5.
4. Add explicit evidence-class distinction: repository source document, exact source code/DDL, reported historical catalog observation, current authorized runtime observation, and NOT RUN.
5. Qualify DEP-03 VERIFIED as deployment provenance only; never security PASS.
6. Record RR-01/RR-02 as critical residual risks, with precise wording “reported in source document; current target not independently verified by S09.”
7. Keep all runtime security tests NOT RUN; do not upgrade any row on the basis of source-document presence or deployment READY.
8. Keep S06 as the only owner/editor of the Master Matrix; S09 supplies this delta only.

## 11. Final disposition and attestation

- **29-ID security relevance mapping:** COMPLETE at documentation level (29/29).
- **N-AUTH-01…10 preservation and linkage:** COMPLETE at documentation level (10/10).
- **Default-deny / least-privilege / actor-action-resource-scope reconciliation:** COMPLETE at requirements level; effective enforcement UNKNOWN/BLOCKED.
- **Source/runtime claim audit:** COMPLETE for reviewed artifacts; reported historical catalog claims are explicitly not promoted to current staging/runtime evidence.
- **Backend authoritative evidence:** BLOCKED.
- **Owner action-level permissions:** OPEN.
- **Runtime security authorization:** NOT GRANTED.
- **Runtime security tests:** NOT RUN.
- **Security PASS / sign-off:** NOT ISSUED.

**STRICT READ-ONLY ATTESTATION:** only GitHub repository documentation and Issue #38 references were read. No Production or staging login/access, database/catalog query, Auth/RLS/grant/policy change, RPC/Edge Function invocation, SQL/migration, secret/configuration/deployment change, operational data access, or runtime test was performed.

**End of S09 Security Evidence Supplement WC04.**
