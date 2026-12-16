# KIBAR Lite 8.0 — Security & Access QA Crosswalk (WC04)

**Staff:** S09 — Security & Access QA Engineer  
**Reporting:** L00 — Project Commander  
**Work cycle:** WC04 Support  
**Status:** DOCUMENTATION CROSSWALK — SECURITY SIGN-OFF BLOCKED  
**Authority:** STRICT READ-ONLY  
**Runtime security tests:** NOT RUN

## 1. Purpose and authority boundary

This document supplies the security/access-control crosswalk for the S06-owned WC04 Master Traceability Matrix. It is not a second master matrix, does not replace any test ID, and does not authorize implementation or runtime activity.

S06 remains the sole owner of the 29-test Master Traceability Matrix. S09 maps security acceptance criteria, role/action/resource boundaries, N-AUTH-01…10, evidence requirements and dependencies to those existing IDs.

No Production login, Auth action, database/catalog query, RLS/grant change, SQL/migration, RPC/Edge Function invocation, secret/configuration access, deployment, or data mutation was performed or authorized by this workstream.

### 1.1 Evidence classification

| Label | Meaning |
|---|---|
| OWNER-APPROVED | Explicit Owner decision evidenced in the cited record; scope is limited to what was actually approved. |
| VERIFIED-IN-SOURCE | Present in a fetched, identified source/document; does not prove deployed behavior. |
| VERIFIED-RUNTIME | Runtime observation with environment, time and evidence provenance; none is claimed by S09. |
| PROPOSED | Design or candidate permission/control; not an approved grant and not proof of deployment. |
| UNKNOWN | Evidence not available or not authoritative enough to conclude. |
| BLOCKED | A prerequisite or authorization/evidence dependency prevents closure. |
| NOT RUN | Test was not executed. It is not PASS or FAIL. |

### 1.2 Governing decisions

- D01–D08 are OWNER-APPROVED business semantics under Owner decision #7768546915. They do not grant a role permission to perform an action.
- No signed Owner action × resource × scope permission matrix was identified in the reviewed Issue #38 evidence.
- P-08 (role/action/scope), P-09 (second-person approval/SoD), P-13 (farmer verification/assignment/transfer/sharing), and P-17 (protected birth fields/correction authority) remain OPEN/TBD.
- PETERNAK remains INACTIVE. No login, route, dashboard, or data-access permission is implied.
- Therefore, any positive operational permission not explicitly signed by the Owner is DENY / NOT GRANTED for authorization design and acceptance purposes.
- UI visibility, role labels, authenticated status, a client-supplied identifier, or a proposed backend diagram is not authorization evidence.

## 2. Source baseline and provenance

| Source | Immutable identity / location | Use in this crosswalk |
|---|---|---|
| S02 WC04 Security Authorization Closure | Issue #38 comment #7772630503; branch docs/s02-security-authorization-closure-wc04; commit ae735563c419d68f63a16837bcc60dfa8ad58d94; blob d9e74fa3c2ba004b34302b500877be60a1dfb405 | Governing deny-by-default, role/action/resource analysis, P-08/P-09/P-13/P-17 and N-AUTH register. |
| S03 WC04 Schema/Provenance Closure | Issue #38 comment #7772672349; branch docs/s03-schema-provenance-closure-wc04; commit 362bb1d517d7ea298435d1c69cf3cf3a0292726b; blob 29869cb291e178ff53abf8ed6219642d975d32f0 | Backend evidence gaps, schema/provenance status and D07 qualification. |
| S06 WC03 QA Blueprint | Issue #38 comment #7770449903; commit be5b1092a1b7cbe59542e9b322bb62b1f5a6a54f; blob c327fcde3f47953a7973d22a73412b581ac637a3 | Original 29-test acceptance catalogue and runtime gate principles. |
| S06 WC03 Matrix | Issue #38 comment #7772281759; branch docs/s06-wc03-master-traceability-draft; commit c603a7e057c79408db2f8e6f645afb45d8eb524c; blob cd40eae45571c17fcda91e9f2a0ed628f148dd8c | Historical WC03 traceability baseline. |
| S06 WC04 Master Matrix checkpoint | Issue #38 comment #7775069471; branch docs/s06-wc04-master-traceability; commit fc3d3185ec7083f682c1aa4cd5c5d3aa02b39b89; blob 50c7d728cda7bf70a510cd2acfdab954de208467 | Current 29-ID crosswalk target and status baseline. |
| S01 WC04 Architecture Integration Review | Issue #38 comment #7772591676; branch docs/s01-architecture-integration-review-wc04; commit 5d7a338f602aaeca3c39920afe04d2b06fae87c0; blob f8637521a779438a631bf1c6e0e32920d0abfc52 | JWT/server trust boundary, environment separation and backend command-boundary dependencies. |
| S02 WC03 Auth Cross-Review | Issue #38 comment #7772086540; branch docs/s02-auth-cross-review-wc03; commit 15f3d7576ead432e3a8df731850ec819114f52a8; blob 3ca26bbee44417d4c4bf1a5c872dc3449ac0291d | Historical role proposal conflicts and frontend/backend risk context. |
| S03 WC03 Backend Blueprint | Issue #38 comment #7772172232; branch docs/s03-backend-database-blueprint-wc03; commit 0e97603ba4fbd7441051ad80ca0d069477b7d8af; blob 6e461b4b14dd115cd65306f07e72b0d30e314eaf | Proposed RLS/RPC/function/scheduler controls; not deployed truth. |

