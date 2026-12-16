# KIBAR Lite 8.0 — Frontend & UX Blueprint
**Work Cycle:** 03  
**Staff:** S05 — Frontend & UX Engineer  
**Status:** DOCUMENTATION COMPLETE — L00 REVIEW / CONTRACT FREEZE PENDING  
**Runtime visual verification:** NOT VERIFIED / BLOCKED  
**Authority:** STRICT READ-ONLY. This is a target UX specification and source-based inventory. It does not authorize implementation, login, form submission, operational search, backend invocation, SQL, migration, Auth/database changes, configuration, deployment, merge, or Production access.

## 1. Purpose and governing principles

This blueprint translates the Owner-designated reference experience and the approved business decisions D01–D08 into a proposed KIBAR Lite 8.0 frontend contract. Preserve the recognizable KIBAR experience—blue agricultural identity, clear welcome/dashboard, prominent operational quick actions, simple cards, locality-aware workflows, and mobile-first access—while correcting unsafe or ambiguous behavior identified in the source and staff reviews.

**Design principles**
1. Familiar workflow, not blind code cloning: preserve terminology and useful interaction patterns; do not inherit legacy security/business defects.
2. Task-first navigation: IB, PKB, Kelahiran, and Pencarian are the primary operational journeys.
3. One canonical identity: animal UUID and exact IB-cycle identity drive every downstream link.
4. Explain state honestly: distinguish saved, pending confirmation, reminder due, clinical result, and failed/unknown outcomes.
5. Progressive disclosure: show only actions relevant to the approved role and current record state; backend remains the authority.
6. No destructive action by default: protected history is read-only; corrections use reasoned, audited workflows.
7. Responsive continuity: same task vocabulary and data hierarchy on desktop, tablet, and phone.
8. Evidence before release: source inspection is not runtime acceptance; screenshots and browser evidence are required before client demo approval.

## 2. Evidence baseline and limitations

### 2.1 Owner-designated structural reference
- Repository: `unto22unti29-sketch/kibar-lite`
- Reference commit: `1afec92eca0878a9a9cc16353babbc360757c4f3`
- Main source: `index.html`, blob `49af50a2b2981d5a6c4b3c56d2f6ac8e91bf7265`
- Petugas source: `petugas/index.html`, blob `898fb584aa9de167415293d6597e9f37c8e38980`
- Main source sections previously inspected: HTML shell/page IDs and operational handlers around lines 372–801.
- Reference deployment metadata reported by S01: Vercel deployment `dpl_wdkCjwMg3qDUYhPerYs2fVGrKado`, state READY, associated SHA above. READY is control-plane evidence only.

### 2.2 Evidence labels used
- **VERIFIED-SOURCE:** directly present in the immutable source commit; does not prove execution or deployed behavior.
- **HISTORICAL-STAFF-REPORT:** finding reported by another staff member; attributed, not independently rerun here.
- **OWNER-APPROVED:** explicit business rule approved by Owner/L00.
- **PROPOSED-UX:** recommended KIBAR 8.0 design, pending L00/Owner and backend contract review.
- **UNKNOWN:** evidence is insufficient.
- **BLOCKED:** approved verification path unavailable or not authorized.
- **NOT-IN-SCOPE:** action prohibited by this read-only mandate.

### 2.3 Runtime boundary
No anonymous browser screenshot, viewport render, console capture, login, form submission, operational search, or live API call was performed for this WC03 blueprint. Prior S01/L00 reports state anonymous inspection was blocked on their available path; that does not prove the deployment is down. No visual/runtime acceptance is claimed. The source commit is a structural/behavioral reference, not a claim that all legacy behavior is approved for 8.0.

## 3. Sitemap and page inventory

### 3.1 Proposed information architecture
```
KIBAR Lite 8.0
├── Public / Entry
│   ├── Main sign-in (/)
│   └── Petugas entry (/petugas/)
├── Workspace (authenticated)
│   ├── Dashboard
│   ├── Operasional
│   │   ├── Input IB
│   │   ├── Input / Pemeriksaan PKB
│   │   ├── Tindak Lanjut
│   │   ├── Input Kelahiran
│   │   └── Pencarian Ternak
│   │       └── Detail Ternak & Riwayat Reproduksi
│   ├── Data & Reports
│   │   ├── Daftar Ternak (scope-limited)
│   │   └── Laporan / Ekspor (approved scope)
│   └── Administration (role-gated)
│       ├── Persetujuan / Provisioning Akun
│       ├── Pengguna & Petugas
│       ├── Wilayah & Penugasan
│       ├── Antrian Revisi / Exceptions
│       ├── Spam / Recovery (if retained and approved)
│       └── Audit Log
└── System states
    ├── Unauthorized / Session expired
    ├── Offline / Connection lost
    └── Service unavailable
```

