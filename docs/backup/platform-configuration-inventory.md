# KIBAR Lite platform configuration inventory

Inspection date: 2026-12-14
Repository: `unto22unti29-sketch/kibar-lite`
Supabase project: `kibar-lite` (`ulrkpktdtchsrcdoevum`)
Netlify site: `kibar-lite` (`ddc11694-9cfc-4a71-9379-726fbe610e79`)

This document records non-secret configuration evidence only. Secret values are intentionally never retrieved or committed.

## Supabase project

- Project status at inspection: ACTIVE_HEALTHY
- Region: ap-southeast-1
- PostgreSQL engine: 17 (reported version 17.12.0.002)
- Project endpoint: `https://ulrkpktdtchsrcdoevum.supabase.co`
- Migrations visible in Supabase migration history: 16 (listed below).
- Edge Functions: four active functions (details below).
- Storage: zero buckets and zero object metadata rows at inspection. The Storage schema tables were present but empty.

### Migration history observed

- 20261205032119 — kibar_auth_profiles_and_reproduction_schema
- 20261205032134 — tighten_kibar_auth_function_permissions
- 20261205032215 — move_admin_guard_to_private_schema
- 20261205032615 — add_superadmin_role
- 20261205033640 — fix_kibar_auth_profile_default_role
- 20261205034145 — grant_superadmin_admin_scope
- 20261205035233 — support_kibar_whatsapp_alias_profiles
- 20261207005939 — kibar_role_operational_data_access
- 20261207010010 — kibar_staff_farmer_directory_access
- 20261207010023 — kibar_safe_staff_farmer_directory_access
- 20261207010039 — fix_kibar_staff_read_all_operational_records
- 20261207075626 — create_kibar_villages_reference
- 20261207095514 — add_petugas_work_district
- 20261207100737 — auto_approve_petugas_signup
- 20261207111447 — kibar_staff_spam_recovery
- 20261207111457 — schedule_kibar_spam_purge

### Edge Functions observed

| Function | Version | State | JWT verification |
|---|---:|---|---|
| admin-update-account | 3 | ACTIVE | enabled |
| superadmin-create-account | 3 | ACTIVE | enabled |
| admin-delete-staff | 1 | ACTIVE | enabled |
| register-staff | 1 | ACTIVE | disabled |

Source snapshots and SHA-256 fingerprints are recorded in `docs/backup/edge-functions-inventory.md`. These are source snapshots only; runtime secrets and dashboard configuration are not included.

## Supabase Auth

The Auth inventory workflow exports selected user identity/profile metadata to an encrypted artifact. It does not include password hashes, credentials, sessions, refresh tokens, MFA secrets, provider configuration, SMTP settings, or Auth redirect/runtime configuration. It is not a turnkey Auth restore.

## Supabase Storage

At inspection:
- `storage.buckets`: 0 rows
- `storage.objects`: 0 rows
- No Storage object bytes were present in the metadata inventory.

The Storage workflow creates an encrypted inventory of bucket/object metadata. Since the observed bucket and object counts are zero, there are currently no object bytes to copy. If buckets or objects are added later, this metadata workflow alone is insufficient: a separate object-byte export/import path must be implemented and rehearsed.

## Netlify

- Site: `kibar-lite`
- Site ID: `ddc11694-9cfc-4a71-9379-726fbe610e79`
- Team ID: `6b135ab73086e4ebb43674ed`
- Plan reported: `nf_team_dev`
- Primary URL reported: `http://kibar-lite.netlify.app`
- Main branch URL reported: `http://main--kibar-lite.netlify.app`
- Current published deploy ID at inspection: `6b15f003d2a2bd24cb2169d3`, state `ready`
- Site-level environment variable listing: empty.
- Team-level environment variable listing: empty.
- Visitor access controls: password not required; SSO not required.

This connector view does not provide the complete build settings, repository linkage details, custom domain/DNS state, deploy contexts, all deploy history, or a full secret/config export. Those remain unverified and must be captured from Netlify UI/API with appropriate access before a production migration.

## GitHub Actions secrets (names only)

The repository settings screenshot showed these names:
- `KIBAR_BACKUP_PASSPHRASE`
- `KIBAR_DATABASE_URL`
- `KIBAR_SUPABASE_SERVICE_ROLE_KEY`
- `TELEGRAM_BOT_TOKEN`
- `TELEGRAM_CHAT_ID`

Secret values are intentionally not read, logged, copied, or stored in this repository. Presence in the screenshot does not establish that values are correct or that all required scopes/rotations are current.

## Restore rehearsal boundaries

The PostgreSQL rehearsal restores the `public` and `private` database schemas/data into a disposable local PostgreSQL instance. Auth references are represented by placeholder UUIDs for FK validation; real Auth accounts and credentials are not restored. Storage object bytes, Supabase project settings, Auth provider settings, Edge Function secrets, and Netlify configuration are not restored by that rehearsal.

No production migrations, restore operations, Auth writes, Storage writes, or Netlify configuration changes were performed during this inspection.
