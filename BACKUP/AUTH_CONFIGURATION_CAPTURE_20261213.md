# KIBAR Lite — Authentication Configuration Capture
Captured: 2026-12-13
Project: `kibar-lite`
Supabase project ref: `ulrkpktdtchsrcdoevum`
Scope: documentation of observed settings and deployed auth implementation. No settings were changed.

## 1. Dashboard capture — Authentication / Sign In / Providers

### User signups
| Setting | Observed value |
|---|---|
| Allow new users to sign up | ON |
| Allow manual linking | OFF |
| Allow anonymous sign-ins | OFF |
| Confirm email | ON |

### Provider list
| Provider | Observed status |
|---|---|
| Email | ENABLED |
| Phone | DISABLED |
| SAML 2.0 | DISABLED |
| Web3 Wallet | DISABLED |
| Apple | DISABLED |
| Azure | DISABLED |
| Bitbucket | DISABLED |
| Discord | DISABLED |
| Facebook | DISABLED |
| Twitch | DISABLED |
| X / Twitter (OAuth 2.0) | DISABLED |
| Twitter (Deprecated) | DISABLED |
| Slack (OIDC) | DISABLED |
| Slack (Deprecated) | DISABLED |
| Spotify | DISABLED |
| WorkOS | DISABLED |
| Zoom | DISABLED |
| Other rows | Not fully legible in supplied screenshots; not inferred |

### Email provider details
| Setting | Observed value |
|---|---|
| Enable email provider | ON |
| Secure email change | ON |
| Secure password change | OFF |
| Require current password when updating | OFF |
| Prevent use of leaked passwords | OFF (dashboard says Pro plan and above) |
| Minimum password length | 6 |
| Password requirements | No option selected |
| Enable magic links and email OTP | ON |
| Email OTP expiration | 3600 seconds |
| Email OTP length | Value obscured by screenshot overlay; not recorded |

Evidence: screenshots supplied by the project owner in the KIBAR Lite backup conversation on 2026-12-13. This is a visual capture, not a machine-readable export of every Auth setting.

## 2. Deployed application authentication behavior

Selected application source snapshot:
- Repository: `unto22unti29-sketch/kibar-lite`
- Branch: `feature/reproduction-automation-rules`
- Commit: `c0aac700096b56222dc6aaeacdfd38d7fa4678df`

Observed in `index.html`:
- Uses Supabase JS v2 and the KIBAR project URL.
- Login uses `sb.auth.signInWithPassword`.
- Non-SUPERADMIN accounts use normalized WhatsApp number + `@kibar.id` as the synthetic email alias.
- SUPERADMIN login uses email + password.
- Login then reads `profiles`, checks `approval_status === 'APPROVED'`, and checks that the selected role matches the profile role.
- Registration invokes Edge Function `register-staff`.

Observed in `petugas/index.html`:
- Login uses `sb.auth.signInWithPassword` with the same WhatsApp alias.
- Client-side registration validates password length >= 8.
- Registration invokes `register-staff`, then immediately attempts password sign-in and checks PETUGAS + APPROVED profile.

Observed deployed Edge Function behavior:
- `register-staff` v1 calls `admin.auth.admin.createUser` with `email_confirm: true`.
- `superadmin-create-account` v3 calls `admin.auth.admin.createUser` with `email_confirm: true`.
- `admin-update-account` v3 updates synthetic alias email and sets `email_confirm: true`.
- Therefore the observed app-created synthetic `@kibar.id` accounts are explicitly confirmed by the server-side admin functions. The dashboard-level Confirm email ON should not require those server-created users to click an email confirmation link.

## 3. Compatibility assessment

- Email provider must remain ENABLED for the current password-login implementation, because the application maps WhatsApp numbers to synthetic email aliases and calls email/password sign-in.
- Phone provider being DISABLED is consistent with the current app code; the app does not use Supabase phone OTP authentication.
- Confirm email ON is compatible with the inspected account-creation functions because they set `email_confirm: true`.
- Dashboard minimum password length 6 is weaker than the application's 8-character validation. Existing app-created accounts are validated at 8 characters by the current client and registration function. Raising the dashboard minimum is a possible hardening step, but do not change it until legacy-account impact is checked.
- Magic link / email OTP is ON, but the inspected application login does not call `signInWithOtp`. This is not currently part of the app's WhatsApp + password login flow.
- Password requirements unset, secure password change OFF, and require-current-password OFF are recorded as observed; no changes made.

## 4. Not captured / follow-up
- Full machine-readable Auth configuration export (not exposed by the currently connected Supabase tools).
- Site URL and allowed redirect URL list.
- Email templates and SMTP configuration.
- Auth rate limits, session/JWT expiry, MFA settings, security settings not visible in the supplied screenshots.
- Complete provider list where rows were obscured or outside the captured viewport.
- Confirm deployed app commit and live preview mapping before any auth configuration change.

## 5. Safety and recovery notes
- No Auth provider or signup setting was changed.
- No users, credentials, passwords, tokens, or secret values are included in this file.
- Do not enable Phone/OAuth providers merely for backup purposes.
- Do not disable Email or Confirm email without a separately tested migration plan.
- Preserve the Supabase project ref above; do not confuse this project with Sambel Kentir.
