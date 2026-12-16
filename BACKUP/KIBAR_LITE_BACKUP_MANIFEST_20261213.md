# KIBAR Lite Backup Manifest — Updated Capture

## Frozen application version
- Selected deploy URL: https://6b1938029eb9b85ddb5db194--kibar-lite.netlify.app/
- Netlify deploy ID: 6b1938029eb9b85ddb5db194
- Build time: 2026-12-09 18:14 WIB
- Git repository: unto22unti29-sketch/kibar-lite
- Source commit: c0aac700096b56222dc6aaeacdfd38d7fa4678df
- Source branch: feature/reproduction-automation-rules
- Pull request: #6
- Backup branch: backup/kibar-beta-pr6-20261213

## Platform identity — KIBAR only
- Supabase project ref: ulrkpktdtchsrcdoevum
- Supabase region: ap-southeast-1
- PostgreSQL: 17.12
- Netlify site: kibar-lite
- Netlify site ID: ddc11694-9cfc-4a71-9379-726fbe610e79
- Netlify team ID: 6b135ab73086e4ebb43674ed

## PostgreSQL artifact — downloaded and locally verified
- GitHub Actions workflow: KIBAR Lite PostgreSQL Dump
- Successful run: #8; run ID 49062040306
- Branch: fix/kibar-backup-role-dump
- Artifact ID: 16654103661
- Artifact name: kibar-lite-postgres-dump
- Downloaded copy in this ChatGPT working session: kibar-lite-postgres-dump-run8.zip
- ZIP size: 27,979 bytes
- SHA-256: 18f6db4191fcff550ed8de9d134b846df03770e8a809ecad48553e1a84904c98
- ZIP contents: encrypted payload kibar-postgres-dump.tar.gz.gpg and its SHA-256 sidecar.
- GitHub artifact expiry: 2026-12-20T03:33:17Z
- Important scope: workflow exports schema public and its data only. This is not a full PostgreSQL cluster/roles/auth/storage backup.
- Keep the encryption passphrase outside chat and outside Git.

## Auth and Storage — read-only audit
- auth.users count: 13. User metadata CSV export was performed by the user and is not stored in this repository.
- storage.buckets count: 0
- storage.objects count: 0
- Storage archive not applicable based on the latest audit; recheck before final restore rehearsal.

## Edge Functions
Four active deployed functions rechecked:
- admin-delete-staff (ACTIVE, v1)
- admin-update-account (ACTIVE, v3)
- superadmin-create-account (ACTIVE, v3)
- register-staff (ACTIVE, v1)
Their deployed source SHA-256 values match the source files captured in the backup branch.

## Netlify configuration inventory — partial read-only capture
- Site-level environment variable query: empty list.
- Team-level environment variable query: empty list.
- Site record confirms site name kibar-lite, team ID above, current deploy state ready, primary URL kibar-lite.netlify.app.
- This does NOT prove there are no secrets in other scopes or external services.
- Build settings, deploy contexts, redirects/headers, domains/DNS, deploy hooks, and function configuration still require a complete settings capture.

## Database drift and scheduler audit
At initial capture, 16 migrations were applied, latest:
20261207111457 schedule_kibar_spam_purge

Three migrations in selected source were absent from live migration history:
- 20261208120000_kibar_reproduction_automation.sql
- 20261208143000_superadmin_animal_permanent_delete.sql
- 20261208170500_kibar_reproduction_automation_v11.sql

Do not apply automatically. Reconcile schema drift before any restore/migration.
Previously observed counts: inseminations 77; pkb_records 7; birth_records 1; kibar_villages 328; kibar_audit_logs 8; kibar_registration_attempts 17; kibar_spam_items 12; cron.job 1.
Existing cron job: kibar-spam-purge-daily at 15 17 * * * UTC (00:15 WIB). No kibar-reproduction-automation-daily job was found at initial capture.

## Remaining work — full backup not complete
- Verify and securely retain the user's Auth CSV export, including protecting PII.
- Capture Auth providers/settings and any custom auth configuration.
- Inventory Edge Function secret NAMES and configuration without exposing secret values; securely document secret recovery.
- Complete Netlify build/deploy/domain/redirect configuration inventory.
- Create and verify a source ZIP.
- Store the encrypted PostgreSQL artifact and its passphrase in an external approved secure location; GitHub artifact expires 2026-12-20.
- Restore guide, schema-drift reconciliation, and isolated restore rehearsal.

## Safety
- No production migration or data mutation was performed during this capture.
- No restore, merge to main, or hosting/domain change was performed.
- Never put secret values, passwords, tokens, password hashes, or Auth PII into Git.
- Keep KIBAR Lite separate from Sambel Kentir.

Status: PARTIAL — encrypted public-schema/data artifact downloaded and hash-verified; Auth metadata export reported by user; Storage currently empty; configuration capture and isolated restore rehearsal outstanding.
