# KIBAR Lite — production schema catalog (read-only metadata)

Date: 2026-12-16
Target: production Supabase project `ulrkpktdtchsrcdoevum`
Purpose: reconstruct a clean, isolated staging install chain without copying operational data.

## Scope and safety

This inspection queried PostgreSQL catalogs and metadata views only: relation/column definitions, constraints, indexes, RLS flags, policies, enum labels, trigger declarations, function attributes, and function EXECUTE privileges. It did not select rows from operational tables, read Auth users, read Storage objects, or modify the database. No SQL was applied.

## Catalog inventory

| Object | Count |
|---|---:|
| Public tables | 15 |
| Public table columns | 143 |
| Public constraints | 61 |
| Public policies | 26 |
| Public indexes | 39 |
| Public/private functions | 18 |
| Public tables with RLS enabled | 15 / 15 |
| Public tables with FORCE ROW LEVEL SECURITY | 0 / 15 |

Tables:
- `animals`
- `birth_records`
- `inseminations`
- `kibar_audit_logs`
- `kibar_qa_animal_parentage`
- `kibar_qa_animals`
- `kibar_qa_birth_records`
- `kibar_qa_ib_records`
- `kibar_qa_pkb_records`
- `kibar_registration_attempts`
- `kibar_repair_queue`
- `kibar_spam_items`
- `kibar_villages`
- `pkb_records`
- `profiles`

Enums:
- `kibar_approval_status`: PENDING, APPROVED, REJECTED
- `kibar_pkb_status`: POSITIF, NEGATIF
- `kibar_role`: ADMIN, PETUGAS, PETERNAK, SUPERADMIN

## Security observations requiring review

1. All 15 public tables have RLS enabled, but none has FORCE ROW LEVEL SECURITY. This is not automatically a vulnerability; table-owner and SECURITY DEFINER bypass behavior still needs explicit review.
2. All 18 catalogued public/private functions are SECURITY DEFINER. All have EXECUTE denied to `anon` in the inspected privilege check. Fourteen are executable by `authenticated`; their function bodies, role checks, ownership, fixed search_path, and grants must be reviewed individually before recreating them in staging.
3. Public SECURITY DEFINER functions include animal creation, spam operations, and QA RPCs. The current catalog reports fixed search_path settings, but that alone does not prove safe authorization logic.
4. The `profiles` role model includes PETERNAK in its enum. The client demo scope remains SUPERADMIN, ADMIN, and PETUGAS only; public signup must not be able to self-assign privileged roles.
5. Existing policies show role- and owner-scoped access patterns. These definitions must be reproduced and tested with synthetic identities; they must not be replaced with generic authenticated-only policies.

## Staging state at inspection

The isolated Supabase project `lziabmwnnpfzzleiujdz` is ACTIVE_HEALTHY, but its public schema contains zero tables and its migration history is empty. Its publishable key exists and is active. No environment variables are configured on the existing Vercel QA project `kibar-lite-genealogy-qa`.

The current demo branch's `index.html` still contains a hard-coded production Supabase URL and publishable key at approximately line 580. The current preview fetch guard deliberately blocks database traffic on Vercel/Netlify preview hosts. Therefore it is unsafe to use this branch as a transactional client demo until the configuration is replaced with staging-only values and the preview guard is redesigned and tested.

## What this catalog does not provide

Catalog metadata is not a complete migration source. It does not yet include the complete function bodies, trigger function bodies, every role/grant detail, auth trigger dependencies, extension setup, storage policies, Edge Function code/secrets, or migration ordering. It cannot be used as a substitute for reviewed SQL by itself.

## Next safe work

1. Retrieve complete function definitions and auth-trigger definitions through read-only catalog inspection.
2. Reconcile table DDL, defaults, constraints, indexes, policies, grants, triggers, and extensions against the tracked migration files.
3. Build a new deterministic, reviewed staging-only baseline migration chain; do not mark historical production migration versions as applied without executing equivalent reviewed SQL.
4. Run install and RLS tests on an isolated disposable database/staging project before adding synthetic Auth accounts.
5. Replace the hard-coded production client configuration with a build-time staging configuration and fail closed when missing.
6. Deploy only after staging schema and Auth are ready; test login, IB, PKB, birth, search, edit, and persistence after refresh.

## Explicit non-actions

- No production table rows were read, copied, or modified.
- No production migration was applied or history edited.
- No staging migration or data insert was run.
- No service-role/secret key was retrieved or exposed.
- No deployment was created.
- Approved Beta PR #6, `main`, and Sambel Kentir were not changed.
