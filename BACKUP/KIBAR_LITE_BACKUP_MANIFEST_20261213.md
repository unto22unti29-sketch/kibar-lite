# KIBAR Lite Backup Manifest — Updated Capture

## Frozen application version
- Selected deploy URL: https://6b1938029eb9b85ddb5db194--kibar-lite.netlify.app/
- Netlify deploy ID: 6b1938029eb9b85ddb5db194
- Build time: 2026-12-09 18:14 WIB
- Deploy status at selection: READY
- Git repository: unto22unti29-sketch/kibar-lite
- Source commit: c0aac700096b56222dc6aaeacdfd38d7fa4678df
- Source branch: feature/reproduction-automation-rules
- Pull request: #6
- Backup branch: backup/kibar-beta-pr6-20261213

## Platform identity — KIBAR only
- Supabase project: kibar-lite
- Supabase project ref: ulrkpktdtchsrcdoevum
- Supabase region: ap-southeast-1
- Supabase PostgreSQL: 17.12
- Netlify site: kibar-lite
- Netlify site ID: ddc11694-9cfc-4a71-9379-726fbe610e79
- Netlify team ID: 6b135ab73086e4ebb43674ed

## PostgreSQL backup — verified workflow artifact
- GitHub Actions workflow: KIBAR Lite PostgreSQL Dump
- Successful run: #8
- Run ID: 49062040306
- Branch: fix/kibar-backup-role-dump
- Artifact: kibar-lite-postgres-dump
- Artifact ID: 16654103661
- Artifact size: 27,979 bytes
- Artifact created: 2026-12-13T03:33:18Z
- Artifact expiry: 2026-12-20T03:33:17Z (download and store externally before expiry)
- GitHub artifact digest: sha256:18f6db4191fcff550ed8de9d134b846df03770e8a809ecad48553e1a84904c98
- Workflow steps verified successful: connection validation, public schema/data pg_dump, AES-256 encryption, SHA-256 checksum, artifact upload.
- Scope limitation: this workflow dumps ONLY schema public and its data. It is not a full PostgreSQL cluster/roles/auth/storage backup. Do not describe it as a full database dump.

## Captured Edge Function source
The deployed source of these four active functions was retrieved and copied into this backup branch:
- supabase/functions/admin-update-account/index.ts
- supabase/functions/admin-delete-staff/index.ts
- supabase/functions/register-staff/index.ts
- supabase/functions/superadmin-create-account/index.ts

Source SHA-256 values returned by Supabase:
- admin-update-account: 1357a8c72a0a20ec3588db8b65f85987ea2e89bff19ae6beeca4624c3697bef8
- admin-delete-staff: 483b606aa3e25e665871c9a76642f2e12a23a0f5b4d0454d34a45d065b906678
- register-staff: 213d4e8b967d68e6ecfab4615b41f65607762b8437596b1d4b79be398983c7d3
- superadmin-create-account: 75b7ecc204557fd6d25d319e6ea46320c074de8702a1d9b678ffef613e4a50bf

Live Edge Function inventory rechecked 2026-12-13:
- admin-delete-staff (ACTIVE, version 1)
- admin-update-account (ACTIVE, version 3)
- superadmin-create-account (ACTIVE, version 3)
- register-staff (ACTIVE, version 1)
All four deployed source hashes match the captured source hashes above.

## Auth and Storage inventory — read-only audit
- auth.users count: 13 (user export NOT YET captured)
- storage.buckets count: 0
- storage.objects count: 0
- Storage archive: no bucket/object payload found at audit time; recheck immediately before final archive.
- Auth user export: outstanding. Export user records securely; do not place password hashes, tokens, or PII in plaintext repository files.

## Database audit — not a database backup
At initial capture, Supabase reported 16 applied migrations, latest:
20261207111457 schedule_kibar_spam_purge

Three migrations present in the selected application source commit are NOT present in the live migration history:
- 20261208120000_kibar_reproduction_automation.sql
- 20261208143000_superadmin_animal_permanent_delete.sql
- 20261208170500_kibar_reproduction_automation_v11.sql

Do not apply these migrations automatically. Schema drift/partial feature state must be reconciled separately before any restore or migration.

Previously observed live data counts (audit snapshot, not exported records):
- inseminations: 77
- pkb_records: 7
- birth_records: 1
- kibar_villages: 328
- kibar_audit_logs: 8
- kibar_registration_attempts: 17
- kibar_spam_items: 12
- cron.job: 1

Existing cron job observed: kibar-spam-purge-daily at 15 17 * * * UTC (00:15 WIB). No kibar-reproduction-automation-daily job was found during the audit.

## Outstanding items — full backup is NOT complete yet
- Supabase Auth user export and Auth provider/configuration inventory.
- Supabase Storage final recheck and archive if any buckets/objects appear.
- Supabase Edge Function secrets/configuration inventory and secure recovery method (secret VALUES must never enter Git).
- Database role/grant inventory and additional schemas/extensions/configuration coverage beyond public.
- Netlify build settings, redirects, domain and deployment configuration capture.
- Netlify environment variable inventory: site-level query returned an empty list; this must be independently verified and does not prove no secrets/config exist elsewhere.
- Build/source archive ZIP: not yet created and independently verified.
- Artifact copy outside GitHub Actions retention (expires 2026-12-20).
- Restore guide and isolated restore rehearsal: not completed.

## Safety and recovery rules
- This branch is a code-side backup workspace, not a full-system backup.
- No production migration, data modification, restore, merge to main, or hosting/domain change was performed by this capture.
- Do not include secret values in source control or plaintext archives. Store secrets only in an approved encrypted vault/export and record retrieval instructions.
- Before a new-host restore, reconcile database migrations and test with isolated resources, not the live project.
- Keep KIBAR Lite separate from Sambel Kentir.

Status: PARTIAL — PostgreSQL public schema/data artifact and Edge Function source verified; Auth, configuration, and restore rehearsal remain outstanding.
