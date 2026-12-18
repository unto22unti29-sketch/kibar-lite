# Google Drive integration — setup and security

Status: IMPLEMENTATION PREPARATION — NOT CONNECTED / NOT DEPLOYED.

## OAuth callback
Use this exact authorized redirect URI in Google Cloud OAuth Web application credentials:
`https://kibar-leader-vault.vercel.app/api/drive/oauth/callback`

The Vault deployment must be reachable at this domain. Vercel SSO protection currently applies to the project; validate callback reachability before asking the owner to authorize. Do not disable SSO casually.

## Minimal scope
The flow requests only `https://www.googleapis.com/auth/drive.file`. This lets the Vault manage files created/opened by this application rather than requesting broad access to the entire Drive.

## Vercel environment variables
Set as encrypted Production/Preview secrets only after reviewing deployment protection:
- `GOOGLE_CLIENT_ID`
- `GOOGLE_CLIENT_SECRET`
- `GOOGLE_REDIRECT_URI` = callback above
- `VAULT_STATE_SECRET` = random 32+ byte secret
- `VAULT_TOKEN_ENCRYPTION_KEY` = base64-encoded 32-byte random key
- `SUPABASE_URL` = URL for the dedicated `kibar-lite-demo-staging` project
- `SUPABASE_SERVICE_ROLE_KEY` = staging service-role key; never expose to browser or commit to Git

Never put credentials in GitHub, HTML, query strings, screenshots, or chat.

## Supabase
Review `supabase/migrations/202612180001_vault_google_connections.sql` before applying. It creates one isolated table for an AES-256-GCM encrypted refresh token, enables RLS, and grants access only to service_role. It does not touch KIBAR app tables. Apply only to the dedicated staging project, never `kibar-lite`.

## Connect
After deploy and server configuration, visit `/api/drive/oauth/start` and approve the Google consent screen while signed into the intended Google account. The callback stores the encrypted refresh token in staging. The application must still add an upload endpoint and test file lifecycle before claiming PDF sync is operational.

## Known limitations
- No PDF upload/list/delete endpoint is implemented in this preparation commit.
- No live Google authorization has occurred.
- The current Vercel SSO protection may block Google callback requests. Resolve with a least-privilege, verified deployment-protection design before production use.
- Never upload confidential documents until access policy, backup, retention, and audit behavior are verified.
