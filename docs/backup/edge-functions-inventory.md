# KIBAR Lite backup inventory — Edge Functions

Snapshot source captured from the deployed Supabase project on 2026-12-14.
Project ref: `ulrkpktdtchsrcdoevum`.

| Function | Deployed version | Status | JWT verification | Source SHA-256 |
|---|---:|---|---|---|
| `admin-update-account` | 3 | ACTIVE | enabled | `1357a8c72a0a20ec3588db8b65f85987ea2e89bff19ae6beeca4624c3697bef8` |
| `superadmin-create-account` | 3 | ACTIVE | enabled | `75b7ecc204557fd6d25d319e6ea46320c074de8702a1d9b678ffef613e4a50bf` |
| `admin-delete-staff` | 1 | ACTIVE | enabled | `483b606aa3e25e665871c9a76642f2e12a23a0f5b4d0454d34a45d065b906678` |
| `register-staff` | 1 | ACTIVE | disabled (function performs its own origin and input checks) | `213d4e8b967d68e6ecfab4615b41f65607762b8437596b1d4b79be398983c7d3` |

Each deployed `index.ts` source is snapshotted under `supabase/functions/<function>/index.ts`.
This is a source-code snapshot only. It does not export deployed secrets, environment variables,
runtime configuration, logs, or user data. It is not a deployment operation.

## Remaining backup coverage

- Auth: live project has 13 `auth.users` rows; the PostgreSQL rehearsal currently substitutes
  local placeholder UUIDs and therefore is not an Auth-account recovery.
- Storage: metadata tables currently report 0 rows in `storage.buckets` and `storage.objects`.
  This does not prove there are no external object bytes or provider-side configuration.
- Edge Function secrets and project secrets: not exported.
- Netlify site settings, environment variables, domain, and deploy configuration: not exported.
- Supabase Auth provider settings, SMTP, redirect URLs, and other Auth configuration: not exported.

Do not commit credentials, API keys, passwords, service-role keys, or user tokens into this repository.