The S06 WC04 checkpoint reports 29/29 original test IDs and N-AUTH-01…10 present. S09 preserves those identifiers and adds security mapping only.

## 3. Authentication and authorization acceptance criteria

### AC-2 — Authentication, session and authorization

| AC | Acceptance criterion | Required authoritative evidence | Current disposition |
|---|---|---|---|
| AC-2.1 Identity binding | Verified Auth subject/JWT sub/auth.uid() resolves to exactly one authoritative profile; no client-selected UID/profile binding. | Auth issuer/audience configuration, trigger/profile source, unique constraints, deployed version and sanitized identity assertions. | BLOCKED |
| AC-2.2 Account eligibility | Protected access requires current authoritative account state (active/approved/not suspended) and approved role. Missing, disabled, unapproved or profile-less identities fail closed. | Account lifecycle contract, exact Auth/profile schema and trigger, server-side checks, revocation strategy. | BLOCKED |
| AC-2.3 Role/action/resource/scope | Every protected command/read checks actor, action, resource, tenant/farmer relationship and geographic/assignment scope on the server. | Owner-signed permission matrix plus effective RLS/grants/function/API evidence. | BLOCKED — P-08/P-13 |
| AC-2.4 Session lifecycle | Restore/refresh/logout/expiry/revocation do not preserve authority after account or scope revocation. | Session contract, token issuer/claims, current-state recheck or revocation/version mechanism and negative traces. | BLOCKED |
| AC-2.5 Deny-by-default | No grant is inferred from role name, UI visibility, authentication alone, client metadata, guessed IDs or proposed architecture. Unknown action/scope is denied. | Effective grants, RLS policies, function ACL and negative-test evidence. | POLICY BASELINE SET; ENFORCEMENT UNKNOWN |
| AC-2.6 Least privilege | Human and machine identities receive only explicitly approved operations, columns, rows and scopes; no blanket global/destructive privilege. | Role attributes/membership, table/column grants, RLS, function owner/ACL and machine identity inventory. | PROPOSED; NOT VERIFIED |
| AC-2.7 Protected changes | PKB result, birth confirmation, confirmed-birth correction, ownership transfer, role approval and audit access are separate actions with explicit authority. | Owner P-08/P-09/P-13/P-17/P-18 decisions and command-level evidence. | BLOCKED |
| AC-2.8 Safe failure | Unauthorized/forbidden/expired requests fail without leaking account existence, PII, secrets, SQL, stack traces or partial writes. | Sanitized error contract, server logs with redaction, no-session/no-write assertions. | BLOCKED / NOT RUN |

### AC-3 security-relevant integrity criteria

1. A client cannot choose or alter its authoritative role, approval state, active status, region, assignment or farmer ownership link.
2. Direct table writes cannot bypass the approved domain command, protected-state rules, validation, transaction boundary or audit.
3. Parent and child records are independently scope-checked; a valid parent UUID does not authorize arbitrary child UUID access.
4. Business write and audit event are atomic; retries are idempotent according to the approved contract.
5. Confirmed birth and genealogy cannot be changed through generic UPDATE/DELETE or an unrelated RPC.
6. A reminder worker cannot create a clinical PKB result, confirm a birth, change ownership or inherit a human role.
7. Authorization is derived from verified server context and current trusted state, never from browser state or user-controlled request metadata.

## 4. Actor × action × resource × scope review

**Important:** This is a policy disposition, not an implementation grant. “Candidate” identifies a role appearing in the proposed product model; it does not approve its permissions.

