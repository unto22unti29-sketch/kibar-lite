# KIBAR Lite v8 — read-only function and trigger security review

Date: 2026-12-16
Target inspected: production Supabase `ulrkpktdtchsrcdoevum`
Branch for documentation: `demo/v8-staging-reconciliation`

## Scope

Read-only catalog inspection of function definitions, function EXECUTE privileges, RLS policy expressions, and trigger declarations. No operational table rows were queried, no Auth users were read, and no SQL changes were applied.

## Confirmed function patterns

The following SECURITY DEFINER functions were retrieved from PostgreSQL catalogs:

- `public.kibar_create_animal_ib(jsonb, uuid)`: checks `auth.uid()`, approved profile, and staff role; creates/reuses animal identity and inserts an insemination.
- QA workflow:
  - `kibar_qa_create_ib`
  - `kibar_qa_create_ib_v2`
  - `kibar_qa_create_pkb`
  - `kibar_qa_create_birth`
  - `kibar_qa_confirm_birth`
  - `kibar_qa_list_animals`, `kibar_qa_list_ib`, `kibar_qa_list_pkb`, `kibar_qa_list_birth`
- `private.kibar_is_admin()` and `private.kibar_is_staff()`: SECURITY DEFINER helpers querying approved `profiles`.
- `private.kibar_audit_reproduction_changes()`: trigger function setting audit metadata and inserting into `kibar_audit_logs`.
- `public.kibar_handle_new_user()`: auth.users insert trigger function.

The inspected privilege query reported EXECUTE denied to `anon` for all 18 catalogued functions; 14 were executable by `authenticated`. This does not replace a complete ACL/ownership review.

## Critical staging auth design decision

Production `public.kibar_handle_new_user()` reads `requested_role` from `auth.users.raw_user_meta_data`, casts it to `kibar_role`, and sets `PETUGAS` accounts to APPROVED automatically. Supabase user metadata is user-editable and must never be used as an authorization source.

Therefore, staging must NOT copy this trigger implementation as-is. A user registering with a self-supplied `requested_role=PETUGAS` could be automatically approved. Staging should instead:
1. Keep public self-registration disabled for the client demo, or force all self-created accounts to a non-privileged pending state.
2. Provision SUPERADMIN, ADMIN, and PETUGAS test accounts through a trusted server-side/admin path only.
3. Store role and approval in the protected `profiles` table and/or trusted app metadata; never trust `raw_user_meta_data` for privileges.
4. Keep PETERNAK disabled in the demo scope.

## Trigger inventory

- `auth.users`: AFTER INSERT `kibar_on_auth_user_created` -> `kibar_handle_new_user()`
- `public.birth_records`: BEFORE UPDATE `audit_birth_reproduction_changes` -> `private.kibar_audit_reproduction_changes()`
- `public.pkb_records`: BEFORE UPDATE `audit_pkb_reproduction_changes` -> `private.kibar_audit_reproduction_changes()`

## RLS and RPC considerations

- All 15 public tables had RLS enabled in the catalog inventory; none had FORCE ROW LEVEL SECURITY.
- 26 policies were found. They encode approved-role checks and creator/owner scoping in several tables.
- SECURITY DEFINER functions bypass ordinary RLS behavior under their owner privileges. Each callable RPC must be tested for authenticated role, approval status, record ownership, and cross-user denial.
- Function definitions retrieved for QA RPCs explicitly check `auth.uid()`, approved staff roles, and creator ownership for many operations. This is promising, but not sufficient to approve the full RPC surface.
- Several legacy production policies include PETERNAK paths. The demo must keep that role unavailable without accidentally broadening staff access.

## Safe implementation plan for staging

1. Reconstruct the schema and RPCs from tracked migrations plus reviewed catalog definitions.
2. Replace the production auth trigger with a safer staging-specific provisioning model.
3. Apply migrations only to `lziabmwnnpfzzleiujdz` after review.
4. Create three synthetic test accounts through a trusted server-side mechanism. Never put service-role/secret keys in frontend or Vercel client-exposed variables.
5. Test RLS and RPC behavior with each role, including negative tests for unauthenticated, pending, wrong-owner, and cross-user access.
6. Verify end-to-end IB → PKB → Kelahiran and refresh persistence before sharing the Vercel URL.

## Explicit non-actions

- No production data rows were selected or changed.
- No production or staging migrations were applied.
- No Auth users were created, edited, or deleted.
- No secret or service-role key was retrieved or exposed.
- No deployment was created.
- `main`, approved Beta PR #6, and Sambel Kentir remain untouched.