The URLs above are proposed route names. Only `/` and `/petugas/` are evidenced as top-level entry documents in the reference source. The 13 legacy page IDs are SPA sections, not independently verified public routes.

### 3.2 Legacy source page inventory (VERIFIED-SOURCE)
| Legacy page ID | Existing purpose observed | WC03 treatment |
|---|---|---|
| `home` | Ringkasan/dashboard | Preserve as role-specific dashboard |
| `ib` | Input/data IB | Preserve workflow; redesign around distinct cycle and canonical animal |
| `pkb` | Search IB and record PKB | Preserve exact-cycle selection; separate reminder from clinical result |
| `birth` | Search mother/IB and record birth | Redesign to support one birth event with multiple calves and confirmation |
| `records` | Pencarian Data; linked IB/PKB/birth | Promote to primary search/detail journey |
| `reports` | Unduh Dokumen/CSV | Scope-bound report center; no unrestricted export |
| `animals` | SUPERADMIN livestock list/search/delete | Replace destructive bulk-delete UX with protected identity/archival workflow |
| `staff` | Data Petugas/edit | Role/scope-limited account directory |
| `users` | Pengguna | Privileged account administration |
| `create` | Buat Akun Cepat | Privileged provisioning request/action; no client-granted role |
| `approvals` | Persetujuan akun | Only if provisioning/approval policy is Owner-approved and backend-backed |
| `repair` | Antrian Revisi | Admin work queue, auditable transitions |
| `spam` | Spam/pemulihan | Quarantine/recovery capability; destructive purge requires explicit policy and safeguards |

### 3.3 Page inventory and key components (PROPOSED-UX)
| Page | Main components | Primary user outcome |
|---|---|---|
| Entry / sign-in | Brand panel, role-neutral identifier/password, password reveal, accessible notices | Authenticate and resolve role from trusted profile; no user-selected privilege |
| Petugas entry | Dedicated branded login, onboarding request if approved, help/error state | Enter approved Petugas flow without immediate unverified activation |
| Dashboard | Greeting, region/scope label, KPI cards, due/overdue queues, recent activity, quick actions | Understand work and next action at a glance |
| Input IB | Animal/farmer selector, wilayah selector, date, dam details, bull/batch suggestion, cycle summary | Record one new insemination cycle |
| PKB | Search/select exact IB cycle, examination date, manual result, pregnancy age display, history | Record an actual examination against the correct cycle |
| Tindak Lanjut | Due/overdue task list, source cycle, due date/rule label, action status | Work administrative follow-up without implying birth |
| Kelahiran | Select exact mother/cycle, observed birth date, event details, repeatable calf subform, confirmation state | Report one actual birth event and one or more calves |
| Pencarian Ternak | Name/identifier search, district/village filters, status/history summary, pagination | Find the correct animal and open its permanent record |
| Detail Ternak | UUID identity header, verified owner, location, IB cycle timeline, PKB exams, follow-ups, birth events/calves, audit/history | Review linked history without merging cycles |
| Reports | Report type, date range, region scope, preview/count, export permission notice | Export only authorized and filtered information |
| Administration | Role-gated tabs, account status, assignments, queues, audit events, confirmation dialogs | Perform authorized administration with evidence |
| Exceptions / recovery | Conflict list, reason, source record, action history, restricted resolution controls | Resolve ambiguity without silent overwrite/delete |

## 4. Page × role × navigation matrix

### 4.1 Role baseline
- **SUPERADMIN, ADMIN, PETUGAS:** active role candidates evidenced in the reference and S02 blueprint.
- **PETERNAK:** INACTIVE / NOT PROVISIONABLE unless separately activated by Owner. Do not display as a selectable role or expose routes based on latent code branches.
- This is not a final permission grant. S02's backend role/action/scope matrix and unresolved Owner decisions govern authorization.

Legend: **D** = dashboard/navigation entry proposed; **R** = read within authorized scope; **W** = write/action only if S02 backend permission and business conditions permit; **C** = conditional Owner policy; **—** = no access by default. Every R/W is server-enforced; frontend menu hiding is not security.

| Page / capability | SUPERADMIN | ADMIN | PETUGAS | PETERNAK |
|---|---:|---:|---:|---:|
| Main sign-in | D | D | Redirect/entry to Petugas portal | — |
| Petugas sign-in | — | — | D | — |
| Dashboard | D/R global only if authorized | D/R assigned region | D/R assigned scope | — |
| Input IB | W* | W* | W* | — |
| PKB examination/result | W* | W* | W* | — |
| Tindak Lanjut | W* | W* | W* | — |
| Report actual birth | W* | W* | W* | — |
| Confirm birth | C | C | C | — |
| Pencarian ternak | R/W* | R/W* | R/W* | — |
| Detail ternak/history | R/W* | R/W* | R/W* | — |
| Reports/export | C | C assigned region | C assigned scope | — |
| Data Petugas | W* | C same region | — | — |
| Pengguna/account list | W* | C limited roles/scope | — | — |
| Provision/approve account | W* | C pending Owner policy | — | — |
| Wilayah/assignment | W* | C assigned scope | — | — |
| Antrian revisi | W* | W* | R/request only if approved | — |
| Spam/recovery | C | C | — | — |
| Audit log | R/W* restricted | R own region subset if approved | — | — |