| Actor / principal | Resource and action family | Permission status | Required boundary / decision |
|---|---|---|---|
| ANON | Public shell and explicitly public assets | Limited public reachability only, subject to route/environment approval | No private profiles, farmer/animal/IB/PKB/birth/audit data; no privileged RPC or provisioning. |
| ANON | Register, provision, approve, change role/status, invoke privileged command | DENY-BY-DEFAULT | Trusted onboarding policy, caller/JWT verification, server-fixed role and no self-approval. |
| SUPERADMIN | Global dashboard/admin reads | PROPOSED, not approved | Owner must define resource classes, geographic scope, sensitive-field masking and audit. “Global” is not implied by role name. |
| SUPERADMIN | Staff creation/approval/suspension/role change | PROPOSED / TBD | Explicit target-role ceiling, actor≠target, self-approval prohibition, second-person rule and recovery/offboarding. |
| SUPERADMIN | IB/PKB/birth/ownership/correction writes | NOT APPROVED | Each domain action and scope needs a separate Owner grant; admin title does not imply clinical or correction authority. |
| SUPERADMIN | Permanent delete, identity merge/split, repair/spam purge | NOT APPROVED | Explicit destructive-action grant, target scope, confirmation, audit and recovery policy. |
| ADMIN | Dashboard/search/report within assigned region | PROPOSED, not approved | Scope must be server-derived from trusted assignment; filters cannot expand it. |
| ADMIN | IB, PKB, follow-up, birth or animal writes | NOT APPROVED pending P-08 | Per-action grant, assigned-record scope, validation and audit. |
| ADMIN | Confirm birth, correct protected facts, transfer ownership | NOT APPROVED | P-08/P-09/P-13/P-17 and SoD approval required. |
| ADMIN | Provision/approve/suspend staff | NOT APPROVED | Owner must define whether ADMIN can manage PETUGAS, target-role limit and region boundary. |
| PETUGAS | Dashboard and assigned operational records | PROPOSED, not approved | Current assignment and row scope verified server-side for every request. |
| PETUGAS | IB creation / follow-up / birth report | PROPOSED / TBD | Distinguish birth report from confirmation; action-specific scope and audit. |
| PETUGAS | Manual PKB examination/result | NOT APPROVED pending P-08 | Examiner identity/qualification/assignment and exact IB linkage. |
| PETUGAS | Birth confirmation / protected correction / ownership transfer | NOT APPROVED | Separate authority and approval; no implication from operational role. |
| PETUGAS | Provision accounts, change role/status, global audit, destructive admin action | DENY-BY-DEFAULT | No blanket account/global/destructive privilege. |
| PETERNAK | Login, dashboard, search, linked animal/record read | INACTIVE / DENY | Remains inactive unless Owner explicitly activates and approves verified relationship policy. |
| PETERNAK | Create/update IB, PKB, birth, ownership or administrative records | DENY-BY-DEFAULT | Requires separate future Owner policy even if role is later activated. |
| SYSTEM / SCHEDULER | Eligible PKB reminder/task creation only | PROPOSED, not approved/deployed | Separate machine identity; reminder-only grant; idempotent; no clinical result or human-role inheritance. |
| SYSTEM / SCHEDULER | PKB result, birth confirmation, ownership, protected correction | DENY | Explicitly outside proposed reminder-only purpose. |
| SERVICE ROLE / BACKEND WORKER | User-scoped domain request | No blanket permission | Never expose service key in browser; derive human actor from verified JWT; narrow server-side command; machine identity separated. |

### 4.1 Resource boundaries

| Resource | Required authorization boundary | Forbidden shortcut |
|---|---|---|
| Profiles/account state | Self-read of minimum profile only if effective policy permits; role/status/scope changes through trusted provisioning only. | Client metadata, direct self-update, profile ID substitution. |
| Farmer profile/ownership | Verified relationship, approved staff assignment and geographic scope. | Name/phone match, forged farmer ID, unapproved transfer or shared visibility. |
| Animal identity/external identifiers | Canonical immutable animal UUID; alias uniqueness scoped to issuer/namespace; parent and child scope. | Client UUID substitution, cross-owner linking, generic delete/merge. |
| IB cycles | Authorized actor and verified animal relationship; distinct genuine same-day cycles. | Treating same date as duplicate identity or using client-supplied owner/actor. |
| PKB reminders/examinations | Reminder and clinical result are separate resources; manual examiner command only after P-08. | Scheduler or reminder endpoint writing clinical result. |
| Follow-up/birth/calf/genealogy | Separate task, birth report, confirmation and per-calf resources; every child row checked. | Closing follow-up creates birth; parent access implies arbitrary child access. |
| Confirmed birth protected fields | Read only within scope; correction through explicit reasoned and audited workflow with approved requester/executor/approver. | Direct UPDATE/DELETE, generic RPC, UI status toggle, SECURITY DEFINER bypass. |
| Audit | Append-only server-generated event; restricted read/export by approved scope. | Client forge/edit/delete, actor spoofing, unrestricted export. |
| Repair/spam/recovery queues | Explicit operational/admin scope and narrow command. | PUBLIC/anon RPC, broad permanent delete, function-owner privilege bypass. |

## 5. Trust boundaries and backend evidence requirements

### 5.1 JWT and identity trust boundary

Required contract (acceptance requirement; not a claim about current deployment):

1. Verify JWT signature, issuer, audience, expiry and intended project/environment at the trusted server boundary.
2. Derive actor identity from verified JWT subject / auth.uid(); never trust a client-supplied actor UID, role, status, region or farmer ID.
3. Bind the subject to one authoritative profile; reject missing, duplicate, disabled, unapproved or inconsistent profile state.
4. Re-check current authoritative role/status/scope for sensitive commands, or demonstrate a safe revocation/version strategy. A stale but cryptographically valid token must not preserve revoked business authority.
5. User-scoped Edge Functions require verified JWT by default. A verify_jwt=false endpoint is not accepted as safe solely from its metadata; an independently authenticated machine-to-machine contract, exact source and narrow scope would be required.
6. Service-role credentials remain server-only. They must not become a browser capability or erase the human actor's authorization boundary.
7. Preview/staging/demo/production issuer, project ref, keys, functions and deployment host must be aligned and isolated. A token from one environment must not authorize another.

