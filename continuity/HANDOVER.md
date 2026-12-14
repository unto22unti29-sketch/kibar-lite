# KIBAR Lite — Mandatory Session Handover

This file is the entry point for every new ChatGPT session or contributor.

## Start-of-session protocol
1. Confirm repository is `unto22unti29-sketch/kibar-lite`.
2. Read `continuity/PROJECT_STATE.md`, `continuity/REPOSITORY_SNAPSHOT.md`, and `continuity/ASSET_MANIFEST.md`.
3. Inspect the live GitHub branch/commit and relevant PR; the snapshot is a record, not proof of current remote state.
4. Verify the relevant deployment and Supabase project using read-only access when available.
5. Compare remote facts with the handover. Report mismatches before making changes.
6. Search repository history and prior project files for existing assets before recreating anything.

## End-of-session protocol
Update this handover whenever a material decision or implementation changes:
- What changed and why.
- Exact branch, commit SHA, PR, and preview URL (if any).
- Tests run and their actual results.
- What was not tested or could not be accessed.
- New or changed assets, with exact paths and provenance.
- Risks, blockers, rollback point, and next action.

## Required status vocabulary
- VERIFIED: directly checked against the authoritative source in this session.
- RECORDED: copied from an earlier verified record but not freshly rechecked.
- PENDING: not yet checked or incomplete.
- BLOCKED: attempted and could not be completed; include the observed reason.
- NOT APPLICABLE: explicitly not relevant.

Never turn PENDING or RECORDED into VERIFIED without a fresh check.

## Asset preservation protocol
- Search current tree, all relevant branches, commit history, conversation uploads, and Library files.
- Record original filename, repository path or file reference, dimensions/format if known, transparency status if relevant, and the source version/commit.
- Never claim two images are identical based only on subject similarity.
- Never replace a reference asset with a generated image unless the user explicitly asks for a new asset.
- Keep originals immutable; add optimized derivatives separately and document their relationship.

## Change control
- Feature branches only.
- No merge to `main` without explicit approval.
- No production database writes, migrations, restores, Auth changes, secret changes, or hosting configuration changes without explicit approval.
- No new paid resources or costs without explicit approval.
- Keep KIBAR Lite separate from Sambel Kentir.

## Limits and transparency
This repository can preserve project state and source history. It cannot, by itself, read ChatGPT's private context-window meter or guarantee a warning before a conversation reaches its limit. A new ChatGPT session must explicitly retrieve and verify these records.
