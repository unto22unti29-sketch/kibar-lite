# KIBAR LEADER VAULT

A separate, versioned knowledge handover portal for KIBAR AI Software House.

## Scope
- Static landing page for SOPs, PDFs, handovers, evidence rules and lessons learned.
- Isolated from the KIBAR Lite application and its Supabase project.
- No authentication, database, or production-data access in v1.
- Documents are versioned in this repository under `leader-vault/documents/`.

## Add a document
1. Add the PDF under `leader-vault/documents/`.
2. Update `leader-vault/library.json` with title, category, version, date, status, owner, evidence/source, and relative path.
3. Update the document card in `leader-vault/index.html` (v1 uses a static catalogue).
4. Verify the PDF opens and the page works on mobile/tablet portrait.
5. Submit a separate PR. Do not merge without project-owner approval.

## Document governance
Statuses: DRAFT, REVIEWED, VERIFIED, SUPERSEDED.
A document is not authoritative merely because it exists. Mark VERIFIED only when its claims and operational steps have been checked against current evidence. Keep superseded versions for audit, clearly marked.

## Anti-hallucination controls
- Separate observed facts, assumptions, and unknowns.
- Use PASS / FAIL / BLOCKED / NOT RUN.
- Cite exact evidence: URL, branch, commit, workflow, deployment, screenshot or log.
- Never invent browser access, test results, credentials, deployment URLs, or successful actions.
- No production changes, database writes, merges, or production deploys without explicit approval.

## Deployment
Vercel project root should be `leader-vault`; framework: Other / static; output directory: `.`.