* Proposed capability subject to final per-action authorization contract, effective RLS/grants/ACL, and server-side enforcement. It is not authorization to implement or test.

### 4.2 Navigation composition
- **All active roles:** Home, Input IB, PKB, Tindak Lanjut, Kelahiran, Pencarian (only if action/scope is approved).
- **SUPERADMIN:** administration workspace, user/staff, assignments, approvals, exceptions/recovery, reports and audit.
- **ADMIN:** assigned-region operational workspace; staff/user and approvals only if L00 explicitly approves the action and backend enforces role/scope.
- **PETUGAS:** compact operational navigation, limited to assigned region/records; no account administration or global destructive tools.
- **PETERNAK:** no navigation while inactive.
- On phones, retain a five-item bottom navigation for the most frequent approved destinations; remaining links go into “Lainnya”/menu. Never make hidden navigation the only security control.

## 5. Dashboard specification by role

### 5.1 Shared dashboard shell
Keep reference pattern: KIBAR hero/banner, greeting card, large action tiles, compact KPI cards, and recent activity panel. Add explicit scope chip (“Kabupaten Tuban”, assigned kecamatan, or assigned record scope), data freshness timestamp, and accessible refresh state.

KPI cards must be computed by backend-authorized aggregate queries, not inferred from partial client caches. Each card opens a filtered list only if the role has permission.

### 5.2 SUPERADMIN dashboard
- Global operational totals: IB cycles, manual PKB examinations by result, pending birth confirmations, due/overdue follow-up tasks.
- Administration queue: pending account requests, unresolved identity/duplicate conflicts, repair queue, controlled correction requests.
- System health: latest successful data refresh, backend/service availability, scheduler last-run/lag indicator if provided by backend.
- Quick actions: Input IB, PKB, Kelahiran, Pencarian, Admin/Users, Reports.
- Do not show unverified “success” counts or expose secrets/security-only logs in a general dashboard.

### 5.3 ADMIN dashboard
- Totals restricted to assigned region(s): IB cycles, manual PKB results, follow-up due/overdue, reported births pending confirmation.
- Work queues for staff in authorized region, approval tasks only if Owner policy permits, and data-quality exceptions.
- Quick actions: Input IB, PKB, Kelahiran, Pencarian, Petugas/assignment (only if approved).
- Scope label and filter cannot be widened by client query parameters.

### 5.4 PETUGAS dashboard
- Assigned-scope totals and “Pekerjaan Saya”: IB recorded, PKB tasks due, follow-up due/overdue, births reported awaiting confirmation.
- Recent activity limited to authorized actor/assigned scope.
- Quick actions: Input IB, Input PKB, Tindak Lanjut, Kelahiran, Pencarian.
- Clear offline/unsent state if drafts are supported; do not imply server persistence while offline.
- No admin, global metrics, account approvals, bulk-delete, or unrestricted exports.

### 5.5 PETERNAK
No dashboard or login in this release while the role remains inactive. Future activation requires Owner decision, verified farmer-profile ownership (D05), explicit permissions, and a separate acceptance plan.

## 6. Operational form and interaction specifications

### 6.1 Shared form behavior
- Show required marker and plain-language field help; use correct input types and keyboard labels.
- Preserve entered values after validation/server failure, but never claim a save occurred.
- Disable duplicate submit while a request is in flight; use a request/idempotency key supplied by the backend contract.
- On success, show canonical record ID/reference and a link to the saved detail; success is shown only after server confirmation.
- For network timeout, show “Status penyimpanan belum dapat dipastikan” and offer safe status reconciliation; do not invite blind resubmission that can create duplicates.
- Keep field-level validation and form-level summary; focus the first invalid field.
- Confirmation is required for privileged corrections, not for routine field navigation.
- No browser localStorage/IndexedDB data is treated as durable operational storage. Any draft/offline queue needs a separately approved encrypted, conflict-aware design.

### 6.2 Input IB
**Source-observed fields/behavior:** date, kecamatan, desa/kelurahan, farmer name, animal name, dam type, dam age (years), bull, batch; Bull/Batch suggestions are derived from prior IB rows. The source inserts to `inseminations`. This does not prove persistence or authorization.

