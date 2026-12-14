# KIBAR Lite — Project Control Center

Last verified: 2026-12-14 (Asia/Jakarta)

## Purpose
This repository is the durable handoff point between ChatGPT conversations. A new chat must recover the project from GitHub and live platform state rather than asking the user to repeat project history.

## Start every new chat here
1. Open `PROJECT_STATE.json` and this guide.
2. Confirm repository, branch, and latest commits using GitHub.
3. Verify Vercel project and latest deployment. KIBAR Lite v7.0 previews use **Vercel**, not the Netlify site.
4. Verify Supabase project status and migration state using read-only inspection first.
5. Read the active work branch/PR and the latest checkpoint before changing code.
6. Report discrepancies between this manifest and live services; update the manifest only after verification.

## Verified project identity
- GitHub: [unto22unti29-sketch/kibar-lite](https://github.com/unto22unti29-sketch/kibar-lite)
- v7.0 baseline: `release/kibar-v7.0-baseline`
- Baseline commit: `1afec92eca0878a9a9cc16353babbc360757c4f3`
- Control Center work branch: `ops/project-control-center`
- Supabase project: `kibar-lite` / `ulrkpktdtchsrcdoevum`
- Vercel project: `kibar-lite` / `prj_PLdG5DvqJBvBcOwEIlPUH8T8rfeO`

## Preview provider clarification
The Vercel connector confirmed the KIBAR Lite project and READY deployments for v7-related branches:
- v7.0 search isolation preview: [Open preview](https://kibar-lite-hjjjw3x4x-unto22unti29-4154.vercel.app)
  - Branch: `isolation/search-only-v7.0`
  - Commit: `1c6d737cbde01970ae88350e8d8d1455ca16702b`
- Exact baseline commit preview: [Open preview](https://kibar-lite-n5ydxf0na-unto22unti29-4154.vercel.app)
  - Branch: `fix/kibar-responsive-svg-banners-demo-c`
  - Commit: `1afec92eca0878a9a9cc16353babbc360757c4f3`

The latest Vercel deployment overall at verification was branch `fix/petugas-auth-handoff-search-demo`, commit `62d8fce12ad27668abc6add983ac48045a453e8a`, state READY. Do not confuse it with the v7.0 search-isolation preview.

Netlify is also connected and has a READY published deployment on `main`, but that deployment points to commit `71fa41b9f6e135d7cb535390258f05e0df3d0efb`. It is recorded as secondary/legacy observation, not as the v7.0 preview source.

Vercel reports SSO protection enabled for deployments except custom domains. Do not change that protection without approval.

## Safety and change-control rules
- Never merge to `main` without explicit user approval.
- Never modify production data, run migrations, or perform restores without explicit approval.
- Never disable SSO/password protection without explicit approval.
- Never commit secrets or credentials.
- Verify backups before high-impact operations.
- Keep KIBAR Lite separate from Sambel Kentir.

## Backup evidence status
Database, Auth, Storage, migrations, hosting configuration, and full restore rehearsal are **not verified by this control-center initialization**. Do not report them as backed up until evidence is inspected and a restore rehearsal passes.

## Checkpoint format
At every meaningful milestone, update `PROJECT_STATE.json` and append a concise checkpoint to `PROJECT_STATE.md`:
- timestamp and timezone
- active branch and commit
- PR and preview URL
- work completed
- tests and exact results
- backup evidence/status
- blockers and next action
- approvals still required

## Handoff prompt for a new ChatGPT conversation
“Continue KIBAR Lite from the repository Project Control Center. First read PROJECT_STATE.json and docs/NEW_CHAT_RECOVERY.md from GitHub. Verify current GitHub branch/commit, Vercel deployment, and Supabase status before acting. Do not ask me to repeat project history. Do not merge to main, alter production data, run migrations/restores, or change security settings without my explicit approval. Keep Sambel Kentir separate.”
