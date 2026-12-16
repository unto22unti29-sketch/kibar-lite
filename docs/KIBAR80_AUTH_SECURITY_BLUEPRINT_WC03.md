# KIBAR Lite 8.0 — Authentication & Authorization Blueprint (WC03)

**Staff:** S02 — Authentication & Access Control Engineer  
**Status:** DESIGN DELIVERABLE COMPLETE / SECURITY IMPLEMENTATION BLOCKED ON AUTHORITATIVE ARTIFACTS & OWNER DECISIONS  
**Authority:** READ-ONLY. This document is a proposed security contract, not authorization to implement, provision accounts, test login, invoke backend functions, or change any environment.  
**Repository:** `unto22unti29-sketch/kibar-lite`  
**Evidence baseline:** Owner-designated reference commit `1afec92eca0878a9a9cc16353babbc360757c4f3`; reconciliation branch evidence `demo/v8-staging-reconciliation` at reported HEAD `b0b70c8c6f7038da067743d915689e6d2734cb54`.

---

## 1. Executive security position

The frontend may authenticate a user and present navigation, but it must never be the authority that grants a role or authorizes a sensitive action. The trusted decision path is:

1. Supabase Auth proves possession of the account credential and issues a signed access token.
2. Backend code validates the token and resolves the current account state from trusted server-side data.
3. The database enforces row and operation boundaries through RLS, grants, constraints, and narrowly scoped RPCs.
4. Edge Functions enforce business authorization for privileged workflows and use service-role credentials only inside trusted server execution.
5. Audit events record privileged changes without exposing secrets.

**Role activation known from the available Owner-designated baseline:**
- **SUPERADMIN:** active login path.
- **ADMIN:** active login path.
- **PETUGAS:** active login path, including a dedicated `/petugas/` entry.
- **PETERNAK:** hidden/disabled in the inspected reference UI. Treat as **INACTIVE / NOT PROVISIONABLE** until an explicit Owner activation decision is recorded. Do not infer activation from a schema, table, role enum, or draft screen.

The three active paths are source-level observations from the designated reference, not proof of current runtime correctness or effective backend enforcement. KIBAR 7.1 remains the behavioral pattern to preserve where verified; this blueprint does not certify an authoritative 7.1 source identity.

## 2. Evidence, assumptions, and decision status

### 2.1 Source evidence available

