# KIBAR Lite Auth backup scope and prerequisites

## Workflow

`.github/workflows/kibar-auth-inventory-backup.yml`

The workflow exports a paginated inventory through the Supabase Auth Admin API, encrypts it with AES-256 via GPG, verifies the checksum and decrypts/parses the JSON in the ephemeral runner, then uploads only the encrypted artifact (7-day retention).

## Required GitHub Actions secrets

- `KIBAR_SUPABASE_SERVICE_ROLE_KEY`: project service-role/secret key, used only in the ephemeral GitHub Actions runner to call the Auth Admin API.
- `KIBAR_BACKUP_PASSPHRASE`: encryption passphrase shared with the PostgreSQL backup workflow.

The project URL is a non-secret project endpoint and is set in the workflow.

Never paste either secret into chat, source code, workflow logs, or committed files. Configure them only in the repository's protected Actions secrets store.

## Exported fields

User ID, email, phone, creation/update/confirmation timestamps, last sign-in timestamp, ban expiry, anonymous-user flag, app metadata, and user metadata.

The workflow does not print user PII in logs. The JSON is encrypted before artifact upload.

## Explicit exclusions and recovery limitations

This is an Auth account inventory, not a turnkey Auth backup or restore. It does not include password hashes, passwords, access/refresh tokens, MFA secrets, sessions, provider configuration, SMTP settings, redirect URL configuration, or other Auth runtime settings. Recreated users may need password resets and new sessions. Do not claim preserved password login or session continuity from this artifact.

No Auth data is changed by this workflow. Restore functionality is intentionally not implemented until a separate isolated rehearsal and a supported import strategy are designed and verified.

## Current execution result

The workflow failed safely because the GitHub Actions secret `KIBAR_SUPABASE_SERVICE_ROLE_KEY` was not configured. It did not export user records or create an artifact. No production data was changed.
