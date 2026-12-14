# New Chat Recovery — KIBAR Lite

Use this document whenever a new ChatGPT conversation starts or an old conversation becomes unavailable.

## Mandatory recovery sequence
1. Repository: https://github.com/unto22unti29-sketch/kibar-lite
2. Read `PROJECT_STATE.json` and `PROJECT_STATE.md` from the repository's Project Control Center branch.
3. Verify that branch and commit refs still exist. Do not assume a previously recorded branch is current.
4. Query Vercel project `kibar-lite` (project ID `prj_PLdG5DvqJBvBcOwEIlPUH8T8rfeO`) and list recent deployments. Match deployment branch, commit SHA, status, and URL.
5. Query Supabase project `kibar-lite` (project ID `ulrkpktdtchsrcdoevum`) for health/status. Use read-only inspection first.
6. Inspect current PRs, CI, migrations, and backup artifacts relevant to the active task.
7. Compare live facts against the manifest. If different, report the differences and update the checkpoint after verification.
8. Continue from the next action recorded in the manifest.

## What not to do
- Do not ask the user to restate the project history when it is recorded in GitHub.
- Do not treat ChatGPT memory or a prior chat link as the canonical record.
- Do not infer a successful backup from the existence of a ZIP or a green deployment.
- Do not merge to main without explicit approval.
- Do not alter production data, run migrations/restores, or change hosting access controls without explicit approval.
- Do not store secrets in the manifest or repository.
- Do not mix KIBAR Lite with Sambel Kentir.

## Platform roles
- GitHub: durable project identity, source code, branch/PR/commit history, checkpoint and recovery guide.
- Vercel: authoritative KIBAR Lite preview deployments, branch-to-commit-to-URL evidence.
- Supabase: database/Auth/Storage state; backup and restore evidence must be tracked separately.
- Netlify: observed secondary/legacy deployment, not the authoritative v7.0 preview.

## Required checkpoint fields
`timestamp`, `active_branch`, `commit_sha`, `open_pr`, `preview_url`, `deployment_state`, `tests`, `backup_status`, `completed`, `blockers`, `next_action`, `approval_required`.