**Proposed 8.0 UX fields**
- Animal: select existing animal by permanent UUID/verified identifier; create-new animal path only if authorized and specified.
- Farmer: select verified farmer profile relationship; no free-text name as ownership proof (D05).
- Wilayah: kecamatan then desa/kelurahan, with dependent lookup and server-validated assignment.
- IB event: date/time (time requirement TBD), dam type, age and approved unit/range, bull, batch, additional approved service details.
- Cycle preview: animal UUID, farmer identity, locality, and “Ini akan membuat siklus IB baru” confirmation cue.
- Save response: new cycle ID, recorded timestamp, actor, and next eligible task summary if backend returns it.

**Rules**
- Each submission represents one distinct IB event/cycle (D06), including repeated/same-day events.
- Retry of one request must be idempotent; two genuine events must have different cycle IDs.
- No matching/ambiguous animal or unverified farmer: block save and route to controlled resolution.
- Do not auto-select “latest” animal cycle for downstream records.

### 6.3 PKB examination
**Source-observed behavior:** search IB by animal name and optional kecamatan/desa; user selects a result; enters examination date and POSITIF/NEGATIF; pregnancy age is displayed/calculated; inserts a manual record in `pkb_records` linked by `insemination_id`. Source history can show prior PKB rows.

**Proposed 8.0 UX**
- Search/select a specific animal and exact IB cycle. Result card must show stable animal identity, farmer, district/village, IB date, cycle sequence/ID, and prior examination summary.
- Examination date; explicit required result POSITIF or NEGATIF; age/notes only per approved clinical specification.
- Display PKB reminder separately from examination result.
- Show reminder due date and calculation policy/version if supplied; do not convert reminder into POSITIF/NEGATIF (D01).
- Only authorized examiner may save actual result (D02). Corrections use separate privileged action with reason and before/after history.
- NEGATIF next step is not assumed; show only the Owner-approved follow-up option when finalized.

### 6.4 Tindak Lanjut
This is a first-class page, not a synthetic label derived from “IB total minus PKB total”.

- List tasks with animal UUID/name, exact IB cycle, task type, due date, status, assigned staff/scope, source rule/version, and last update.
- Distinguish NOT_DUE, DUE, OVERDUE, COMPLETED, CANCELLED, SUPERSEDED (actual enum/status values remain backend contract items).
- Actions: open animal/cycle detail, record follow-up outcome, report observed birth (separate form).
- No scheduler action may create a clinical PKB result or actual birth (D01, D03).
- Show “Belum ada tindak lanjut” only after a successful empty response, not when fetch fails.

### 6.5 Kelahiran / birth event and calves
**Source-observed legacy form:** search/select mother by animal name and IB history; birth date; calf name; calf sex; age calculation; confirmation status set to pending. Legacy source includes date-parity sex recommendation/override prompt and a legacy IB+9 calendar months+12 days age calculation. These are legacy behaviors only, not approved 8.0 clinical rules.

**Proposed 8.0 UX**
- Select mother by immutable animal UUID and exact relevant IB cycle; display verified farmer and location.
- Record actual observed birth date and reporter; create one birth-event record.
- Repeatable “Tambah Pedet” subform: each calf has its own identity UUID, optional name, sex and only approved attributes; allow 1..N calves (D07).
- Do not infer sex from date parity. Sex must be recorded from observation; if a later correction is allowed, require the approved correction path and audit.
- Status shown as “Dilaporkan — menunggu konfirmasi” until authorized confirmation; never call it confirmed on submit.
- Confirmed event and protected mother/cycle/calf links are read-only in ordinary mode (D08). “Ajukan koreksi” opens a separate privileged, reason-required flow preserving before/after.
- Age/expected-date calculations are display-only until calendar, timezone and rule parameters are Owner-approved. Never hardcode legacy intervals as 8.0 policy.

### 6.6 Pencarian ternak and detail
**Source-observed legacy behavior:** requires a name query (animal or farmer), optional kecamatan/desa filters, queries IB records and joins PKB/birth history; detail modal shows animal, farmer, locality, IB facts, PKB history and birth summary. Source query caps exist and no pagination was evident in the inspected handler.

**Proposed 8.0 search**
- Search by animal name, farmer name (only as a search attribute), permanent UUID, and approved external ear-tag/registration ID.
- Filters: kecamatan → desa/kelurahan (dependent, alphabetic), lifecycle/task status, date range, and assigned staff only if backend contract permits.
- Search results paginated with total/next cursor; explicit sort (newest event default); no arbitrary 1000-row cap exposed as completeness.
- Deduplicate by canonical animal UUID for animal directory; show each IB cycle separately in history.
- Avoid leaking whether a record exists outside the caller's authorized scope.
- Empty search prompt, loading skeleton, no-results guidance, permission-denied state, and retry state must be distinct.

