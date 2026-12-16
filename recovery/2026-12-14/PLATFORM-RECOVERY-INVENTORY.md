# KIBAR Lite Platform Recovery Inventory — 2026-12-14

Scope: read-only inventory from the connected GitHub, Netlify, and Supabase integrations. No production settings or data were changed by this inventory.

## GitHub

- Repository: unto22unti29-sketch/kibar-lite
- Recovery branch: fix/restore-auth-fk-and-clean-dump
- Pull request: #31 (Draft, open; not merged)
- Project Control Center: PR #32 (Draft, open; not merged)
- Backup and isolated restore workflows are stored under .github/workflows/.
- Required GitHub Actions secrets were checked by workflow run 49320024271. The workflow reported presence only; no secret values were printed:
  - KIBAR_DATABASE_URL: CONFIGURED
  - KIBAR_BACKUP_PASSPHRASE: CONFIGURED
  - KIBAR_SUPABASE_SERVICE_ROLE_KEY: CONFIGURED
  - TELEGRAM_BOT_TOKEN: CONFIGURED
  - TELEGRAM_CHAT_ID: CONFIGURED
- GitHub's secret values are not exportable through the connected read interface. Preserve/recreate them securely in the destination repository; never put values in this repository.
- SUPABASE_ACCESS_TOKEN: NOT_CONFIGURED (required for the Supabase Management API Auth-config export workflow).
- NETLIFY_AUTH_TOKEN: NOT_CONFIGURED (required for the Netlify site/build/environment configuration export workflow).

## Supabase

- Project: kibar-lite
- Project ref: ulrkpktdtchsrcdoevum
- Region: ap-southeast-1
- Status at inspection: ACTIVE_HEALTHY
- PostgreSQL: 17.12
- Migration history visible through connected tool: 16 entries
- Public tables inspected: 10; RLS enabled on each table returned by the tool.
- Active Edge Functions: 4.
- Each deployed Edge Function source was retrieved and compared byte-for-byte with its repository source:
  - admin-delete-staff — version 1 — exact match
  - admin-update-account — version 3 — exact match
  - register-staff — version 1 — exact match
  - superadmin-create-account — version 3 — exact match
- The deployed Edge Function source hashes and verify_jwt metadata are available in the connected Supabase inspection; no secret values are included here.
- Auth inventory backup contains 13 user records, encrypted as a GitHub Actions artifact.
- Storage inventory returned 0 buckets and 0 objects during this run.
- Supabase Auth service configuration (providers, redirect URLs, SMTP, password policy, MFA, rate limits) was not exposed by the connected Supabase project tools. It is NOT claimed to be backed up.
- Supabase Edge Function secret values are not retrievable via the connected tools. Their environment-variable names referenced by code are documented in workflow/source; destination secrets must be recreated from the owner's secure vault.

## Netlify

- Site: kibar-lite
- Site ID: ddc11694-9cfc-4a71-9379-726fbe610e79
- Team ID: 6b135ab73086e4ebb43674ed
- Team plan returned: Free
- Production site alias: https://kibar-lite.netlify.app
- Production deployment inspected: 6b15f003d2a2bd24cb2169d3, state READY, branch main, commit 71fa41b9f6e135d7cb535390258f05e0df3d0efb
- Latest inspected PR #31 preview: https://deploy-preview-31--kibar-lite.netlify.app/ (READY)
- Netlify project environment-variable listing returned an empty array through the connected project API; this does not prove that every scope/context is empty.
- Netlify build command, base directory, publish directory, domain/DNS, deploy contexts, and complete environment-variable scopes were not exposed by the connected Netlify project API.
- Netlify Agent Runner inspection could not start because the connected account reported that the team plan/AI credits do not permit Agent Runner use.
- No netlify.toml or netlify.json file was present in the inspected recovery branch tree.
- An encrypted API-export workflow was added at .github/workflows/kibar-platform-config-backup.yml. It is actionlint-clean, but both API-token secrets above are currently absent, so the two export jobs will skip until the owner configures those tokens.
- Netlify configuration backup is therefore PARTIAL, not complete.

## Restore rehearsal evidence

- GitHub Actions run 49317200319 completed successfully.
- PostgreSQL dump restored into disposable PostgreSQL 17, not production.
- Restore validation reported: 10 tables, 4 schemas, 13 validated foreign keys.
- Auth inventory validation: 13 records.
- Storage inventory validation: 0 buckets, 0 objects.
- Decrypted temporary files were removed by the workflow cleanup step.
- This rehearsal proves the tested SQL/Auth/Storage metadata path only. It does not prove restoration of Supabase Auth service configuration, provider credentials, Edge Function secrets, Netlify settings, DNS, or a full production cutover.

## Outstanding items — do not mark complete

1. Export and record Supabase Auth service configuration through an authorized project-owner route.
2. Inventory and securely escrow Supabase Edge Function secrets; recreate them in a destination project without placing values in Git.
3. Export Netlify site/build settings, domains/DNS, deploy contexts, and scoped environment variable metadata through an authorized Netlify API/UI route.
4. Perform an end-to-end restore in a separate destination Supabase project and separate hosting site, then test sign-in, roles, Edge Functions, Storage, redirects, and application smoke tests.
5. Keep PR #31 and PR #32 unmerged until owner approval.

Never commit secret values, access tokens, service-role keys, database URLs, GPG passphrases, or personal Auth records in plaintext.
