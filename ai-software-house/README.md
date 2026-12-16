# KIBAR Lite 8.0 — AI Software House

Status: coordination framework v1.0 (not ten live ChatGPT rooms).

## Authority
- Owner: Ibu, final approval for consequential decisions.
- LEAD: Project Commander; prioritization, architecture decisions, task allocation, integration, release gate and final QA.
- STAFF-01..10: specialist execution roles; no authority to override Lead or Owner.

## Communication hub
GitHub Issue #38: https://github.com/unto22unti29-sketch/kibar-lite/issues/38

All cross-room messages use the protocol in [PROTOCOL.md](./PROTOCOL.md). Room operators must actively open/check the issue; GitHub comments do not automatically wake another ChatGPT conversation.

## Staff roster
See [STAFF-PROMPTS.md](./STAFF-PROMPTS.md).

## Safety boundaries
- Never modify `main`, production Supabase, the approved KIBAR 7.1 baseline, or Sambel Kentir without explicit Owner approval.
- 7.1 is read-only reference; 8.0 work is isolated.
- Never expose secrets, service-role keys, personal data, or production records.
- Use synthetic QA data in approved staging only.
- Never merge or deploy to production without explicit approval.
- Every claim of completion requires reproducible evidence.

## Current implementation
This branch contains operating instructions only. It does not create ChatGPT rooms, provision agents, or enable autonomous cross-room messaging.