**Detail page**
- Header: animal UUID, display name, optional external identifier + issuer, verified farmer relation, current location, identity status.
- Timeline: every IB cycle separately; linked PKB reminders and manual examinations; follow-up tasks; birth events; each calf; corrections and relevant audit trail.
- Clearly label automation-generated administrative tasks versus human-recorded facts.
- No identity merge by name/location. Ambiguous legacy records enter an identity-resolution queue (D04).
- No direct hard-delete from detail page. Merge/reassign/correct is a privileged audited workflow.

### 6.7 Administration
- **Users/staff:** name, normalized identifier, role, approval/active/suspended status, assigned region, onboarding status, last change, audit history. Mask contact identifiers where appropriate.
- **Provisioning/approval:** fixed-purpose server action; client-supplied role/status never trusted. Pending Petugas request is not an operational account until approved per Owner policy. Current S02 safer default is SUPERADMIN-only provisioning pending Owner decision.
- **Region/assignment:** assign only existing validated region IDs; scope changes require reason and audit; do not permit ADMIN to widen own scope.
- **Repair queue:** status, priority, assigned owner, target module, evidence, comments, and transition history; no destructive delete as default.
- **Spam/recovery:** quarantine and restore preview, linked-history impact, expiry, actor and reason; permanent purge requires separate policy, strong confirmation and retention/legal decision.
- **Reports:** filter by server-authorized region/date/type; preview record count and included fields; export logs and access; no unrestricted raw-table export.
- **Audit:** read-only timeline for authorized roles; show actor/action/entity/time/reason/correlation ID; never display tokens, passwords or secrets.

## 7. UI state model and user messaging

| State | Trigger / meaning | UI treatment | Required behavior |
|---|---|---|---|
| Loading | Request in progress | Skeleton/spinner + action context | Prevent duplicate action; preserve layout; announce loading accessibly |
| Empty | Successful response with zero records | Helpful empty panel and next step | Never use empty state for failed request |
| Success | Server confirms committed action | Success toast/panel with record ID and detail link | Do not use optimistic success; provide read-back path |
| Error | Server rejects/fails or unexpected exception | Plain-language error + correlation reference | Preserve form input; log sanitized diagnostic; retry only when safe |
| Validation | Client or server field/business rule fails | Inline field message + summary | Focus first invalid field; no request if local validation fails |
| Unauthorized | No session, role/status invalid, scope denied, or forbidden action | Distinguish sign-in required vs access denied | Fail closed; no protected data in UI; provide safe return/contact route |
| Offline | Network unavailable or request cannot reach service | Persistent offline banner and unsent/unknown status | No claim of save; queue only if separately approved; reconcile uncertain request before retry |
| Session expired | Refresh/authentication no longer valid | Session-expired page/dialog | Clear protected data and reauthenticate; preserve only safe non-sensitive draft if approved |
| Partial data | Some dependent data failed (e.g. PKB history) | Mark affected panel incomplete | Do not present missing history as “none” |
| Conflict | Concurrent update/identity ambiguity/cycle mismatch | Conflict panel with source facts | No silent overwrite; route to authorized resolution |

### Required state text examples
- Loading: “Memuat data dari server…”
- Empty: “Belum ada data pada cakupan ini.”
- Success: “Tersimpan di server” plus stable reference; only after confirmed commit.
- Error: “Data belum berhasil disimpan. Isian Anda tetap tersedia.”
- Uncertain network result: “Status penyimpanan belum dapat dipastikan. Periksa status sebelum mengirim ulang.”
- Unauthorized: “Akun Anda tidak memiliki akses ke data/tindakan ini.”
- Offline: “Koneksi terputus. Perubahan belum dikirim ke server.”

## 8. Frontend ↔ backend integration contract

The frontend must call typed, documented application services; it must not treat client-side filters, role flags, or hidden buttons as authorization.

| UX capability | Required backend contract | Frontend responsibility | Acceptance evidence |
|---|---|---|---|
| Session/profile | Auth subject → authoritative profile, role, active/approval status, scope | Render only after server-backed authorization state; handle stale/expired session | AUTH-01..05; sanitized identity assertions |
| Dashboard KPIs | Scope-enforced aggregate read model | Display freshness, scope and partial failures | AC-1/AC-2; query/role evidence |
| Geography | Read-only district/village catalogue with stable IDs and parent relation | Cascading selectors, loading/error/empty | DATA-01; fixture geography |
| Animal lookup | Search endpoint with authorization scope, stable UUID, pagination/cursor | Debounce, filters, empty/error states, no client-side scope trust | STR-06, AUTH-07, DATA-01 |
| IB command | Validated create-IB command, verified farmer/animal, unique cycle ID, idempotency key | Submit once, show response and read-back link | DATA-02, DATA-05 |
| PKB reminder | Read-only reminder/task projection, rule/version/due date | Display separately from clinical result | DATA-03 / AC-BIZ-01 |
| PKB exam | Authorized manual examination command, exact IB cycle ID, explicit outcome, correction workflow | No auto result; require explicit cycle/result; show history | DATA-03 / AC-BIZ-02 |
| Follow-up | Task query + state transition command; exact source cycle | Distinguish task from actual event; no client date arithmetic authority | DATA-04 / AC-BIZ-03 |
| Birth event | Report actual event command, 1..N calf identities, pending confirmation | Repeatable calf collection, explicit pending state | DATA-04 / AC-BIZ-07 |
| Confirm/correct birth | Privileged confirm/correction command, reason and before/after audit | Protected read-only view; separate correction request | AUTH-06, DATA-04 / AC-BIZ-08 |
| Admin | Narrow functions for account, assignment, queue and audit operations | Display only approved actions; confirmation and audit context | AUTH-08; STR-06 |
| Reports | Scope-enforced export service and export audit | Preview scope/count; mask/omit restricted fields | DATA-01, DATA-08 |

