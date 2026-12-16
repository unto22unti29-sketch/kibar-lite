# KIBAR Lite 8.0 — Master QA & Acceptance Blueprint (WC03)

**Artifact:** `KIBAR80_MASTER_QA_ACCEPTANCE_BLUEPRINT_WC03.md`  
**Owner:** S06 — Integration & Quality Assurance Engineer  
**Work cycle:** WC03  
**Status:** DOCUMENTATION COMPLETE; RUNTIME TESTING NOT AUTHORIZED / NOT RUN  
**Authority:** STRICT READ-ONLY for this work cycle. No login, registration, submit, search against operational data, transaction, RPC/Edge Function invocation, SQL, migration, staging mutation, Production access, configuration change, or deployment.

## 1. Purpose, scope and governing evidence

This blueprint consolidates the 29 test IDs from the WC02 S06 catalogue into a single acceptance plan. It defines what must be proven, by which role, with which synthetic fixtures, and what evidence is required. It is a test specification, not evidence that the application currently passes.

Governing business decisions are OWNER-APPROVED in Issue #38 comment [#7768546915](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768546915):

- **D01:** IB automation may create a PKB-due reminder; it must not create a clinical POSITIF/NEGATIF result.
- **D02:** Manual PKB result from an authorized examination is clinically authoritative; correction preserves history and audit.
- **D03:** Administrative follow-up is distinct from an actual birth event and its confirmation.
- **D04:** Internal immutable UUID is the permanent animal identity; external identifier is optional.
- **D05:** Farmer ownership is established through verified profile/relationship, never name matching.
- **D06:** Each IB is a distinct cycle, including repeated or same-day IB.
- **D07:** One birth event may have multiple calves.
- **D08:** Confirmed birth is locked; correction requires an authorized audited procedure.

