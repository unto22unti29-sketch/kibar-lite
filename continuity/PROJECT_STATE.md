# KIBAR Lite — Project State

> Canonical continuity record. Update this file when project identity, approved baseline, active branch/PR, deployment, or operational status changes.
> Generated repository snapshot: see `continuity/REPOSITORY_SNAPSHOT.md`.

## Project identity
- Product: KIBAR Lite — Kinerja Inseminasi Buatan dan Administrasi Reproduksi.
- Organization: Paguyuban Intan Berseri Tuban.
- Repository: `unto22unti29-sketch/kibar-lite`.
- Supabase project ref: `ulrkpktdtchsrcdoevum` (KIBAR Lite only; never confuse with Sambel Kentir).
- Hosting policy: Netlify baseline remains untouched; Vercel may be used only for approved preview workflows.
- Cost policy: no new paid services, plans, compute, or storage without explicit approval.

## Frozen approved baseline
- PR: #6
- Branch: `feature/reproduction-automation-rules`
- Commit: `c0aac700096b56222dc6aaeacdfd38d7fa4678df`
- Approved Netlify preview: `https://6b1938029eb9b85ddb5db194--kibar-lite.netlify.app/`
- Baseline is frozen. Do not rewrite, force-push, merge over, or silently replace it.

## Continuity-system implementation
- Branch: `feature/project-continuity-system`
- Purpose: maintain a durable handover record between ChatGPT sessions and future project work.
- Scope: documentation, repository-derived snapshots, and safe validation only.
- No production database changes, migrations, authentication changes, secret changes, or deployment changes are authorized by this branch.

## Safety invariants
1. Never merge to `main` without explicit user approval.
2. Never modify production data or run migrations/restores without explicit approval.
3. Never write secrets, access tokens, service-role keys, passwords, or personal data into Git.
4. Preserve original assets. Record exact paths and provenance; do not substitute generated approximations.
5. Distinguish verified facts from assumptions and pending checks.
6. KIBAR Lite and Sambel Kentir are separate projects and must remain isolated.
7. No additional costs without explicit approval.

## Required pre-change checklist
- Read this file, `continuity/HANDOVER.md`, `continuity/ASSET_MANIFEST.md`, and the latest repository snapshot.
- Verify the target repo, branch, base commit, PR, and deployment before editing.
- Search existing assets and history before creating or replacing visual assets.
- Record intended files and risk; create a backup/rollback point for material changes.
- Make changes only on an isolated feature branch.
- Run relevant tests and inspect diffs before reporting completion.
- Do not claim browser/UI verification unless an actual browser inspection was performed.

## External integrations — not yet automated
- GitHub: repository and commit metadata are the first source of truth.
- Netlify/Vercel: deployment state and preview URL require authorized read-only API integration.
- Supabase: migration/schema metadata require authorized read-only access; never export credentials or production personal data.
- ChatGPT session warning: no supported API currently exposes the internal conversation-context remaining capacity to this repository workflow. Do not claim an automatic near-limit alert is active.

## Current status
- Continuity branch created from the frozen PR #6 baseline.
- Repository continuity documents and scheduled repository snapshot are being introduced.
- External service synchronization and actual backup/restore coverage remain pending verification.