**Contract status:** the above is a proposed interface boundary, not an assertion that endpoints exist. S03 WC03 backend/database blueprint and S02 exact trusted function/RLS/grant evidence are not yet read-back verified in this report. No endpoint names, table schema, response payloads, or permission grants are invented. S03/S02 must provide exact request/response schemas, error codes, canonical IDs, transaction boundaries, idempotency behavior, pagination, scope derivation, and audit event contracts before UI implementation is considered ready.

### Integration rules
1. Every write request includes a stable request/correlation ID and backend-supported idempotency key.
2. Backend derives actor identity, role, approval, and region scope from verified session/profile; ignore client-supplied actor/role/scope.
3. Return canonical UUIDs and explicit business state; do not infer persisted state from HTTP 200 alone.
4. Use independent read-back for durable acceptance; never rely only on local component state.
5. On timeout, use request-status lookup or idempotent replay; do not create a second business event.
6. Server validation is authoritative; frontend validation is usability only.
7. Use cursor pagination and explicit partial/error metadata for large histories.
8. All corrections and privileged changes return an audit/correlation reference.
9. Never expose service-role credentials or secrets in browser code.
10. No direct frontend table mutation for privileged workflows; use narrow authorized backend commands.

## 9. Responsive behavior

### 9.1 Breakpoint strategy (PROPOSED-UX)
| Class | Target width | Layout behavior |
|---|---:|---|
| Small mobile | 320–374 px | Single column; compact headers; 2-column quick actions only if labels remain readable; bottom nav; no horizontal page scroll |
| Mobile | 375–600 px | Single-column forms/cards; 3-column quick action grid where legible; fixed bottom navigation with safe-area inset; full-width primary actions |
| Tablet portrait | 601–900 px | Compact sidebar or collapsible navigation; two-column forms; KPI grid 2×2 or 4 columns if labels fit; touch targets ≥44 px |
| Tablet landscape | 901–1199 px | Persistent collapsible sidebar; 2-column content; forms 2 columns; tables convert to responsive cards if cramped |
| Desktop | ≥1200 px | Sidebar + sticky top bar; max-width content; 3–4 KPI columns; split detail/timeline where useful |

These are target breakpoints, not verified render results. Legacy source has CSS breakpoints at 900, 800, 601, 600, 560, 420, 380 and 370 px; Petugas entry has a max-width 420 px treatment. Do not treat legacy breakpoints as proof of successful responsive behavior.

### 9.2 Interaction requirements
- Mobile: bottom navigation must not cover form submit buttons; include `env(safe-area-inset-bottom)`; ensure modals fit viewport and scroll internally.
- Tablet: controls and cards support touch; no hover-only affordances; landscape form layout remains readable.
- Desktop: keyboard navigation, visible focus, logical tab order, skip-to-content, stable sidebar, and no excessively wide forms.
- All widths: no clipped labels, overlapping dialogs, horizontal overflow, inaccessible dropdown options, or hidden submit/cancel actions.
- Tables: use sticky headers only when tested; prefer stacked cards at narrow widths.
- Text and controls: support zoom and browser text scaling; avoid fixed heights that clip errors or translated content.

## 10. Screenshot and visual acceptance plan

No screenshot is currently accepted as runtime evidence. Capture only after L00 grants a separate safe anonymous/runtime QA window and the deployment is identified; no login or operational data is needed for public entry screenshots. Authenticated pages require an explicitly approved isolated synthetic staging environment and separate written authorization.