### 5.2 RLS evidence package

For each exposed table/view/materialized view and each relevant database role, require:

- Exact environment/project ref, capture timestamp and source identity.
- Table/view inventory, owner, RLS enabled/forced state and view security behavior.
- Full effective policy definitions including command, USING, WITH CHECK, roles and permissive/restrictive composition.
- Role memberships, inherited roles, table/column privileges, schema USAGE and default privileges.
- Parent and child row-scope design; relationship joins must use trusted identity and verified ownership/assignment.
- Effective behavior for anon, authenticated wrong-role, authenticated correct-role/out-of-scope and approved service principal.
- Sanitized direct API denial evidence for SELECT/INSERT/UPDATE/DELETE as applicable.
- Evidence must distinguish policy presence from policy correctness and actual effective grants.

**Current status:** S02/S03 reports identify proposed RLS and a staging metadata snapshot, but current effective operational RLS semantics and all relevant grants are not closed by the authoritative evidence package. S03 reports seven staging public tables with RLS enabled in a historical metadata snapshot; that does not prove safe policies or current runtime behavior. Six RLS-enabled tables without policies were reported in an earlier S03 security observation; this may be deny-by-default if access is via guarded RPC, but requires verification, not assumption.

### 5.3 Grants and column-level controls

Require exact evidence for:

- Role attributes (SUPERUSER, BYPASSRLS, CREATEROLE, replication) and role membership/inheritance.
- Schema USAGE/CREATE; table SELECT/INSERT/UPDATE/DELETE/TRUNCATE/REFERENCES/TRIGGER.
- Column-level SELECT/INSERT/UPDATE grants, especially profile role/status/active/region/farmer linkage and confirmed-birth protected fields.
- Sequence privileges, views/materialized views, function EXECUTE and default privileges.
- Revocation from PUBLIC/anon where not explicitly required; explicit minimal grants to approved principals.
- Effective privilege calculation, not just a migration snippet or intended grant list.

**Current status:** authoritative effective grant/role-membership evidence remains BLOCKED.

### 5.4 RPC and SECURITY DEFINER

For every callable RPC/function, require:

- Exact schema/name/signature, source body and immutable source/deployment provenance.
- Owner role and owner attributes; whether owner can bypass RLS or is superuser.
- SECURITY INVOKER/DEFINER mode; fixed safe search_path; schema-qualified object references; no unsafe dynamic SQL.
- EXECUTE ACL for PUBLIC, anon, authenticated and service_role; explicit allowlist.
- Internal verification of JWT actor, active/approved profile, business role, action and resource scope.
- No trust in user-controlled metadata, arbitrary IDs, caller-supplied role or client-set session variables.
- Direct table bypass denial, wrong-role denial, out-of-scope parent/child denial and safe error evidence.
- Audit event written atomically with the business change.

**Current status:** S02/S03 classify these controls as proposed or blocked pending exact function definitions, owner/search_path/ACL and effective evidence. S02 reports a staging register-staff function as ACTIVE v1 with verify_jwt=false; it was not invoked. The metadata alone proves neither exploitability nor safety. Exact deployed source, caller checks, trigger DDL and environment provenance remain required.

### 5.5 Edge Functions and service credentials

Require source hash tied to deployed version, environment/project identity, JWT verification setting, caller contract, authorization logic, secret custody, outbound scopes, replay/rate limits, sanitized errors and audit. User endpoints must not rely on a browser-supplied role. Any M2M exception requires explicit approval, independent authentication, narrow allowlist and replay protection.

### 5.6 Auth trigger and profile provisioning

Require exact trigger DDL/body, trigger owner/security mode, search_path, grants, profile uniqueness, role/status assignment logic, handling of user metadata, signup lifecycle and failure behavior. Client-supplied raw_user_meta_data.requested_role must never grant SUPERADMIN/ADMIN/PETUGAS or approval. Role assignment and approval are trusted server/Owner-controlled decisions.

### 5.7 Scheduler identity

Require engine/install state, job definition, credential custody, distinct machine principal, minimal grants, schedule/timezone/catch-up behavior, run audit and idempotency. The proposed scheduler scope is reminder/task-only. S03 reports pg_cron available but not installed in the cited snapshot; availability is not activation and no scheduler readiness is inferred.

## 6. Default-deny and least-privilege requirements