Prior S06 source/test cross-reference: [WC02 report #7768839970](https://github.com/unto22unti29-sketch/kibar-lite/issues/38#issuecomment-7768839970). Reference source previously designated by Owner: commit `1afec92eca0878a9a9cc16353babbc360757c4f3`. That reference and source-level observations do not establish current deployed runtime behavior.

## 2. Acceptance model

### AC-1 — Structure, route, navigation and responsive experience
The general entry route and Petugas route must resolve to the intended application shell; role navigation must reflect the approved role/action matrix; responsive layouts must remain usable at agreed desktop, tablet landscape/portrait and mobile viewports. UI hiding or redirect alone is never accepted as a security control.

### AC-2 — Authentication, session and authorization
A successful login must bind the authenticated subject (Auth UID) to exactly one authoritative profile, with approved role and active status. Invalid, disabled, unapproved, unknown, or profile-less identities must not establish an authorized session. Every protected action must be enforced server-side, not merely hidden in the UI. Direct route/API/table/RPC attempts outside the caller's role, ownership and scope must be denied. Session refresh, reload, logout and fresh-context behavior must be deterministic.

Role baseline for this plan: **SUPERADMIN, ADMIN, PETUGAS** are the active role candidates described by source/blueprint evidence. **PETERNAK remains INACTIVE** unless Owner explicitly activates it and approves its permissions. Role-specific actions and geographic scope must be finalized by Owner before execution; this blueprint does not grant permissions.

### AC-3 — Durable persistence, lifecycle and data integrity
A successful save must return a stable canonical identifier and be committed to the isolated QA database. An independent read-back must retrieve the same record by canonical UUID. Closing the browser context and reopening, then re-authenticating in a fresh context, must not lose or silently alter the committed record. Business lifecycle rules D01–D08, validation, idempotency, atomicity, foreign keys, ownership, and audit history must hold at the server/database boundary.

### AC-4 — Deployment and client-shareability
The exact candidate deployment must be tied to repository, branch, commit SHA, deployment ID and intended environment. General and Petugas routes and their required assets must be anonymously reachable where intended, stable across independent network contexts, and render correctly at target viewports. A control-plane state such as Vercel READY is not proof of public reachability, correct runtime wiring, or client acceptance.

### Cross-cutting persistence acceptance (required for every write-capable workflow)
1. **Login/authentication:** valid synthetic account only; Auth UID ↔ profile UUID/role/status mapping captured without exposing credentials or raw tokens.
2. **Authorization:** positive and negative role/action/ownership tests are both required; backend denial evidence is mandatory.
3. **Save:** successful response includes stable record UUID and correlation/request ID; server-side commit confirmed.
4. **Read-back:** independent query/read path returns the saved UUID and expected fields; do not rely only on optimistic UI state or the save response.
5. **Reopen/relogin:** close the original context, start a clean browser context, re-authenticate with a synthetic identity and retrieve the same UUID; compare immutable identity and expected state.
6. **Audit:** every controlled correction records actor, role, entity, before/after values, reason, event time, and correlation ID; no silent overwrite.
7. **Deployment:** capture deployment provenance, public route status, asset status, console/network errors and viewport screenshots. No Production target is permitted for QA.

## 3. Consolidated 29-test catalogue

Modes:
- **RO-SOURCE:** static source/document review only; no application action.
- **RO-ANON:** anonymous GET/browser inspection only, without login or operational API calls.
- **STAGING-ONLY:** future test requiring a separately approved, isolated synthetic staging environment. Not authorized by this blueprint.

### AC-1 — Structure, navigation and responsive

| Test ID | Module / role | Business rule | Prerequisite / mode | Expected result | Required evidence |
|---|---|---|---|---|---|
| STR-01 | General app shell; anonymous | — | Exact candidate URL/SHA; RO-ANON | General URL resolves to intended shell, not an unrelated/error page | Timestamp, final URL, HTTP status/headers, title and sanitized screenshot |
| STR-02 | Petugas entry/shell; anonymous/PETUGAS route | — | Petugas route; RO-ANON | `/petugas/` resolves to intended Petugas entry/shell | Timestamp, final URL/status, screenshot/DOM summary |
| STR-03 | Navigation and role menu; all defined roles | D03 | Role/action matrix and source revision fixed; RO-SOURCE | Source navigation/action inventory agrees with approved role matrix; UI visibility is not treated as authorization | Source path, blob/commit, line/function, role-navigation matrix |
| STR-04 | Role dashboards/navigation; SUPERADMIN, ADMIN, PETUGAS (PETERNAK inactive) | — | Final role matrix; F-AUTH-01; STAGING-ONLY | Each approved role sees only its intended dashboard/menu; inactive PETERNAK cannot obtain a session | Per-role screenshots, synthetic role manifest, route/action assertions |
| STR-05 | Responsive page layouts; anonymous pages / agreed roles | — | S05 page × viewport checklist; RO-ANON | No material overflow, clipping, overlap or inaccessible controls at agreed desktop/tablet/mobile sizes | Browser/device/version, exact viewport, screenshot set, checklist |
| STR-06 | Server-side route/action authorization; all roles + anonymous | D02, D05, D08 | Backend role/action matrix, policies and test harness; F-AUTH-01/F-AUTH-03; STAGING-ONLY | Direct URL/API access outside role/ownership scope is denied server-side | Sanitized request/response, denial evidence, policy/function mapping |

### AC-2 — Authentication, session and authorization

| Test ID | Module / role | Business rule | Prerequisite / mode | Expected result | Required evidence |
|---|---|---|---|---|---|
| AUTH-01 | Login/profile binding; SUPERADMIN | — | Isolated Auth staging, approved test identity; F-AUTH-01; STAGING-ONLY | Valid SUPERADMIN login binds Auth UID to one approved SUPERADMIN profile | Sanitized auth outcome, UID/profile/role/status assertion, timestamp |
| AUTH-02 | Login/profile binding; ADMIN | — | Identifier normalization contract fixed; F-AUTH-01; STAGING-ONLY | Valid ADMIN login succeeds with deterministic identifier normalization and approved profile role/status | Normalization test vector, sanitized auth/profile assertion |
| AUTH-03 | Petugas login; PETUGAS | — | Petugas route and approved account provisioning contract; F-AUTH-01; STAGING-ONLY | PETUGAS login resolves to the correct approved PETUGAS profile and permitted landing route | Route capture, sanitized UID/profile assertion |
| AUTH-04 | Negative authentication; anonymous/invalid/disabled/unapproved | — | Negative auth policy and non-enumerating error contract; F-AUTH-02; STAGING-ONLY | Wrong password, unknown identity, disabled/unapproved account and missing profile do not establish an authorized session; response does not disclose account existence | Per-case result, no-session assertion, sanitized logs |
| AUTH-05 | Session lifecycle; all active roles | — | Refresh/logout/session contract; F-AUTH-01; STAGING-ONLY | Reload/refresh/new context preserves only valid session; logout invalidates protected access | Session timeline, token state without raw token, protected-route assertions |
| AUTH-06 | Role × action authorization; SUPERADMIN/ADMIN/PETUGAS + anonymous | D02, D08 | Owner-approved action matrix and complete effective RLS/grant/function evidence; F-AUTH-01/F-AUTH-03; STAGING-ONLY | Allowed action succeeds; unauthorized direct API/table/RPC and correction attempts are denied by backend | Matrix, sanitized responses, effective policy/grant/function evidence |
| AUTH-07 | Ownership and tenant isolation; two synthetic farmers + PETUGAS | D05 | Verified ownership relationship schema and policy; F-AUTH-03; STAGING-ONLY | User A cannot read/change User B's restricted records; matching names do not grant access; anonymous is denied | Cross-user test log, record UUIDs, policy denial and ownership assertions |
| AUTH-08 | Provisioning/role/approval/account administration; privileged roles | D02, D08 | Authoritative deployed function/trigger source, caller/JWT contract, ACLs and audit design; F-AUTH-01/F-AUTH-02; STAGING-ONLY | Only authorized actor can provision/update/disable/approve; caller cannot self-assign role or approval | Exact function/deployment provenance, claims, policy/grant evidence, negative test and audit row |

### AC-3 — Durable storage, lifecycle, integrity and audit

| Test ID | Module / role | Business rule | Prerequisite / mode | Expected result | Required evidence |
|---|---|---|---|---|---|
| DATA-01 | Form-to-service-to-table mapping; relevant roles | — | Source revision and schema contract; RO-SOURCE initially | Each form's UI → service/function → table path and response/error contract is traceable | Source path/line, service/function/table map; no runtime claim |
| DATA-02 | Animal identity and IB save/read-back; PETUGAS/authorized role | D04, D06 | Isolated schema, insert/read policy, stable UUID; F-LIV-01/F-IB-01; STAGING-ONLY | Synthetic animal/IB record saves with canonical UUID; independent read-back returns same UUID; repeated same-day IB has distinct cycle identity | Run/correlation ID, animal and IB UUIDs, save response, independent read-back |
| DATA-03 | IB → PKB reminder and manual clinical PKB; PETUGAS/authorized examiner | D01, D02, D06 | PKB timing rule and result/correction contract approved; F-IB-01/F-PKB-01; STAGING-ONLY | IB creates reminder only; no automatic POSITIF/NEGATIF; manual examination result is authoritative and linked to its IB cycle | IB/cycle IDs, reminder, manual result, linkage and audit history |
| DATA-04 | Birth follow-up, actual birth, calf genealogy; PETUGAS/authorized confirmer | D03, D04, D07, D08 | Birth lifecycle, calf identity and confirmation/correction contract; F-BIRTH-01/F-LIV-01; STAGING-ONLY | Administrative follow-up creates no birth; one actual birth event may link to two or more distinct calf UUIDs; confirmed event is locked | Follow-up/event/calf UUIDs, parentage assertions, lock and correction evidence |
| DATA-05 | Durable storage and fresh-context read-back; authorized role | D04 | Independent read path and fresh browser context; F-IB-01; STAGING-ONLY | Saved record remains available by the same UUID after original context closes and a new context/relogin begins | Before/after context IDs, timestamps, UUID read-back, field comparison |
| DATA-06 | Duplicate request/idempotency and repeated IB cycles; PETUGAS/authorized role | D06 | Documented idempotency key/retry contract and unique cycle semantics; F-IB-01/F-NEG-01; STAGING-ONLY | Replaying the same logical request/key does not create duplicates; a genuinely new IB event, even same day, creates a distinct cycle | Request/correlation/idempotency IDs, row counts, distinct cycle UUID assertions |
| DATA-07 | Multi-step transaction atomicity; authorized role | D04, D07 | Disposable isolated DB, documented transaction boundary and approved failure-injection method; F-NEG-01/F-BIRTH-01; STAGING-ONLY | Injected failure rolls back the whole logical operation; no partial parent/child, orphan relation or inconsistent state remains | Before/after counts, transaction trace, FK/orphan checks, rollback evidence |
| DATA-08 | Audit trail and controlled correction; authorized examiner/admin | D02, D08 | Audit schema, append-only/history contract, actor identity and correction policy; F-AUDIT-01/F-PKB-01/F-BIRTH-01; STAGING-ONLY | PKB/birth corrections preserve old and new values, reason, actor, role, time and correlation; confirmed birth cannot be directly overwritten | Business row + audit read-back, before/after, reason, actor, timestamp |
| DATA-09 | Validation and negative integrity cases; relevant roles | D01, D02, D08 | Final constraints/status vocabulary and negative-case contract; F-NEG-01; STAGING-ONLY | Invalid dates, missing required fields, unknown status and invalid FK are rejected without partial writes or fabricated clinical/birth states | Negative-case matrix, server error/constraint evidence, zero-partial-write assertion |
| DATA-10 | Search/filter/ownership and lifecycle counts; SUPERADMIN/ADMIN/PETUGAS; PETERNAK only if activated | D03, D04, D05 | Search scope and ownership policy; F-LIV-01/F-IB-01/F-AUTH-03; STAGING-ONLY | Results are scoped by verified relationship and canonical UUID, not name matching; administrative follow-up and actual birth counts remain distinct | Sanitized filter inputs, returned UUID/count, independent ownership and count comparison |

### AC-4 — Deployment, public access and stability

| Test ID | Module / role | Business rule | Prerequisite / mode | Expected result | Required evidence |
|---|---|---|---|---|---|
| DEP-01 | General deployment route; anonymous | — | Independent anonymous HTTP inspection path; RO-ANON | General URL responds as intended without login; redirects/final URL are recorded | Timestamped HTTP trace, status/headers/final URL |
| DEP-02 | Petugas route and required assets; anonymous | — | Asset manifest and independent anonymous path; RO-ANON | Petugas route and critical assets load without 404/5xx | Route/asset status manifest, sanitized console/network log |
| DEP-03 | Deployment provenance; release owner | — | Read-only deployment metadata; RO-SOURCE/control-plane | Deployment ID, project, repository, branch/ref, commit SHA and alias match the approved release candidate | Sanitized control-plane metadata and immutable commit reference |
| DEP-04 | Deployment stability; anonymous | — | Independent probe path; three checks spanning ≥30 minutes, ≥15 minutes apart, and two network contexts where available; RO-ANON | All 3/3 anonymous checks succeed and content fingerprint is consistent; proposed QA threshold, not an existing SLA | Three timestamped traces, network context, status and content fingerprint |
| DEP-05 | Shareable client entry and responsive deployment; anonymous | — | Browser-new-context access and S05 viewport list; RO-ANON | Link opens intended shell/route without login or write and layout remains usable at target viewports | Browser/device/version, viewport screenshots, route/asset log |

## 4. Explicit D01–D08 traceability

| Rule | Required assertion | Test IDs |
|---|---|---|
| D01 | Due processing creates/updates a reminder only; no clinical result is fabricated | DATA-03, DATA-09 |
| D02 | Authorized manual PKB result is authoritative; correction is permission-checked and audited | AUTH-06, AUTH-08, DATA-03, DATA-08 |
| D03 | Administrative follow-up never increments actual-birth records/counts | STR-03, DATA-04, DATA-10 |
| D04 | Canonical animal UUID remains stable across save/read-back/reopen; external ID is optional | DATA-02, DATA-04, DATA-05, DATA-10 |
| D05 | Ownership is relationship-based; cross-user access is denied | AUTH-07, DATA-10 |
| D06 | Each IB is its own cycle; same-day repeats are distinct; replay of same request is idempotent | DATA-02, DATA-03, DATA-06 |
| D07 | One birth event may contain multiple calf UUIDs and parentage links | DATA-04, DATA-07 |
| D08 | Confirmed birth cannot be directly edited; authorized correction preserves audit history | AUTH-06, AUTH-08, DATA-04, DATA-08, DATA-09 |

## 5. Synthetic fixture contract and QA isolation boundary

**These fixtures are specifications only. None have been created or inserted.** Do not populate until L00 separately authorizes a named staging-only test window after S01/S02/S03 close the environment, auth and schema gates.

| Fixture ID | Synthetic contents | Used by |
|---|---|---|
| F-AUTH-01 | Synthetic approved SUPERADMIN, ADMIN and PETUGAS identities; dummy credentials stored only in approved staging secret handling | STR-04, STR-06, AUTH-01..03, AUTH-05..06, AUTH-08 |
| F-AUTH-02 | Wrong-password vector, unknown identity, disabled/unapproved synthetic account, profile-less Auth subject, anonymous context | AUTH-04, AUTH-08 |
| F-AUTH-03 | Two separate synthetic farmer identities and a Petugas identity; disjoint animal ownership relationships | STR-06, AUTH-06..07, DATA-10 |
| F-LIV-01 | Synthetic farmer, mother-animal UUID, optional dummy external tag, QA-only district/village references | DATA-02, DATA-04, DATA-10 |
| F-IB-01 | One synthetic mother; two same-day IB cycles with distinct UUIDs plus a later cycle; explicit idempotency/retry vector | DATA-02..06, DATA-10 |
| F-PKB-01 | Reminder due from an IB; manually recorded POSITIF and NEGATIF result cases; one authorized correction case | DATA-03, DATA-08 |
| F-BIRTH-01 | Administrative follow-up without birth; one actual birth event with at least two calf UUIDs; confirmed event for direct-edit denial/correction-path test | DATA-04, DATA-07..08 |
| F-NEG-01 | Invalid date, missing required field, unknown status, invalid FK, duplicate request key and controlled failure-injection case | DATA-06..07, DATA-09 |
| F-AUDIT-01 | Synthetic actor/profile, entity UUID, old/new values, mandatory reason, timestamp and correlation ID | DATA-08 |

### Isolation invariants
1. Separate Supabase project/ref explicitly allowlisted as QA staging; never Production and never a preview merely assumed to be staging.
2. Verify frontend URL/key, backend project ref, Auth issuer/audience, Edge Function deployment target and database identity all point to the same isolated project before any credentials or fixture are used.
3. QA dataset uses only generated UUIDs and fictional labels with `QA-S06-` prefix. No real names, phone numbers, WhatsApp numbers, NIK, farmer identities or livestock identifiers.
4. Synthetic Auth users and synthetic rows are isolated from operational identities and records; no shared IDs, ownership links or imported Production data.
5. Use a disposable test namespace/schema or dedicated QA tables with explicit ownership; document retention and cleanup owner before creating data.
6. No service-role key, database password, access token or secret may be placed in browser code, issue comments, screenshots or logs.
7. Runtime tests must be denied by default if target identity is ambiguous, if any Production endpoint/credential is detected, or if isolation cannot be independently evidenced.
8. No staging writes are authorized by this document. A separate L00 authorization must name exact project ref, allowed tables/functions, fixture scope, time window, cleanup plan and rollback/backup evidence.

## 6. Additional mandatory test scenarios

These are cross-cutting assertions embedded in the 29 IDs above; they do not create extra catalogue IDs.

- **Multi-anak/kembar:** DATA-04 must create one synthetic birth event linked to at least two different calf UUIDs. Assert one event, multiple unique calves, correct mother linkage and no accidental duplicate event. DATA-07 verifies the event/child write is atomic.
- **Duplicate request:** DATA-06 replays the same logical request with the same idempotency key and asserts exactly one logical record. A distinct IB event with a new event/cycle identity must create a new record, including on the same date (D06).
- **Atomic transaction:** DATA-07 exercises the documented multi-step transaction in a disposable QA database with controlled failure at a safe boundary. Assert all-or-nothing outcome and no orphan/partial child relations. This is NOT authorized until a separate failure-injection approval.
- **Audit trail:** DATA-08 checks append-only correction history: actor/profile, role, entity, before/after, reason, timestamp, correlation ID; ensure no silent overwrite and no direct confirmed-birth edit.
- **Cross-role access:** STR-06/AUTH-06 exercise role × action matrix against backend endpoints; AUTH-07 checks cross-farmer isolation; unauthorized requests must be denied even if UI controls or routes are manually invoked.
- **Save/read-back/reopen:** DATA-02 and DATA-05 require an independent read by UUID after the original browser context is closed and a fresh context/relogin begins.
- **Clinical state integrity:** DATA-03/DATA-09 ensure a due reminder never implies a positive clinical outcome; only a recorded authorized examination can create POSITIF/NEGATIF.

## 7. Test execution sequence and gates

The order is mandatory. A later layer cannot compensate for a failed or blocked earlier layer.

1. **Unit tests**
   - Pure business rules: due-date calculation once interval/calendar/timezone are approved; status transitions; UUID/identity invariants; idempotency key semantics; validation; multi-calf cardinality; correction/audit mapping.
   - No live services or real data. Deterministic fixtures and fixed clock.
   - Gate: all relevant unit tests pass; unresolved business parameters remain explicitly blocked, not guessed.

2. **Integration tests**
   - Service/function/database contracts, Auth UID/profile binding, transaction boundary, foreign keys, durable save, independent read-back and fresh-context persistence.
   - Only isolated staging with synthetic identities/data and separate written authorization.
   - Gate: exact schema and migration provenance reconciled; service/function source and deployment versions known; backup/rollback and cleanup plan evidenced.

3. **Security tests**
   - Role × action, anonymous denial, self-role-escalation, disabled/unapproved accounts, cross-farmer access, direct endpoint/RPC/table access, SECURITY DEFINER owner/search_path/ACL and secret exposure.
   - Positive and negative tests both required; UI-only checks do not pass.
   - Gate: S02 authoritative auth/function/trigger/policy/grant package accepted; Owner permissions matrix approved.

4. **E2E tests**
   - General/Petugas route, login, authorized data entry, save, read-back, close context, fresh-context relogin, retrieve same UUID, lifecycle transitions, audit evidence and deployment/browser stability.
   - Synthetic QA accounts only. No Production, client account or operational dataset.
   - Gate: unit + integration + security gates passed; runtime target allowlist independently verified; separate E2E authorization granted.

5. **Client acceptance**
   - Owner/client-approved scenarios on a designated client-demo environment with explicitly approved synthetic/demo data, release SHA and rollback plan.
   - Confirm role navigation, persistence, lifecycle, responsive behavior, error handling, and deployment stability. Client acceptance is not a substitute for security or data-integrity gates.
   - Gate: all mandatory tests PASS or explicitly waived by Owner with documented risk; no unresolved critical/high security or data-loss issue; deployment provenance and reachability verified.

## 8. Result semantics

| Status | Definition | Reporting rule |
|---|---|---|
| **PASS** | Test executed against the approved target and all expected assertions met with reproducible evidence | Include run ID, environment identity, timestamp, test data UUIDs, evidence references and reviewer |
| **FAIL** | Test actually executed and one or more expected assertions failed reproducibly | Include exact failed assertion, sanitized request/response/log, severity, reproduction steps and defect owner |
| **BLOCKED** | Execution cannot safely proceed because a required prerequisite, access path, artifact, decision or authorization is unavailable | Name the missing prerequisite, owner, evidence of blocker and next unblock condition; do not relabel as FAIL |
| **NOT RUN** | Test has not been attempted in the current approved run | State reason; no inference from source review, plans or another environment |

Additional evidence labels:
- **VERIFIED-IN-SOURCE:** source/static inspection only.
- **VERIFIED-RUNTIME:** executed against the exact identified environment and observed directly.
- **HISTORICAL-EVIDENCE:** prior run/report, not current-state proof.
- **INFERENCE:** reasoned interpretation, not verified fact.
- **UNKNOWN:** evidence unavailable or insufficient.

A deployment marked READY is only control-plane metadata. It cannot produce DEP-01/02/04/05 PASS without anonymous route and asset evidence. A successful save response alone cannot produce persistence PASS without independent read-back and fresh-context/relogin evidence.

## 9. Runtime prerequisites — closure register

No runtime testing may begin until every applicable item below is CLOSED with evidence and an accountable owner.

| Gate | Required closure evidence | Owner / dependency | Current WC03 disposition |
|---|---|---|---|
| G-01 Exact target identity | Approved app URL, Supabase project ref, Auth issuer, database identity, function deployment target; all independently match isolated staging | L00 + S01/S03 | BLOCKED: isolation must be re-proven for the chosen candidate |
| G-02 Deployment provenance | Exact branch, commit SHA, deployment ID, environment target and immutable artifact mapping | S01 | PARTIAL: control-plane provenance exists; public reachability remains blocked/unknown |
| G-03 Anonymous route/assets | Independent anonymous inspection path for general and Petugas routes plus asset manifest | S01 | BLOCKED: prior network/DNS path failed; do not repeat identical attempt |
| G-04 Auth source package | Exact deployed Edge Function source and deployment manifest, Auth trigger source/DDL, provisioning contract and JWT caller checks | S02 | BLOCKED: authoritative artifacts incomplete |
| G-05 Authorization package | Complete effective RLS policies, table/column grants, role memberships, function owner, SECURITY DEFINER, search_path and EXECUTE ACL | S02/S03 | BLOCKED: incomplete operational security evidence |
| G-06 Schema contract | Authoritative staging schema/table/column/constraint/FK/index/view/function inventory mapped to application contract | S03 | BLOCKED: staging QA schema and app contract require reconciliation |
| G-07 Migration provenance | Every applied staging ledger entry maps to exact versioned SQL source and immutable blob/commit; missing sources remain NOT RECONCILED | S03/S01 | BLOCKED: four staging ledger entries lack exact same-version/name source matches in inspected branch |
| G-08 Business parameter decisions | PKB interval/calendar/timezone/overdue rules; NEGATIF follow-up; birth due/confirmation windows; role scope and correction approvers | L00/Owner + S04 | BLOCKED: do not infer unresolved parameters |
| G-09 Role/action matrix | Final Owner-approved role × module × action × data-scope matrix, including whether PETERNAK stays inactive | L00/Owner + S02/S04 | BLOCKED: active-role source paths do not replace final policy approval |
| G-10 QA fixtures | Fixture manifest, generated IDs, synthetic-only data contract, no real identity linkage | S06 + S03/S02 | SPECIFIED, NOT CREATED |
| G-11 Isolation proof | Dedicated project/ref allowlist, frontend/backend/Auth/database target match, no Production credentials, isolated tables/namespace | L00 + S01/S02/S03 | BLOCKED pending independent verification |
| G-12 Backup/rollback/cleanup | Verifiable staging backup/export or disposable-project recreation plan; restore test or documented recovery; cleanup owner | S03 + L00 | UNKNOWN / NOT VERIFIED; no backup claim |
| G-13 Transaction contract | Documented atomic boundaries, idempotency semantics, uniqueness rules, retry behavior and failure-injection method | S03/S04 | BLOCKED pending source/schema evidence |
| G-14 Audit contract | Audit schema, immutable history semantics, required fields, access policy and correction workflow | S02/S03/S04 | BLOCKED pending authoritative evidence |
| G-15 Visual test map | Page × role × navigation × component/form/state × viewport matrix and required screenshot inventory | S05 | PARTIAL; source inventory exists, anonymous runtime visuals blocked |
| G-16 Test harness | Reproducible test runner, deterministic clock/fixtures, evidence redaction, run IDs, logs and cleanup | S06 + S02/S03/S05 | NOT READY; design only |
| G-17 Separate test authorization | L00 written approval naming environment ref, allowed test actions, synthetic fixtures, scope, time window, cleanup and stop conditions | L00 | NOT GRANTED by this blueprint |
| G-18 Client acceptance authority | Named client-demo URL/release SHA, approved demo data, role accounts and acceptance sign-off owner | L00/Owner | NOT DEFINED / NOT READY |

### Current known blockers carried forward
- S01 evidence: Vercel deployment control-plane metadata may show READY, but anonymous public route/assets/browser reachability remains UNKNOWN/BLOCKED. Do not repeat identical failed DNS/network attempts.
- S02 evidence: deployed Auth/Edge Function source, Auth trigger, complete effective RLS/grants/ACL and trusted provisioning boundaries remain incomplete; no login/function invocation.
- S03 evidence: staging project metadata shows seven RLS-enabled public tables and four migration ledger entries; the four ledger version/name pairs lack exact same-version/name source files in the inspected branch. Candidate SQL with another timestamp is not equivalent proof. No staging mutation.
- S04 evidence: D01–D08 are Owner-approved; PKB timing/calendar/timezone and NEGATIF follow-up remain unresolved parameters.
- S05 evidence: source inventory exists; anonymous responsive screenshots and runtime visual verification remain blocked/unknown.
- S06: all 29 IDs are documented; runtime execution is NOT RUN/BLOCKED by design and authorization boundary.

## 10. WC03 S06 disposition and safety attestation

**Documentation status:** DONE — 29/29 test IDs consolidated and mapped to module, role, D01–D08, prerequisite, expected result and evidence. Acceptance criteria, cross-cutting integrity scenarios, synthetic fixture contract, staged execution sequence, status semantics and 18 runtime gates are defined.

**Runtime status:** NOT RUN. No runtime test was attempted under this mandate. Tests requiring environment access remain BLOCKED until their prerequisites and separate authorization are closed.

**READ-ONLY attestation:** This artifact is documentation only. No application login, registration, form submission, operational search, transaction, RPC/Edge Function invocation, SQL, migration, staging or Production write, configuration change, secret access, deployment, or client-data access was performed. Creating this documentation branch/file and posting the Issue report does not change application/runtime environments.

**Next action:** L00 reviews this blueprint, resolves the named Owner decisions/gates, and issues a separate narrowly scoped authorization before any future staging-only runtime work.