### 10.1 Required screenshot set
| ID | Page/state | Viewport | Required capture |
|---|---|---:|---|
| SS-01 | Main entry, default | 1440×900 | Full page and initial viewport |
| SS-02 | Main entry, narrow | 390×844 | Full page, tabs, fields, buttons |
| SS-03 | Petugas entry, narrow | 360×800 | Full page, no clipped login controls |
| SS-04 | Dashboard SUPERADMIN | 1366×768 | Synthetic staging only; role/scope, KPI, queues, quick actions |
| SS-05 | Dashboard ADMIN | 1024×768 | Synthetic staging only; assigned-region scope and navigation |
| SS-06 | Dashboard PETUGAS | 768×1024 | Synthetic staging only; operational quick actions and task cards |
| SS-07 | Input IB | 390×844 | Form top/middle/bottom, dependent locality selector, validation |
| SS-08 | Input PKB | 390×844 | Exact cycle selection, reminder vs result distinction, history |
| SS-09 | Tindak Lanjut | 768×1024 | Due/overdue/complete states; task vs actual birth |
| SS-10 | Kelahiran multi-calf | 390×844 | Mother/cycle, event, two calf rows, pending confirmation |
| SS-11 | Pencarian Ternak | 390×844 | Search, dependent filters, loading/no-results/results |
| SS-12 | Detail Ternak | 1024×768 | Permanent identity and separate IB/PKB/follow-up/birth timeline |
| SS-13 | Administration | 1366×768 | Role-limited tabs, approval/assignment/audit state |
| SS-14 | Error/unauthorized/offline | 390×844 | Each state visibly distinct and actionable |
| SS-15 | Tablet landscape operational form | 1024×768 | Two-column form, visible actions, no overflow |
| SS-16 | Smallest supported viewport | 320×740 | Navigation, modal, form controls and footer/safe-area |

Capture metadata for every screenshot: UTC/local timestamp, exact URL, deployment ID, commit SHA, browser/version, OS/device, viewport CSS pixels, device scale factor, zoom, role/fixture ID (synthetic only), test ID, screenshot filename, and any sanitized console/network error reference.

### 10.2 Visual acceptance criteria
- Branding/layout recognizable as KIBAR; hierarchy clear and consistent.
- Every page has visible title, context/scope, primary action and return/navigation path.
- No horizontal page scroll at target viewports.
- No overlapping/clipped buttons, labels, dropdowns, cards, dialogs or bottom nav.
- Tap targets ≥44×44 CSS px where practical; keyboard focus visible.
- Required/error fields announced and visually associated with input.
- Loading, empty, error, success, unauthorized and offline are distinct and not conflated.
- No fake/optimistic success; saved record ID and read-back link appear only after server confirmation.
- IB cycle, PKB reminder, manual PKB result, follow-up, actual birth, confirmation and each calf are visibly distinct.
- No automatic clinical result or automatic birth presentation.
- Confirmed birth protected fields are read-only outside authorized correction.
- Role navigation matches approved matrix; direct API authorization separately tested.
- No secrets, tokens, real client records, or personal data in screenshots.
- No console errors, failed required assets, broken routes, or unhandled network errors in the approved test context.
- Every screenshot maps to a test ID and acceptance criterion.

## 11. Alignment with Owner-approved D01–D08

| Decision | Required UX consequence | Forbidden UX behavior |
|---|---|---|
| D01 PKB reminder only | Reminder card/task with due date and cycle; separate examination form | Auto-fill or show automatic POSITIF/NEGATIF as a clinical result |
| D02 Manual PKB authoritative | Explicit manual result, examiner/date, exact cycle; correction history | Silent result overwrite or inferred clinical outcome |
| D03 Follow-up ≠ birth | Follow-up task list and separate actual birth report/confirmation | Creating a birth or calf from due/overdue date |
| D04 Permanent animal UUID | Stable identity header and identity resolution | Matching/merging by name, owner, or location alone |
| D05 Verified ownership | Verified farmer selector and scope label | Treating typed farmer name as ownership proof |
| D06 Every IB is a cycle | Cycle list/sequence; downstream exact-cycle selector | Merging repeated/same-day IB or defaulting to latest cycle |
| D07 Multiple calves | Repeatable calf subform; one birth event → N calf identities | One birth = one calf or twins boolean only |
| D08 Confirmed birth correction | Protected read-only state; privileged reasoned correction and audit | Ordinary edit/delete of confirmed birth and genealogy |

Owner approval reference: Issue #38 comment `7768546915`. Approval is business-rule authority, not implementation or runtime test permission.

## 12. Dependencies, open decisions and risks

### 12.1 Cross-staff dependencies
- **S01 Architecture:** approve target route/module map, reference boundary, deployment environment and release evidence requirements.
- **S02 Auth:** final active role/action/scope matrix; Petugas onboarding/approval; server-derived identity and role; session-expiry behavior; protected correction permissions; PETERNAK inactive.
- **S03 Backend/Database:** canonical schemas/UUIDs, geography catalogue, API/command contracts, pagination, validation/error payloads, idempotency, transaction semantics, read-back, audit and scheduler projections. WC03 S03 deliverable was not present in the materials read for this report; contract remains PENDING.
- **S04 Business:** D01–D08 approved; exact PKB timing/calendar/timezone, NEGATIF workflow, follow-up timing, birth confirmation authority, calf fields and correction parameters remain TBD.
- **S06 QA:** map SS-01…SS-16 to final test IDs and fixture prerequisites; authenticated screenshots only after staging and separate authorization. S06 master QA blueprint is available; runtime is NOT RUN/BLOCKED.