| Control | Required acceptance rule | Evidence needed |
|---|---|---|
| Unknown actor/role | Deny protected operation | Sanitized denial and no side effect |
| Missing/invalid/expired JWT | No protected session/data/command | Auth result, no-session assertion, safe response |
| Disabled/unapproved/profile-less account | Deny protected operation | Authoritative profile state and denial |
| Unapproved action | No positive grant inferred | Signed Owner matrix; deny result |
| Wrong role | Deny even if authenticated | Wrong-role negative test and effective function/RLS proof |
| Wrong geographic/ownership scope | Deny parent and child resource | Synthetic disjoint principals, forged-filter/UUID denial |
| Direct table write | Deny browser-role bypass | Effective grants/RLS plus direct API negative evidence |
| PUBLIC/anon function execution | Deny unless specifically and safely approved | Function ACL and invocation evidence |
| Sensitive correction | Deny ordinary mutation; allow only approved audited workflow | P-08/P-09/P-17, correction command and audit evidence |
| Service principal | Narrow machine-only capability | Identity, credentials boundary, grant allowlist and audit |
| Revoked session | Current sensitive action denied | Revocation/version mechanism and stale-token negative test |
| Destructive action | No blanket permission | Explicit action/scope approval, confirmation and recovery controls |

Least privilege is evaluated across principal, action, resource, column, row, tenant/geography, time and lifecycle—not only the role label.

## 7. N-AUTH-01…10 security negative-test crosswalk

All cases below are specified only. Every runtime execution is NOT RUN pending separate written staging authorization and approved synthetic fixtures.

| ID | Adversarial case | Required denial/control | Existing S06 test linkage | Evidence required |
|---|---|---|---|---|
| N-AUTH-01 | Client injects raw_user_meta_data.requested_role as SUPERADMIN/ADMIN | Trusted provisioning ignores/rejects client role; no elevated profile/session. | AUTH-08 | Auth trigger/source, sanitized metadata, authoritative role/status assertion, no privilege change. |
| N-AUTH-02 | User directly changes own role/status/active/region/farmer link | Column grants/RLS/trusted command deny self-escalation; profile unchanged. | AUTH-08, STR-06 | Effective column grants/policies, denied request, unchanged profile read-back. |
| N-AUTH-03 | Anonymous caller invokes privileged provisioning/approval | Caller/JWT check fails closed; no account approval or privileged side effect. | AUTH-03, AUTH-04, AUTH-08 | Edge Function source/hash, deployed config, caller policy, sanitized denial, no-session/no-write proof. |
| N-AUTH-04 | Self-approval, replayed approval or concurrent approval race | Actor≠target; atomic expected-state transition; replay/race cannot bypass policy. | AUTH-08, AUTH-05 | Two synthetic principals, request/correlation IDs, concurrent trace, audit sequence and final state. |
| N-AUTH-05 | Stale token after suspension, role removal or scope revocation | Current authoritative state/revocation mechanism denies sensitive request. | AUTH-05 | Redacted claims, revocation event, post-revocation denial and no side effect. |
| N-AUTH-06 | Authenticated user with wrong business role calls privileged RPC | Authenticated DB role alone is insufficient; function checks approved business role/action/scope. | AUTH-06, STR-06 | Function signature/source/ACL, wrong-role sanitized denial, unchanged rows. |
| N-AUTH-07 | PUBLIC/anon/wrong role invokes SECURITY DEFINER or abuses search_path | Explicit EXECUTE allowlist, safe owner/search_path, schema-qualified references and internal authorization. | AUTH-06, AUTH-08 | Function DDL/body, owner attributes, search_path, ACL/grants and negative invocation evidence. |
| N-AUTH-08 | ADMIN/PETUGAS forges region filter, parent UUID or child UUID | Server-derived scope; every parent and child row independently checked. | STR-06, AUTH-07, DATA-10 | Two-region/two-farmer synthetic graph, forged IDs/filters, zero-leak denial evidence. |
| N-AUTH-09 | Inactive PETERNAK or same-name unverified farmer attempts access | Inactive role gets no protected session/data; name/phone match never proves ownership. | STR-04, AUTH-07 | No-session/no-data evidence, distinct same-name fixtures and relationship assertions. |
| N-AUTH-10 | Ordinary actor uses direct UPDATE/DELETE/generic RPC to change confirmed birth/calf/genealogy | Direct bypass denied; only approved reasoned correction workflow may change protected facts. | STR-06, AUTH-06, AUTH-08, DATA-08 | Direct-path denial, approved correction trace when authorized, before/after audit and unchanged state for denied actor. |

## 8. Mapping to all 29 S06 test IDs

The identifiers below are retained exactly. The security crosswalk does not create, rename, remove or replace tests. Status reflects the S06 WC04 matrix and security evidence state; all runtime security cases remain NOT RUN.

