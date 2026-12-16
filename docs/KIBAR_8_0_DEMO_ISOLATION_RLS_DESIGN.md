# KIBAR Lite 8.0 — Demo Isolation & RLS Investigation

Inspection date: 2026-12-16  
Status: DESIGN ONLY — NOT APPROVED FOR DATABASE APPLICATION  
Repository: unto22unti29-sketch/kibar-lite  
Branch: feature/kibar-8.0-integration  
Protected PR: #6 / production Supabase project

## 1. Safety decision

KIBAR Lite 8.0 must not use operational tables as a client-demo sandbox. The current public schema has no tenant/demo discriminator that isolates demo identities from operational records. An approved ADMIN or SUPERADMIN profile can read broad operational data under existing policies. An approved PETUGAS profile can insert operational IB, PKB, birth and animal records under current policies. Therefore, simply creating a demo account in `profiles` is not safe.

No DDL, migration, policy, grant, account, or data change is authorized or performed by this document.

## 2. Existing QA subsystem — verified facts

The existing Supabase project already contains these QA-only tables:

- `kibar_qa_animals`
- `kibar_qa_ib_records`
- `kibar_qa_pkb_records`
- `kibar_qa_birth_records`
- `kibar_qa_animal_parentage`

Verified database properties:

- RLS is enabled on these tables.
- No RLS policies are currently defined for the `kibar_qa_*` tables.
- Table ACLs grant table access to `postgres` and `service_role`; no direct table grants to `authenticated` or `anon` were observed.
- Authenticated users have EXECUTE on existing SECURITY DEFINER RPCs including `kibar_qa_create_pkb`, `kibar_qa_create_birth`, `kibar_qa_confirm_birth`, `kibar_qa_list_pkb`, and `kibar_qa_list_birth`; anonymous users do not.
- Inspected RPC bodies require `auth.uid()`, an APPROVED profile with role SUPERADMIN, ADMIN, or PETUGAS, and enforce creator ownership for PETUGAS on QA parent records.
- QA birth confirmation creates QA calf identity and parentage only in QA tables.
- The QA RPCs are a controlled engineering/acceptance-test subsystem, not proof of a production client-demo tenant.

Do not expose direct table grants or add broad RLS policies to these tables. Do not route client demo traffic into them without a separately reviewed product/data-retention decision.

## 3. Recommended client-demo architecture

Preferred approach: add a separately scoped demo data domain in the existing Supabase project, exposed only through narrow SECURITY DEFINER RPCs.

Proposed logical objects (names are provisional):

- `private.kibar_demo_memberships`: maps Auth user UUID to a demo tenant, demo role, active flag and expiry. Not exposed through PostgREST.
- `kibar_demo_animals`
- `kibar_demo_ib_records`
- `kibar_demo_pkb_records`
- `kibar_demo_birth_records`
- Optional `kibar_demo_audit_logs`

Design constraints:

1. Demo identity must be resolved from `auth.uid()` using a private membership mapping; never trust a tenant ID or role supplied by browser input.
2. Demo RPCs must verify membership active state, expiry, tenant scope and role on every call.
3. Demo RPCs must read/write only `kibar_demo_*` tables. They must never select, insert, update or delete operational tables.
4. Revoke direct `anon` and `authenticated` table access to demo tables. Expose only explicitly granted RPCs.
5. SECURITY DEFINER functions must pin a safe `search_path`, schema-qualify objects, validate all inputs, enforce ownership/role/tenant checks, and avoid dynamic SQL.
6. Demo roles must not be inserted as ordinary approved operational ADMIN/SUPERADMIN/PETUGAS profiles unless all existing operational policies are redesigned and proven safe. The current role enum does not include DEMO.
7. Demo expiry/revocation must disable RPC access immediately. Seed data must be synthetic and visibly marked as demo.
8. Add cross-tenant negative tests and operational-table non-interference tests before enabling any demo account.
9. Keep QA fixtures separate from client demo data; QA RPCs and demo RPCs must not share tenant or table namespaces.
10. All schema changes require a reviewed migration diff, rollback plan, backup evidence and explicit Project Owner approval before application.

Alternative considered: adding a `tenant_id` column to operational tables and changing every relevant RLS policy. This is a larger and higher-risk migration because existing records, foreign keys, RPCs, scheduler jobs, views and all policies must be tenant-aware. It is not the recommended first implementation for a demo-only environment.

## 4. PKB / Kelahiran RLS investigation

### PKB — verified policy condition

The current INSERT policy `approved_staff_insert_pkb` requires all of the following:

- `created_by = auth.uid()`
- The caller has an APPROVED profile with role ADMIN, SUPERADMIN or PETUGAS.
- The referenced `inseminations` row exists and is visible to the caller under the policy's relationship condition:
  - ADMIN/SUPERADMIN may pass the role branch; or
  - the IB row's `created_by` must equal `auth.uid()`.

This means a PETUGAS cannot insert PKB for an IB created by a different PETUGAS, even if that IB is otherwise known by ID. This is a confirmed policy restriction and a strong candidate for the earlier denial. It is not a reason to weaken the policy without confirming the intended business ownership model.

### Kelahiran — verified policy condition

The manual INSERT policy `approved_staff_insert_births` requires:

- `created_by = auth.uid()`
- An APPROVED profile with role ADMIN, SUPERADMIN or PETUGAS.

The `birth_records.insemination_id` column is NOT NULL. The table also has separate policies for reading/updating automatic birth rows. The exact previous failure statement is not available in the current evidence, so the earlier combined PKB/Kelahiran denial cannot yet be attributed conclusively to Kelahiran RLS.

### Next safe diagnostic

Use an isolated authenticated test identity and synthetic parent IB record in the QA subsystem, then test each RPC/operation separately. Do not attempt writes to `inseminations`, `pkb_records`, or `birth_records` in the operational domain. Capture SQLSTATE, exact operation, role, parent ownership and supplied required columns. Any test-account or QA fixture creation must follow a separate approval and controlled cleanup plan.

## 5. Release gates

- [ ] Project Owner approves the demo-domain design.
- [ ] Migration is reviewed, additive, reversible and does not touch operational rows.
- [ ] Demo accounts cannot read or mutate operational records, including through direct REST/table access.
- [ ] Demo RPCs reject missing, expired, inactive and cross-tenant membership.
- [ ] Demo CRUD and IB → PKB → Kelahiran workflows pass role-based E2E.
- [ ] Scheduler and idempotency are verified independently.
- [ ] QA subsystem remains separate and inaccessible by direct browser table access.
- [ ] Vercel and Netlify previews correspond to the same reviewed commit.
- [ ] PR #40 remains unmerged until all release gates are passed and separately approved.

## 6. Explicit non-actions

No Supabase migration or SQL write was run. No RLS policy or grant was changed. No Auth user or profile was created. No QA or operational record was inserted, updated or deleted. No Edge Function or scheduler was deployed. PR #6 and `main` remain protected.


## Follow-up design decisions — 2026-12-16

The migration proposal is stored under `docs/`, deliberately outside `supabase/migrations/`, and has not been applied. It proposes a separate `kibar_demo` schema with membership-to-tenant mapping and demo-only animal, IB, PKB and birth tables. Composite tenant-scoped foreign keys prevent an IB/PKB/birth row from referencing a parent row belonging to another tenant. Direct `anon`/`authenticated` table access is revoked; browser access is intended only through narrowly scoped public RPCs that derive tenant and role from `auth.uid()`. The proposal does not yet create those RPCs or demo accounts; these remain required before any activation.

## Refined operational RLS findings

- PKB INSERT requires `created_by = auth.uid()`, an APPROVED staff profile, and a parent IB visible to the policy. For PETUGAS the parent IB must have the same `created_by`; ADMIN/SUPERADMIN take the separate privileged branch.
- PKB SELECT for PETUGAS is limited to rows where `pkb_records.created_by = auth.uid()`. The PKB form's search query relies on RLS for this restriction; it does not client-side widen the scope.
- Manual Kelahiran INSERT checks `created_by = auth.uid()` and an APPROVED staff role. It does not independently assert parent-IB creator ownership in its INSERT policy; the current Kelahiran search code filters PETUGAS IB results to `created_by = me.id`, and the parent FK enforces existence, not authorization. This is a defense-in-depth gap: a direct API caller who obtains another IB UUID could attempt a birth insert for that IB. Do not exploit or test against live data; before client release, the Kelahiran INSERT policy/RPC should enforce parent-IB ownership as part of a separately approved security migration.
- `birth_records.insemination_id` is UNIQUE, so the schema permits at most one birth row per IB. The UI must handle duplicate attempts as a clear validation state, not imply success.
- IB and PKB manual payloads set `created_by` to the signed-in profile. Kelahiran does likewise. These checks validate payload shape only, not live database success.

## Additional release blocker

The Kelahiran INSERT policy's missing parent-IB ownership condition is now a confirmed policy design gap for PETUGAS. The front-end search filter alone is not a security boundary. The fix must be reviewed and tested using the isolated demo domain or a disposable isolated fixture before any operational policy is changed.