### 12.2 Owner decisions required before UI contract freeze
1. Confirm final sitemap/navigation and whether Reports, Admin, Spam/Recovery, Repair and Animal Administration remain in the 8.0 release.
2. Approve per-role page/action/scope matrix, including who can confirm births and request/approve corrections (S02 P-08/P-09/P-13/P-17 dependencies).
3. Confirm Petugas onboarding: public request vs invite/provisioning, approval actor, and whether account is pending before approval.
4. Confirm PETERNAK remains inactive for this release.
5. Approve geography source/coverage and staff assignment model.
6. Approve final form fields and validation ranges/units for IB, PKB, birth and calf.
7. Decide PKB reminder interval/calendar/timezone/overdue/catch-up and NEGATIF follow-up; do not inherit legacy IB+4 months or IB+9 months+12 days as policy.
8. Confirm whether offline draft is required; default recommendation is no offline write queue until conflict/security design is approved.
9. Confirm reports/export scope, masking, retention and audit.
10. Approve whether client-demo uses synthetic fixtures only and which exact deployment/URL is the candidate.

### 12.3 UX risks
- Legacy source displays automatic PKB/birth logic that conflicts with D01–D03; must not be copied.
- Legacy birth UI uses date-parity sex recommendation; not a valid observation and should be removed.
- Legacy birth record is one calf-shaped row; D07 requires event + multiple calf identities.
- Legacy search keyed by names and limited result caps; D04/D05 require UUID/verified ownership and pagination.
- Legacy direct Supabase table writes and frontend role checks do not establish backend authorization.
- Legacy admin livestock page includes permanent delete; conflicts with identity/history safety unless separately approved.
- Legacy dashboard “follow-up” count is derived from IB minus PKB counts; not a true task lifecycle and must be replaced by backend task projection.
- Runtime render, mobile clipping, accessibility, deployed assets and actual performance are UNKNOWN until safe visual QA.

## 13. Readiness and acceptance gates

| Gate | Required evidence | Current disposition |
|---|---|---|
| UX structure | L00 accepts sitemap, page inventory and role/navigation proposal | PENDING REVIEW |
| Role/action policy | S02 + Owner signed matrix and scope rules | BLOCKED / TBD |
| Business form contract | S04 D01–D08 plus all relevant timing/field parameters decided | PARTIAL; parameters TBD |
| Backend integration | S03 schemas/API/error/idempotency/read-back/audit contract | PENDING S03 WC03 |
| Visual anonymous entry | Safe anonymous browser evidence, SS-01..03 | BLOCKED / NOT VERIFIED |
| Authenticated role screens | Isolated synthetic staging + separate written authorization | NOT AUTHORIZED / NOT RUN |
| Functional persistence | S06 test prerequisites, synthetic fixtures, independent read-back | NOT AUTHORIZED / NOT RUN |
| Client demo | Deployment provenance + backend allowlist + role/security + visual + functional acceptance | NOT CERTIFIED |

**Current disposition:** blueprint is a documentation proposal ready for L00 review. It is not an implementation specification until role/action policy, business parameters and backend contracts are frozen. It is not evidence of a working or client-ready runtime.

## 14. Source and staff references

1. Main source `index.html`, exact commit `1afec92eca0878a9a9cc16353babbc360757c4f3`, blob `49af50a2b2981d5a6c4b3c56d2f6ac8e91bf7265`.
2. Petugas source `petugas/index.html`, same commit, blob `898fb584aa9de167415293d6597e9f37c8e38980`.
3. S05 WC02 source/page/component/viewport inventory, Issue #38 comment `7768852290`.
4. S02 WC03 auth blueprint, Issue #38 comment `7770268101`; source-level and proposed authorization contract.
5. S04 WC03 business rules blueprint, Issue #38 comment `7770412466`; D01–D08 and TBD parameters.
6. S06 WC03 master QA blueprint, Issue #38 comment `7770449903`; 29 test IDs and runtime gates.
7. S01 WC03 architecture blueprint, Issue #38 comment `7772033320`; target architecture, deployment provenance and route map.
8. L00 WC03 dispatch, Issue #38 comment `7771443034`.
9. Owner approval D01–D08, Issue #38 comment `7768546915`.

## 15. READ-ONLY attestation

This work was limited to reading GitHub source and staff documentation and preparing this UX blueprint. No login, registration, form submission, operational search, database/API query, RPC/Edge Function invocation, data mutation, code change, existing branch change, Auth change, SQL/migration, secret/configuration change, merge, or deployment was performed. No client or Production data was accessed. Runtime visual verification remains NOT VERIFIED / BLOCKED.
