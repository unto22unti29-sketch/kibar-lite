# KIBAR Lite — Auth Follow-up Audit
Date: 2026-12-13
Supabase project: `ulrkpktdtchsrcdoevum`
Repository: `unto22unti29-sketch/kibar-lite`
Branch: `ops/backup-dashboard`
Scope: read-only inspection; no production settings changed.

## Project health
- Supabase project status: `ACTIVE_HEALTHY`
- PostgreSQL: 17.12
- Region: ap-southeast-1

## Auth configuration — evidence available
Dashboard values previously captured from owner screenshots:
- Email provider: enabled
- Phone provider: disabled
- Confirm email: enabled
- Magic links / email OTP: enabled
- Email OTP expiry: 3600 seconds
- Minimum password length: 6
- Password requirements: none selected
- Secure email change: enabled
- Secure password change: disabled
- Require current password for password change: disabled
- Leaked password protection: disabled (dashboard indicates Pro plan and above)
- Signup allowed: enabled
- Manual identity linking: disabled
- Anonymous sign-ins: disabled

## Application compatibility check
Inspected source at commit `c0aac700096b56222dc6aaeacdfd38d7fa4678df`:
- App login uses `signInWithPassword`.
- Staff/admin account login uses normalized WhatsApp + `@kibar.id` synthetic email.
- SUPERADMIN login uses email/password.
- Registration and account creation Edge Functions set `email_confirm: true`.
- Client and `register-staff` validate passwords at minimum 8 characters.
- Phone provider is not used by the inspected login flow.
Conclusion: keep Email provider enabled; Phone provider may remain disabled; Confirm email ON is compatible with the inspected admin-created user flow. Do not alter these settings without a tested migration.

## Current security advisory check
Supabase `get_issues(type=security, severity=info)` returned complete security checks with:
1. `auth_leaked_password_protection` — warning; leaked password protection disabled.
2. Four `SECURITY DEFINER` public functions executable by `anon` and `authenticated`:
   - `kibar_delete_spam_permanently(p_spam_id uuid)`
   - `kibar_move_to_spam(p_entity_type text, p_entity_id uuid)`
   - `kibar_purge_expired_spam()`
   - `kibar_restore_from_spam(p_spam_id uuid)`
3. `kibar_registration_attempts` has RLS enabled with no policies (info).

These database findings are not proof of an Auth provider misconfiguration. They require a separate code/permission review before changing grants or functions.

## What the connected API cannot export
The connected Supabase tools expose project health, SQL, migrations, keys and Edge Functions, but do not expose a read-only Auth configuration export endpoint for:
- Site URL and allowed redirect URLs
- SMTP provider / sender configuration
- Auth email templates
- Auth rate limits
- JWT/session expiry and refresh token settings
- MFA enrollment/verification configuration
- Full provider-specific OAuth settings

Do not claim these settings were audited until the dashboard pages are captured.

## Remaining dashboard capture
Project-specific routes:
- Auth URL Configuration: https://supabase.com/dashboard/project/ulrkpktdtchsrcdoevum/auth/url-configuration
- Auth Email Templates: https://supabase.com/dashboard/project/ulrkpktdtchsrcdoevum/auth/templates
- Auth Rate Limits: https://supabase.com/dashboard/project/ulrkpktdtchsrcdoevum/auth/rate-limits
- Auth Providers: https://supabase.com/dashboard/project/ulrkpktdtchsrcdoevum/auth/providers

Capture the visible settings only. Do not reveal SMTP passwords, API tokens, OAuth client secrets, or other secret values in screenshots. If a secret is shown, redact it before sharing.

## Change control
- No provider settings changed.
- No Auth user/account data changed.
- No database grants, policies, or functions changed.
- No migrations applied.
- No production deployment changed.