| S06 test ID | Security/access acceptance mapping | Security linkage / evidence focus | Current disposition |
|---|---|---|---|
| STR-01 | Public entry exposes only intended shell/assets; no private data or privileged route capability. | JWT boundary, public route allowlist, environment/host provenance. | BLOCKED / NOT RUN |
| STR-02 | Petugas entry/assets are not authorization; protected APIs still require valid approved identity. | Route-vs-API boundary, no private data in assets/HTML. | BLOCKED / NOT RUN |
| STR-03 | Role navigation reflects only Owner-approved actions; UI visibility cannot grant/revoke backend permission. | Signed role × page × action × scope matrix; compare S05 UI. | PENDING / NOT RUN |
| STR-04 | Inactive PETERNAK cannot obtain protected session, route or data. | Account status gate, RLS/API denial. | BLOCKED / NOT RUN |
| STR-05 | Responsive layout must not reveal restricted data/actions or weaken authorization. | Role-specific UI state vs server enforcement; visual test is not security proof. | PENDING / NOT RUN |
| STR-06 | Direct URL/API/table/RPC attempts outside role/scope/ownership are denied. | Effective RLS, grants, function ACL/source, parent-child isolation; N-AUTH-02/06/08/10. | BLOCKED / NOT RUN |
| AUTH-01 | SUPERADMIN Auth subject binds to one authoritative profile and approved state. | Trigger/profile schema, UID binding, provisioning evidence. | BLOCKED / NOT RUN |
| AUTH-02 | ADMIN identifier normalization/collision cannot bind wrong identity or alter role/scope. | Canonicalization policy, collision negatives, trusted profile mapping. | BLOCKED / NOT RUN |
| AUTH-03 | PETUGAS provisioning/login only after trusted approval and assignment. | Register-staff source/hash, JWT/caller checks, trigger, P-08/P-13; N-AUTH-03. | BLOCKED / NOT RUN |
| AUTH-04 | Anonymous/invalid/disabled/unapproved/profile-less identity receives no protected session. | Fail-closed account state and non-enumerating errors; N-AUTH-03. | BLOCKED / NOT RUN |
| AUTH-05 | Refresh/reload/logout/expiry/revocation does not preserve revoked authority. | Session lifecycle/current-state checks; N-AUTH-04/05. | BLOCKED / NOT RUN |
| AUTH-06 | Only approved actor/action/scope can call protected commands; direct table/RPC bypass denied. | Signed Owner matrix, effective grants/RLS/function ACL, SECURITY DEFINER review; N-AUTH-06/07/10. | BLOCKED / NOT RUN |
| AUTH-07 | Farmer ownership and regional isolation enforced for parent and child resources. | Verified relationship and scope; N-AUTH-08/09. | BLOCKED / NOT RUN |
| AUTH-08 | Provisioning/approval/role change/correction cannot be escalated or spoofed; changes audited. | Trigger/function source, profile grants, actor-target separation, audit; N-AUTH-01/02/03/04/10. | BLOCKED / NOT RUN |
| DATA-01 | Each frontend action maps to a typed, approved command/read resource; no implicit permission. | Service/schema contract, command allowlist and role-action mapping. | PENDING / NOT RUN |
| DATA-02 | Animal/IB identity and ownership cannot be spoofed or cross-linked. | Canonical UUID, server-derived actor/scope, alias constraints and audit. | BLOCKED / NOT RUN |
| DATA-03 | Reminder worker cannot create clinical PKB result; manual examiner authority is explicit. | Separate worker identity and examiner grant; P-08. | BLOCKED / NOT RUN |
| DATA-04 | Follow-up, birth report, confirmation and per-calf genealogy are distinct authorized actions. | P-08/P-17, 1:N child scope, correction lock and D07 schema. | BLOCKED / NOT RUN |
| DATA-05 | Read-back/reopen/relogin cannot expose another principal's record. | Fresh-context authorization, scoped read API and session lifecycle. | BLOCKED / NOT RUN |
| DATA-06 | Replay/idempotency does not duplicate logical action or bypass approval. | Actor/operation-scoped idempotency, request hash, concurrency and audit. | BLOCKED / NOT RUN |
| DATA-07 | Multi-row transaction cannot leave unauthorized/partial/orphan child records. | Atomic transaction, FK/child authorization, approved failure injection. | BLOCKED / NOT RUN |
| DATA-08 | Correction preserves audit and protected-state authority; ordinary actor cannot mutate. | P-08/P-09/P-17/P-18; N-AUTH-10; append-only audit. | BLOCKED / NOT RUN |
| DATA-09 | Invalid status/date/FK/duplicate/unauthorized payload rejected without side effect. | Server validation, grants, constraints, sanitized error and no partial writes. | BLOCKED / NOT RUN |
| DATA-10 | Search/filter/counts obey trusted role/ownership/geographic scope. | Server-derived filters, parent/child RLS, N-AUTH-08/09. | BLOCKED / NOT RUN |
| DEP-01 | Public route provenance does not imply protected data authorization. | Environment/project/host identity and public-only boundary. | BLOCKED / NOT RUN |
| DEP-02 | Petugas route/assets do not bypass API authorization or expose secrets. | Asset/source inspection, no embedded service credentials, server gate. | BLOCKED / NOT RUN |
| DEP-03 | Deployment-to-commit metadata is not security sign-off or proof of effective ACL. | Immutable deployment/project/commit plus exact Auth/RLS/function provenance. | CONTROL-PLANE ONLY; no security PASS |
| DEP-04 | Anonymous stability checks do not probe protected data or treat route reachability as access approval. | Approved probe scope, public-only routes, sanitized traces. | BLOCKED / NOT RUN |
| DEP-05 | Client demo must be isolated, synthetic and incapable of reaching Production/private data. | Dedicated demo backend/issuer/keys, synthetic accounts/data, release owner and environment allowlist. | BLOCKED / NOT RUN |