- Owner-designated main frontend source: `index.html`, commit `1afec92eca0878a9a9cc16353babbc360757c4f3`, blob `49af50a2b2981d5a6c4b3c56d2f6ac8e91bf7265`.
- Owner-designated Petugas source: `petugas/index.html`, same commit, blob `898fb584aa9de167415293d6597e9f37c8e38980`.
- The source audit recorded Auth UID → `profiles.id`, role and APPROVED checks, SUPERADMIN email login, ADMIN/PETUGAS WhatsApp alias login, and a dedicated Petugas entry.
- The source invokes `register-staff`, `superadmin-create-account`, `admin-update-account`, and `admin-delete-staff`.
- PETERNAK is hidden/disabled in the inspected UI.
- S02 WC02 artifact inventory: Issue #38 comment [#7769014581](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7769014581).
- S02 source audit: [#7768867172](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768867172).
- S03 staging metadata and schema-only export requirements: [#7768882606](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768882606).
- Latest staging/source evidence from parallel run: [#7769641403](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7769641403).

### 2.2 Explicit assumptions (must be confirmed)

1. `profiles.id` is the one-to-one foreign identity key to `auth.users.id`; no alternate client-supplied profile ID is trusted.
2. `profiles.role`, `approval_status`, active/suspended state, and scope assignments are authoritative database values maintained only by trusted administrative workflows.
3. ADMIN and PETUGAS permissions are limited to assigned wilayah/kecamatan and/or explicitly assigned records. Exact scope columns and inheritance rules are not yet proven.
4. ADMIN may review/approve Petugas onboarding only if the Owner confirms this authority; otherwise provisioning is SUPERADMIN-only. The safer default pending decision is **SUPERADMIN-only provisioning**.
5. PETERNAK remains disabled until Owner records activation, identifier/login method, approval policy, ownership model, and allowed actions.
6. Recovery channels and identity verification requirements must be selected by Owner before implementation.

### 2.3 Decision rule

Any conflict between frontend affordances, old source, staging artifacts, and this proposal is escalated to L00/Owner. This document does not silently change the product's role policy.

## 3. Authentication flows by role

### 3.1 SUPERADMIN

- Entry: main `/` login.
- Identifier: email + password, as observed in the reference source.
- Auth: Supabase Auth password authentication.
- Authorization after authentication: resolve profile by Auth UID; require role exactly SUPERADMIN, approved/active state, and no suspension.
- Deny access on missing, mismatched, pending, suspended, or revoked profile.
- Privileged account operations must execute through dedicated server-side functions; never update another user's role/status directly from browser code.
- Global authority must still be explicit per operation and auditable; avoid an unrestricted generic admin RPC.

### 3.2 ADMIN

- Entry: main `/` login.
- Identifier: normalized WhatsApp number mapped to internal Auth alias `<normalized-number>@kibar.id`, as observed in reference source.
- Normalization observed: remove non-digits; convert leading `0` to `62`; prefix leading `8` with `62`. Canonicalization must be implemented once server-side and tested for collisions.
- Auth: Supabase Auth password authentication using the canonical alias.
- Authorization: profile must match Auth UID, role ADMIN, approved/active state, and an active wilayah assignment.
- Scope: only assigned region and authorized subordinate resources. UI filters are not enforcement.

### 3.3 PETUGAS

- Entry: dedicated `/petugas/` portal; the main login may redirect a valid PETUGAS account to the dedicated portal, as observed in source.
- Identifier: normalized WhatsApp alias + password, subject to the same canonicalization contract.
- Registration is a request for access, not proof of identity or permission.
- Authorization: profile must match Auth UID, role PETUGAS, approved/active state, and an active assignment. Requests outside assigned scope are denied server-side.
- A pending registration must not obtain an operational session or operational data access.

### 3.4 PETERNAK

- Current state: **inactive / not enabled** in the inspected reference.
- Login, registration, password recovery, role provisioning, and protected routes must remain unavailable until Owner activation.
- If activated later, use a separate approved lifecycle and verified ownership relation. A Peternak must not gain ownership by submitting a name, WhatsApp number, or arbitrary profile/animal ID.
- No PETERNAK action is included in the active permission matrix below.

## 4. Lifecycle specification

### 4.1 Registration and provisioning

1. Public Petugas form collects only minimum onboarding fields. Submitted `requested_role` is treated as untrusted input and must not determine the granted role.
2. The server-side provisioning endpoint validates request shape, normalizes WhatsApp, applies rate limits/duplicate checks, and records an onboarding request.
3. Account creation is performed only by a trusted server-side workflow using server-held credentials. The browser must never receive the service-role key.
4. The assigned role is derived from the endpoint's fixed purpose and trusted caller authority, not from a client field. For Petugas self-registration, the fixed requested state is PETUGAS + PENDING (or equivalent non-operational status); no public path may set APPROVED.
5. The Auth user and profile are linked by Auth UID. If profile creation fails, the workflow must compensate safely or mark the request for controlled repair; it must not leave an active orphaned account.
6. The account remains non-operational until an authorized approver completes approval through a dedicated server-side action.
7. Every state transition records actor UID, target UID, prior state, new state, timestamp, reason, request/correlation ID, and outcome. Do not log passwords, access tokens, service-role keys, or recovery secrets.

### 4.2 Approval

- Approval requires a fresh authenticated caller, server-side role check, approved/active caller status, and target/scope validation.
- Default proposal: SUPERADMIN approves ADMIN; SUPERADMIN approves PETUGAS; ADMIN may approve PETUGAS only after explicit Owner authorization and only within its region.
- Approval must be a narrowly scoped action. Do not expose a generic profile update endpoint that accepts arbitrary `role`, `approval_status`, `is_active`, `is_superadmin`, or scope fields.
- Approval must not be possible by changing browser state, calling PostgREST directly, editing JWT/user metadata, or replaying an old request.
- Approval/rejection must be idempotent or safely reject repeated transitions; concurrent approvals must not bypass state checks.

### 4.3 Login and post-login authorization

1. Authenticate credentials with Supabase Auth.
2. Obtain Auth UID from the validated session; ignore any user ID supplied by the browser for identity.
3. Fetch the profile for that UID through a policy-safe path.
4. Require profile existence, UID match, valid role, approved/active state, and required scope assignment.
5. Resolve authorization server-side on every sensitive operation. A successful login is not a permanent authorization grant.
6. On profile query error, fail closed but distinguish transient backend failure from a confirmed missing/invalid profile. Do not automatically destroy a valid session solely because a profile read timed out; show a retryable access-check error and do not expose protected content.
7. Route users to role-appropriate UI only after authorization succeeds. Hiding navigation is usability, not security.

### 4.4 Session

- Use short-lived access tokens and refresh tokens according to supported Supabase Auth configuration; exact durations must be selected from the project's security requirements and documented configuration.
- Store tokens only through the supported Supabase client session mechanism; never copy tokens into local logs, URLs, analytics, or application tables.
- On app resume, refresh/validate session and re-check current account status before rendering protected data.
- For sensitive server actions, validate JWT signature, issuer/audience, expiry, and subject; then re-read current role/status/scope or use a rigorously invalidated authorization cache.
- Role/status changes must take effect promptly. Define revocation behavior for refresh tokens/sessions and any cached claims.
- Do not rely on a role copied into user-editable metadata or an old access token as the sole source of current privilege.

### 4.5 Logout

- Call Supabase Auth sign-out for the intended session.
- Clear in-memory protected data, cached profile/scope, and role-specific UI state.
- Navigate to the anonymous entry point and prevent back-navigation from restoring protected content.
- Server-side revocation/session invalidation behavior must be documented and verified; client-side navigation alone is not revocation.

### 4.6 Access recovery

- Use Supabase Auth's supported password-recovery flow with verified email or an Owner-approved verified WhatsApp recovery channel. The current approved channel is **UNKNOWN**; do not assume WhatsApp OTP exists.
- Recovery tokens must be short-lived, single-use, and bound to the intended account. Do not disclose whether an arbitrary phone number/email is registered.
- Recovery changes credentials only; it must never change role, approval state, wilayah, or ownership.
- Lost-phone/number-change recovery requires a separate identity-verification and audit process. Staff must not bypass it by editing `profiles.whatsapp` directly.
- Admin/SUPERADMIN recovery must use stronger verification and independent audit. Emergency access requires a documented Owner-controlled break-glass process, not a hidden shared password.

## 5. Role × action × backend authorization matrix

**Legend:** ALLOW = proposed role capability, subject to server-side scope checks; DENY = prohibited; CONDITIONAL = requires explicit Owner policy or trusted assignment. All rows require a valid Auth identity and active/approved profile unless stated otherwise.

| Action | SUPERADMIN | ADMIN | PETUGAS | PETERNAK | Required backend enforcement |
|---|---|---|---|---|---|
| View global dashboard / cross-region metrics | ALLOW | DENY | DENY | DENY | Dedicated aggregate RPC; explicit SUPERADMIN check; no unrestricted table scan |
| View assigned-region dashboard | ALLOW | ALLOW | CONDITIONAL (assigned region only) | DENY | Server derives region from trusted profile assignment |
| Create ADMIN account | ALLOW | DENY | DENY | DENY | Privileged Edge Function; fixed role; audit; target validation |
| Request PETUGAS registration | ALLOW | CONDITIONAL (if Owner permits) | DENY | DENY | Public request endpoint creates PENDING only; rate limit; no approval |
| Provision / approve PETUGAS | ALLOW | CONDITIONAL (Owner decision + same-region scope) | DENY | DENY | Dedicated function; trusted caller role/status/scope; atomic transition |
| Change another user's role/status | ALLOW (narrowly scoped) | DENY by default | DENY | DENY | No generic profile update; dedicated audited function |
| Suspend/revoke staff access | ALLOW | CONDITIONAL (own region and permitted target roles) | DENY | DENY | Dedicated function; prevent self-escalation and higher-role targeting |
| Read operational animal/IB/PKB/birth data | ALLOW | ALLOW (assigned region) | ALLOW (assigned scope) | DENY | RLS on every table; scope derived from trusted assignment |
| Create IB record | ALLOW | ALLOW (assigned region) | ALLOW (assigned scope) | DENY | RLS + validated RPC/constraints; actor and scope server-derived |
| Record manual PKB result | ALLOW | ALLOW (assigned region) | ALLOW (assigned scope) | DENY | RLS + domain validation; manual result is authoritative per D02 |
| Record actual birth | ALLOW | ALLOW (assigned region) | ALLOW (assigned scope) | DENY | RLS + D03/D07 rules; audit/correction controls |
| Correct confirmed birth | CONDITIONAL (authorized correction workflow) | CONDITIONAL | CONDITIONAL | DENY | Dedicated correction RPC; reason required; audit; D08 |
| Read audit logs | ALLOW | CONDITIONAL (own region, non-security-sensitive subset) | DENY | DENY | Separate audit policies/view; redact secrets and sensitive metadata |
| Delete Auth user / profile | CONDITIONAL (controlled offboarding only) | DENY by default | DENY | DENY | Dedicated offboarding workflow; preserve required audit/history; never direct client delete |
| Change own password | ALLOW | ALLOW | ALLOW | INACTIVE | Supabase Auth self-service; cannot alter role/status |
| Change own role/approval/scope | DENY | DENY | DENY | INACTIVE | RLS column protections + server-side rejection; no self-service path |
| PETERNAK login / operational access | DENY until Owner activation | DENY | DENY | INACTIVE | Feature/route and backend deny-by-default until explicit activation |

**Important:** This is a proposed least-privilege baseline. ADMIN approval rights, suspension scope, correction authority, and exact regional hierarchy are unresolved policy decisions. No implementation should infer these rights from the matrix without L00/Owner acceptance.

## 6. Trust boundaries and enforcement contract

| Boundary | Trusted responsibility | Untrusted input / prohibited assumption | Required control |
|---|---|---|---|
| Browser / frontend | Collect credentials and user intent; render permitted UI | Role selector, hidden buttons, form fields, local storage, route names, supplied UID/region/role | Treat all client values as untrusted; no secrets; no direct privilege mutation |
| Supabase Auth | Credential verification, Auth UID, signed token lifecycle | User metadata as authorization source | Verify token; bind all identity to `auth.uid()`; define session/revocation |
| Edge Functions | Privileged orchestration and business authorization | Request body role/status/target IDs without authorization | JWT verification; explicit caller role/status/scope checks; input validation; rate limiting; least privilege; audit |
| Database tables | Durable identity, profile, scope and operational records | Browser-supplied actor/scope/ownership fields | FK/check constraints; immutable identity link; server-derived actor/scope; safe defaults |
| RLS | Row-level authorization for direct PostgREST/table access | Frontend filtering or JWT role claim alone | Enable RLS on exposed tables; explicit SELECT/INSERT/UPDATE/DELETE policies; test anon/authenticated/role scopes |
| RPC / SECURITY DEFINER | Narrow database operations requiring atomicity/privilege | Broad generic SQL-like API; implicit caller trust | Verify caller identity/role inside function; fixed search_path; schema-qualified objects; minimal owner; revoke PUBLIC/anon; grant only required role; validate target scope |
| Secrets / deployment | Server-side credentials and deployment provenance | Browser bundle, logs, issue comments, source control | Service-role secret only in server environment; secret names may be documented, never values; source hash tied to deployment |

### 6.1 JWT and profile authority

- JWT proves Auth identity, not by itself the current business role.
- Do not read `requested_role`, `role`, `approval_status`, `is_admin`, or region from `raw_user_meta_data` as a grant.
- User-editable `user_metadata` may contain display/preferences only.
- If trusted `app_metadata` or custom claims are used, only server-side administrative code may write them; still define revocation and stale-token behavior. Database-backed authorization remains the required control for mutable approval/scope.
- Database profile role/status/scope changes are allowed only through narrow privileged server-side actions with audit.
- Frontend profile reads must not grant update privileges to role/status/scope columns.

### 6.2 RLS baseline

For each exposed table, document and enforce:
- RLS enabled; consider FORCE RLS where appropriate and compatible with trusted service operations.
- Explicit policies per command (SELECT/INSERT/UPDATE/DELETE); no broad `USING (true)` or `WITH CHECK (true)` on sensitive tables.
- `auth.uid()` must map to an active profile; region and ownership must be derived through trusted relationships.
- INSERT must set actor/tenant/scope from trusted context or verify equality with trusted assignment.
- UPDATE must constrain both old row visibility (`USING`) and new row validity (`WITH CHECK`).
- DELETE denied by default; exceptional deletion uses a dedicated audited workflow.
- Grants and RLS are both required: grants permit SQL command classes, RLS constrains rows. Neither substitutes for the other.
- Review views, materialized views, triggers, storage policies, sequences, default privileges, role memberships, and RPC EXECUTE grants—not only base-table policies.

### 6.3 SECURITY DEFINER / RPC baseline

Every SECURITY DEFINER function requires a registry entry containing owner, exact source, arguments, return type, volatility, search_path, schema qualification, EXECUTE ACL, caller authorization, target-scope check, and audit behavior.
- Use a fixed safe `search_path` (prefer empty and fully qualify referenced objects).
- Revoke EXECUTE from PUBLIC and anon unless an explicitly reviewed public function requires it.
- Grant EXECUTE only to the minimum database role; authenticated alone is not a substitute for business-role checks.
- Function owner must be least privileged and must not unintentionally bypass RLS.
- Do not expose generic profile mutation or generic delete RPCs.
- SECURITY DEFINER must explicitly validate `auth.uid()`, active profile, role, approval, and target scope before mutation.

## 7. Secure Petugas provisioning specification

### 7.1 Public registration request

- Endpoint purpose is fixed: request PETUGAS onboarding only.
- Require JWT only if the selected design is invite-based. If public self-registration is retained, `verify_jwt=false` at platform gateway must be compensated by explicit server validation and must not imply authorization.
- Accept minimum fields: name, canonical WhatsApp, requested district/village or assignment reference, and password only if the flow truly creates Auth credentials at this stage.
- Ignore/reject client-supplied `role`, `approval_status`, `is_active`, `is_superadmin`, `approved_by`, `profile_id`, `auth_user_id`, and arbitrary region ownership.
- Validate canonical WhatsApp server-side, prevent duplicate aliases, rate-limit by multiple signals, and use generic responses to limit account enumeration.
- CAPTCHA/abuse controls may be required for public registration; exact provider must be selected under project cost/privacy policy.
- Persist a registration request with PENDING state and correlation ID. Do not create an operationally approved profile.
- Never log password or tokens. Hashing/storage of passwords belongs to Supabase Auth, not a custom application table.

### 7.2 Trusted provisioning and approval

- A trusted Edge Function creates/links Auth user and profile using server-only credentials.
- Caller authorization is mandatory for administrative provisioning. The function must not accept a caller-supplied role as its grant authority.
- For self-registration, the function's constant role is PETUGAS and initial status is PENDING; it cannot approve itself.
- For SUPERADMIN-created accounts, allowed target role is selected from a server-side allowlist and checked against caller authority. ADMIN creation should be SUPERADMIN-only unless Owner approves otherwise.
- The profile's primary key must equal the created Auth UID. Enforce uniqueness and FK integrity.
- Approval is a separate privileged transition, requiring approver identity, target status, scope validation, reason, and audit record.
- Prevent TOCTOU/concurrency issues with a transaction or atomic RPC/state transition.
- If a multi-step Auth+DB workflow partially fails, use compensating cleanup or a repair queue with no active permissions until reconciled.

### 7.3 Specific critical concern from WC02

S03 reported staging `register-staff` ACTIVE v1 with `verify_jwt=false` and source hash `ef8c00e05b911b1be6103907223c689bad9fc4df655948ccc04a35800feecdb1`. This is staging metadata reported by S03, not independently invoked or verified by S02 and not a statement about Production.

A `verify_jwt=false` deployment is not automatically exploitable, but it means the gateway does not enforce JWT verification for that function. The function must independently validate any required caller token and must not expose service-role operations to anonymous callers. CORS/Origin checks are not authentication. The exact deployed source, authorization logic, and deployment provenance are still required before a security conclusion.

### 7.4 Abuse and lifecycle controls

- Rate limit registration and recovery; add bounded retries and duplicate-request idempotency.
- Prevent WhatsApp alias collision and reassignment attacks.
- Require explicit proof of control of the WhatsApp number or an Owner-approved verification process before activation.
- Approval must be performed by a distinct authorized actor; no self-approval.
- Suspension/revocation must block new privileged operations even if an old frontend session remains open.
- Maintain append-only security audit events; restrict log visibility.

## 8. Privilege-escalation threat model and mandatory negative cases

| Threat | Attack path | Mandatory prevention / acceptance condition |
|---|---|---|
| Role injection | Client submits `requested_role=SUPERADMIN` or `role=ADMIN` | Endpoint ignores/rejects; assigned role is fixed by trusted workflow; DB rejects unauthorized role changes |
| Metadata escalation | Trigger copies `raw_user_meta_data.requested_role` into `profiles.role` and auto-approves | Trigger never trusts user-editable metadata for role/approval; exact trigger source reviewed; default least privilege |
| Profile self-edit | User directly updates own profile role/status/scope via PostgREST | RLS and column grants prevent sensitive-field updates; only privileged audited function can change them |
| UID substitution | Caller sends another Auth UID/profile ID | Server derives actor from validated JWT subject; target access independently checked |
| Approval bypass | Public registration or client update sets APPROVED | Public path can only create PENDING; approval is separate trusted operation |
| Cross-region access | ADMIN/PETUGAS changes region filter or record ID | RLS and RPC derive region from trusted assignment; deny cross-scope read/write |
| Stale session | Suspended user reuses access token | Current status rechecked for sensitive actions; revocation strategy tested |
| Function exposure | Anonymous call to service-role function | JWT validation where needed, explicit server auth, least privilege, no public privileged endpoint |
| SECURITY DEFINER abuse | Broad owner privileges, unsafe search_path, PUBLIC EXECUTE | Fixed search_path, fully qualified SQL, least-privileged owner, restricted ACL and caller checks |
| Approval race/replay | Concurrent/replayed approval requests | Atomic state transition, idempotency key, expected prior state, audit |
| Recovery takeover | Unverified phone change/recovery | Verified channel and independent identity proof; recovery cannot alter role/status/scope |
| Account deletion orphan | Auth user/profile deleted out of sequence | Controlled offboarding, referential integrity, retention and audit rules |

**Required negative test outcomes (documented only; NOT RUN):**
1. Anonymous caller cannot create approved Petugas or any other role.
2. Petugas cannot self-approve or change own role/status/assignment.
3. ADMIN cannot create SUPERADMIN or change another ADMIN's role.
4. ADMIN/PETUGAS cannot read or mutate records outside assigned region/scope by changing IDs or filters.
5. Any user cannot use direct profile update to alter role, approval, active state, or scope.
6. Editing `raw_user_meta_data.requested_role` cannot change granted role.
7. Suspended/revoked account is denied on subsequent sensitive backend requests.
8. PUBLIC/anon cannot execute privileged RPCs.
9. Authenticated users without the required business role cannot execute privileged RPCs.
10. Missing profile, profile mismatch, DB authorization error, or unresolved scope fails closed without exposing data.

## 9. WC02 security findings — closure register

| ID | Required authoritative artifact | Why needed | Current status from WC02 |
|---|---|---|---|
| A01 | Full source + imports/helpers for `register-staff`, exact deployed version and source hash | Verify caller auth, role fixedness, input validation, service-role use, CORS, rate limiting, partial-failure behavior | PARTIAL: S03 reported active staging v1 + hash; source/provenance still required |
| A02 | Full source for `superadmin-create-account` and deployment manifest | Verify caller SUPERADMIN check, target-role allowlist, approval defaults, UID/profile lifecycle | MISSING_SOURCE |
| A03 | Full source for `admin-update-account` and deployment manifest | Verify protected-field allowlist, scope checks, no privilege escalation | MISSING_SOURCE |
| A04 | Full source for `admin-delete-staff` and deployment manifest | Verify target constraints, Auth/profile deletion semantics, audit and retention | MISSING_SOURCE |
| A05 | Exact Auth trigger function body + trigger DDL, owner, enabled state, security mode, search_path and ACL | Verify no trust of user-editable metadata; safe UID/profile creation and defaults | MISSING_SOURCE / HISTORICAL RISK SIGNAL |
| A06 | Complete `profiles` schema, FK/constraints, RLS policies, grants and column privileges | Prove users cannot alter role/status/scope and identity mapping is sound | PARTIAL; QA schema evidence is not full operational policy evidence |
| A07 | Full effective policies for all operational tables, including views/storage if exposed | Prove region/ownership boundaries for each command | PARTIAL / MISSING |
| A08 | Full RPC/SECURITY DEFINER inventory: source, owner, search_path, ACL, grants, role checks | Prove no exposed privileged database path | PARTIAL / MISSING |
| A09 | Role membership, inherited privileges, default privileges, sequence/view grants | Complete effective privilege graph | MISSING |
| A10 | Source-to-deployment manifest for every Edge Function and trigger migration | Tie reviewed source to actual staging deployment and identify drift | PARTIAL / MISSING |
| A11 | Canonical role/scope/approval contract signed by Owner | Resolve ADMIN provisioning/approval authority, regional scope, suspension, correction, and PETERNAK activation | OWNER DECISION REQUIRED |
| A12 | Recovery channel and account-offboarding policy | Prevent recovery takeover and unsafe deletion | OWNER DECISION REQUIRED |

### Minimum closure package

- **P1 — Deployment provenance:** project ref, function slug, version, status, deployment timestamp, verify_jwt setting, entrypoint, source SHA-256, repository/ref/commit/blob, runtime/dependency version. Environment variable names only; never values.
- **P2 — Function source:** complete source and imports for all four account functions, hash-matched to P1.
- **P3 — Auth trigger:** exact function body and trigger DDL, owner, security mode, search_path, ACL, enabled state, and proof role/approval are not taken from user-editable metadata.
- **P4 — Authorization catalog:** schema-only export of operational tables, RLS/FORCE RLS, policies, grants, column privileges, default privileges, memberships, views, triggers, RPC definitions/owners/search_path/ACL.
- **P5 — Authorization contract:** approved role × action × scope matrix, function-by-function caller/target checks, protected-field allowlist, lifecycle, recovery and offboarding policy.
- **P6 — Provenance and review:** immutable source-to-deployment mapping, independent review, and negative-test plan. Runtime tests require separate written authorization and isolated synthetic staging.

Do not reconstruct missing source from descriptions, hashes, or candidate migrations. Missing artifacts remain `MISSING_SOURCE` until supplied by the authoritative owner/environment.

## 10. Open Owner / L00 decisions

1. Confirm PETERNAK remains disabled for the entire WC03 scope; if not, issue an explicit activation decision and separate lifecycle/permission design.
2. Confirm whether ADMIN may approve PETUGAS, suspend PETUGAS, or provision any accounts; default proposed authority is denied until approved.
3. Confirm exact wilayah/kecamatan/village scope inheritance for ADMIN and PETUGAS.
4. Confirm the allowed SUPERADMIN account provisioning path and whether any emergency/break-glass process exists.
5. Confirm approved WhatsApp identity verification and password recovery channel.
6. Confirm account suspension, offboarding, Auth deletion, data retention, and audit retention policy.
7. Confirm whether any trusted server-side claims are used, or whether database profile state is the sole mutable authorization source.

## 11. Risks and blockers

**Critical**
- Exact deployed `register-staff` source is not yet tied to the reported staging deployment. The reported `verify_jwt=false` setting requires explicit inspection of in-function caller authentication and public exposure controls.
- Historical audit reported a trigger concern in which `raw_user_meta_data.requested_role` may influence role/approval. Current exact trigger source is unavailable; this is a historical risk signal, not a verified current exploit.

**High**
- Three administrative Edge Function sources and deployment manifests are missing.
- Complete operational `profiles` RLS/policies/grants/column privileges are not available.
- Effective operational RLS and scope policies are incomplete.
- SECURITY DEFINER function owners, exact bodies, search_path and ACL are not fully evidenced.
- Recovery and offboarding contracts are not approved.
- Runtime session/revocation behavior has not been verified.

**Blockers**
- Authoritative P1–P4 package from staging owner/S03.
- Owner decisions listed in Section 10.
- Approved isolated synthetic test environment and separate authorization before any runtime negative tests.

## 12. Acceptance criteria for security sign-off

Security sign-off is **BLOCKED** until all are true:
1. Every deployed account Edge Function is source/hash/provenance matched and reviewed.
2. Auth trigger source/DDL proves no user-controlled metadata can grant role or approval.
3. Profile identity is bound to Auth UID and sensitive fields cannot be self-mutated.
4. Complete effective RLS/grants prove role and region/ownership scope for every exposed table/view.
5. Every SECURITY DEFINER/RPC has least privilege, fixed safe search_path, restricted ACL and explicit business authorization.
6. Session revocation and recovery behavior are documented and independently verified.
7. Owner has approved role activation, provisioning, approval, recovery, scope and offboarding policy.
8. Negative test plan covers all escalation paths; execution occurs only after separate authorization on synthetic staging.
9. No unexplained source/deployment drift remains.

## 13. READ-ONLY method and attestation

This blueprint was prepared from previously recorded Issue #38 evidence and the Owner-designated frontend source identifiers. It does not claim fresh runtime verification.

**Not performed:** login; registration submission; account creation; Edge Function or RPC invocation; SQL; Auth/RLS change; migration; Production access; operational data access; secret/config/deployment change; code implementation or test execution.

**Evidence classification**
- **VERIFIED-IN-SOURCE:** reference frontend paths, role entry points, Auth UID/profile pattern, frontend function invocations, and inspected source blob identities.
- **REPORTED STAGING METADATA:** staging project and active `register-staff` metadata/hash as reported by S03/parallel evidence; not independently invoked by S02.
- **HISTORICAL-EVIDENCE:** earlier trigger concern and incomplete function inventory.
- **ASSUMPTION / PROPOSAL:** least-privilege matrix and recommended provisioning/recovery contracts in this document.
- **UNKNOWN:** current deployed function bodies, exact Auth trigger, complete operational RLS/grants/ACL, runtime login/session/revocation, and effective role scope.
- **BLOCKED:** final security sign-off pending authoritative source/export package and Owner policy decisions.

**Final disposition:** DONE — Authentication & Authorization Blueprint document. BLOCKED — security sign-off and implementation authorization.

---
End of S02 WC03 deliverable.
