# KIBAR Lite Disaster Recovery Runbook

**Status:** Partial DR readiness; full recovery is not certified.  
**Last reviewed:** 2026-12-14  
**Repository:** `unto22unti29-sketch/kibar-lite`  
**Recovery branch:** `fix/restore-auth-fk-and-clean-dump`  
**Approved Beta baseline:** PR #6, branch `feature/reproduction-automation-rules`, commit `c0aac700096b56222dc6aaeacdfd38d7fa4678df`.

## 1. Safety boundaries

- Do not merge recovery work into `main` without explicit owner approval.
- Do not modify the approved Beta baseline or its deploy preview.
- Do not run migrations, restore data, change Auth settings, rotate secrets, or alter DNS on the source/production project during a recovery rehearsal.
- Never print, commit, or paste secret values into logs, issues, pull requests, or chat.
- Keep KIBAR Lite separate from Sambel Kentir resources.
- Treat a successful backup validation as evidence of backup integrity, not proof of a complete live disaster recovery.

## 2. Current recovery assets

The following encrypted/packaged recovery assets were previously produced and validated:

| Asset | Evidence |
|---|---|
| Git repository bundle | Actions run 49320624360; artifact 16772605557 |
| PostgreSQL dump | Actions run 49320206147; artifact 16769103996 |
| Auth inventory | Actions run 49320206147; artifact 16769955270 |
| Storage inventory | Actions run 49320206147; artifact 16769730591 |
| Supabase Auth service configuration | Actions run 49330752309; artifact 16775858573 |
| Netlify site/environment/deploy metadata | Actions run 49330752309; artifact 16776442683 |
| Platform artifact decryption/structure validation | Actions run 49331775905 and 49331775686 |

The database dump was restored into a disposable local PostgreSQL environment and checked: 10 tables, 4 schemas, and 13 foreign keys. Auth inventory contained 13 records. Storage inventory reported 0 buckets and 0 objects. These checks do not constitute a live Supabase restore.

## 3. Netlify recovery site

A separate empty Netlify site was created:

- Site name: `kibar-lite-dr-recovery`
- Site ID: `ed079c17-ac33-47e9-b8fa-f91835b53eb4`
- Team slug: `ika-purwanti`
- Site URL: `https://kibar-lite-dr-recovery.netlify.app` (deployment required before it serves the application)
- Access currently requires team SSO.

The site is empty and has no verified repository connection, build configuration, or application deployment. Do not describe it as a functioning standby application until a recovery-branch deployment has been built and smoke-tested.

## 4. Supabase recovery constraint

No separate KIBAR Lite DR Supabase project exists. A create-project request for `kibar-lite-dr-recovery` in organization `nwxhasdvsvwxwiyijaaa`, region `ap-southeast-1`, was rejected because the account reached its two-active-free-project limit. The quoted project creation cost was USD 0/month at the time of the check, but the platform limit prevented creation.

Therefore:
- Do not restore the PostgreSQL dump into the source project.
- Do not use source credentials as destination credentials.
- Do not deploy Edge Functions with source secrets against any other project.
- Database-backed application recovery, Auth user restoration, and end-to-end login/transaction testing remain blocked until an isolated destination project is available.

## 5. Recovery sequence when an isolated database destination is available

1. Verify the destination project reference and region independently. Stop if it matches the source project reference `ulrkpktdtchsrcdoevum`.
2. Confirm backup artifact checksums before decryption or restore.
3. Restore schema and data into the isolated destination only; inspect migration history and foreign keys.
4. Restore Auth configuration and users using destination-scoped credentials. Keep secrets masked.
5. Recreate Storage buckets and objects only if the inventory indicates they exist; current inventory reported none.
6. Deploy the four audited Edge Functions: `admin-delete-staff`, `admin-update-account`, `register-staff`, and `superadmin-create-account`, using destination-specific secrets.
7. Configure Netlify environment variables using a destination-specific site and values. Never copy source secrets blindly.
8. Deploy the approved recovery branch to the DR Netlify site, not the production site.
9. Run smoke tests for ADMIN, PETUGAS, and PETERNAK, then verify key reproduction flows and audit behavior.
10. Record results, artifact IDs, commit SHA, deploy ID, and test evidence. Only then may the recovery environment be marked operational.

## 6. Netlify application deployment checklist

Before the first deployment, verify:
- Repository and branch connection point to `unto22unti29-sketch/kibar-lite` and `fix/restore-auth-fk-and-clean-dump`.
- Build command and publish directory match the actual project configuration.
- Required environment variable names are inventoried; values remain secret.
- No production custom domain or DNS record is attached or changed.
- The resulting deploy is a preview/DR deploy and not a production cutover.

If the repository integration or build configuration cannot be verified through available access, stop and report the blocker rather than creating a substitute application or guessing build settings.

## 7. Exit criteria

Full DR may be declared only when all of the following are evidenced:
- Git repository restored from backup.
- PostgreSQL restored to an isolated destination and validated.
- Auth configuration and required users restored and login-tested.
- Storage inventory reconciled.
- Edge Functions deployed with destination-scoped secrets and tested.
- Netlify application deployed from the approved recovery branch.
- Role-based smoke tests and critical business workflows pass.
- Recovery evidence and rollback procedure are documented.

Until then, status remains **PARTIAL — backup artifacts validated; live cloud recovery not yet proven**.