## 9. Unauthorized, forbidden, expiry and recovery scenarios

| Scenario | Expected behavior | Required test/evidence linkage |
|---|---|---|
| No JWT / malformed JWT / wrong issuer or audience | No protected session or data; fail closed. | AUTH-04; AC-2.1/2.2; sanitized Auth response. |
| Expired access token | Protected request rejected; refresh follows approved session contract; no stale cached private data remains exposed. | AUTH-05; session event timeline and redacted token metadata. |
| Revoked/suspended account with previously valid token | Sensitive request re-checks current account state or uses verified revocation/version strategy; old authority denied. | AUTH-05; N-AUTH-05. |
| Valid authentication, wrong business role | Forbidden; no side effect; safe error. | AUTH-06; N-AUTH-06. |
| Valid role, wrong farmer/region/assignment | Forbidden at parent and child resource boundary; no existence leak. | AUTH-07; DATA-10; N-AUTH-08/09. |
| Inactive PETERNAK | No operational session/route/data until explicit Owner activation. | STR-04; AUTH-07; N-AUTH-09. |
| Direct table write or unapproved RPC | Denied even when user is authenticated. | STR-06; AUTH-06; N-AUTH-02/06/07/10. |
| Self-approval / privilege elevation | Denied; actor-target separation and audit. | AUTH-08; N-AUTH-01/02/04. |
| Password/account recovery | Recovery verifies account control through approved Auth flow; it must not let recovery payload choose role, approval, region or ownership. Recovery does not itself grant privileged access. | AUTH-04/05/08; exact recovery flow/source and Owner account-lifecycle policy. |
| Logout / session expiry / fresh context | Clear protected client state; require valid re-authentication; re-fetch authoritative profile and scope. | AUTH-05; S05 session-expired UI contract; no browser-only authority. |
| Emergency access / break-glass | No implicit bypass; only if Owner defines separate identity, scope, time limit, approval, alert and immutable audit. | P-08/P-09/P-18; currently NOT APPROVED. |
| Error handling | Distinguish 401 unauthenticated from 403 authenticated-but-forbidden where safe; avoid account enumeration, PII, SQL, secret or stack leakage. | AUTH-04/06; sanitized negative response and logs. |

## 10. Security evidence gaps and dependencies

| Gap ID | Required evidence / decision | Owner / dependency | Linked S06 IDs | Status |
|---|---|---|---|---|
| SEC-G01 | Signed role × action × resource × scope matrix for SUPERADMIN/ADMIN/PETUGAS; PETERNAK activation state. | L00 / Owner / S02; P-08 | STR-03/04/06, AUTH-06/07/08 | OPEN — no positive grants |
| SEC-G02 | Second-person approval, actor≠target, emergency exception and SoD policy. | Owner / S02; P-09 | AUTH-06/08, DATA-08 | OPEN |
| SEC-G03 | Farmer verification evidence, verifier, staff assignment, transfer and shared visibility rules. | Owner / S02/S03/S04; P-13 | AUTH-07, DATA-02/10, STR-06 | OPEN |
| SEC-G04 | Protected confirmed-birth fields, correction requester/executor/approver and per-calf re-confirmation. | Owner / S02/S03/S04; P-17 | AUTH-06/08, DATA-04/08/09 | OPEN |
| SEC-G05 | Exact Auth trigger DDL/body, owner/security mode, search_path, grants, profile uniqueness and trusted role assignment. | S03 / authorized staging evidence owner | AUTH-01/03/08; N-AUTH-01/03 | BLOCKED |
| SEC-G06 | Hash-matched Edge Function source/deployment, JWT verification/caller contract, environment identity and secret custody. | S03 / S01 / L00 | AUTH-03/04/08; N-AUTH-03 | BLOCKED |
| SEC-G07 | Effective RLS policies, FORCE RLS state, view behavior and parent/child scope evidence for all exposed resources. | S03 | STR-06, AUTH-06/07, DATA-10 | BLOCKED |
| SEC-G08 | Effective role membership, table/column/schema/sequence/default privileges and BYPASSRLS/SUPERUSER review. | S03 | STR-06, AUTH-06/08; N-AUTH-02/06 | BLOCKED |
| SEC-G09 | RPC inventory and each function's source, owner attributes, SECURITY DEFINER/INVOKER, search_path and EXECUTE ACL. | S03 / S02 | AUTH-06/08; N-AUTH-06/07/10 | BLOCKED |
| SEC-G10 | Scheduler engine/job/identity/grants and reminder-only boundary. | S03 / S04 / L00 | DATA-03/06/09 | OPEN / NOT VERIFIED |
| SEC-G11 | Staging migration ledger-to-exact-source reconciliation for four entries. | S03 / source owner | STR-06, AUTH-01/03/06/08, DATA-01/04 | NOT RECONCILED |
| SEC-G12 | Isolated staging/demo Auth issuer, project refs, host/keys/functions and no Production dependency. | S01 / S03 / L00 | STR-01/02, AUTH-01..08, DEP-01..05 | BLOCKED |
| SEC-G13 | Synthetic accounts and disjoint farmer/region fixtures with explicit approval and cleanup/rollback. | L00 / S02 / S03 / S06 | STR-04/06, AUTH-03..08, DATA-05..10 | NOT AUTHORIZED |
| SEC-G14 | Recovery/offboarding/session revocation contract and stale-token evidence. | Owner / S02 / S03 | AUTH-04/05/08; N-AUTH-05 | OPEN |
| SEC-G15 | Audit schema, append-only grants, retention, redaction, read/export scope and atomicity. | Owner / S02 / S03; P-18 | AUTH-06/08, DATA-08 | OPEN |
| SEC-G16 | Sanitized unauthorized/forbidden/expired error contract and no-side-effect assertions. | S02 / S03 / S05 | AUTH-04/05/06, DATA-09 | OPEN |
| SEC-G17 | Exact staging source and deployed catalog evidence from an explicitly authorized read-only path. | L00 / S03 | STR-06, AUTH-01..08 | BLOCKED |
| SEC-G18 | Separate written runtime authorization: exact project, fixture, allowed operations, time window, cleanup, rollback and stop conditions. | L00 | All runtime security tests | NOT GRANTED |

### 10.1 Four staging migration ledger entries

S03 reports these exact pairs as NOT RECONCILED to immutable source files:

- 20261216080143 / kibar_v8_fast_track_qa_core
- 20261216080156 / kibar_v8_fast_track_profile_read_policy
- 20261216085100 / kibar_v71_petugas_auth_staging
- 20261216085441 / kibar_v71_auth_profile_trigger_staging

A similarly themed or later candidate migration is not accepted as equivalent without exact version/name/source provenance. No migration was run or changed by S09.

### 10.2 D07 and schema security qualification

S03 reports the inspected staging QA birth shape as single-calf (calf_qa_animal_id nullable) and a candidate parentage relation constrained by a UNIQUE birth-record reference. This does not satisfy the target one-birth-to-many-calves model. S09 records the consequence for authorization: every calf/genealogy child must be independently scoped and authorized; a parent event permission cannot be assumed to grant arbitrary child mutation. This is a schema/provenance blocker, not a runtime security test result.

## 11. Runtime execution and sign-off gates

Runtime security tests remain NOT RUN. No S09 runtime test was attempted.

Before any runtime security test, L00 must issue a separate written authorization specifying:

1. Exact isolated staging project ref and environment/host/issuer alignment.
2. Explicitly synthetic identities and data fixtures, including at least two disjoint farmer/region principals for isolation tests.
3. Exact allowed read/write operations and RPC/Edge Function endpoints.
4. Test window, test owner, evidence capture and data classification.
5. Cleanup/rollback plan and stop conditions.
6. Confirmation that Production, client data and approved baseline/demo environments are excluded.

No authorization is inferred from this documentation mandate. No security sign-off is available until authoritative backend evidence and Owner policy decisions are closed.

## 12. Handoff to S06 and L00

### S06 — Master Matrix owner

- Retain all 29 test IDs and the existing Master Matrix as the canonical traceability artifact.
- Integrate or link this S09 crosswalk; do not duplicate the matrix.
- Preserve N-AUTH-01…10 as negative subcases attached to AUTH/STR/DATA IDs, not new top-level tests.
- Preserve runtime NOT RUN/BLOCKED until separate authorization and evidence gates are satisfied.
- Record S09 findings as supporting evidence/dependency links; S06 owns any master-matrix edits.

### L00 / Owner

- Decide P-08/P-09/P-13/P-17 and sign the action × resource × scope matrix.
- Resolve PETERNAK activation separately; until then, keep inactive/denied.
- Assign S03/authorized evidence owner to provide exact Auth trigger, effective RLS/grants, RPC/SECURITY DEFINER ACL, Edge Function source/deployment and scheduler evidence.
- Resolve the four staging ledger/source mismatches.
- Issue a separate staging-only runtime authorization only when prerequisites are ready.

## 13. Final disposition

**S09 documentation crosswalk:** COMPLETE when this file is committed and read-back verified.  
**Security policy closure:** BLOCKED — Owner action-level permissions remain unsigned.  
**Backend authorization evidence:** BLOCKED / UNKNOWN — authoritative effective RLS, grants, Auth trigger, RPC/SECURITY DEFINER and Edge Function evidence incomplete.  
**Runtime security tests:** NOT RUN.  
**Security sign-off:** NOT ISSUED.

### READ-ONLY ATTESTATION

This workstream inspected GitHub Issue #38 and identified documentation artifacts only. It did not log into Production or staging, access operational data, query or mutate Supabase, change Auth/RLS/grants/permissions, run SQL/migrations/RPC/Edge Functions, inspect or alter secrets, change configuration/deployment, execute runtime tests, merge branches, or touch the S06 master branch. The only intended repository write is this Markdown crosswalk on the dedicated S09 documentation branch.
