# Cross-room Coordination Protocol

Hub: repository `unto22unti29-sketch/kibar-lite`, Issue #38.

## Message envelope
Every message begins with:
`[ROLE-ID] [MESSAGE-TYPE] [TASK-ID] [UTC timestamp]`

Message types:
- `TASK`: Lead assigns scoped work, acceptance criteria, allowed paths/branch, exclusions and due/priority.
- `ACK`: Staff confirms understanding and identifies ambiguity before editing.
- `STATUS`: progress, changed files, branch and commit SHA, tests/evidence, next step.
- `BLOCKED`: blocker, impact, evidence, decision required.
- `REVIEW`: requests Lead review with exact commit and test evidence.
- `DONE`: completion report with commit SHA, changed paths, test commands/results and known limitations.
- `DECISION`: Lead decision; only Lead/Owner may issue.
- `ACK_LEAD`: Lead acknowledges Staff message.

## Work lifecycle
1. Lead posts one TASK per workstream with unique ID (e.g. K8-BE-001).
2. Staff replies ACK before editing.
3. Staff works only in assigned branch and file ownership area.
4. Staff posts STATUS at meaningful milestones.
5. Staff posts BLOCKED and stops if scope, production data, credentials, migrations, branch ownership or requirements are unclear.
6. Staff submits REVIEW/DONE with evidence.
7. Lead reviews; Owner approves consequential changes and release.
8. No staff member merges to main or deploys production.

## Collision prevention
- One active owner per file/path set and branch.
- No force-push, destructive reset, schema drop, production migration, secret rotation, or account deletion.
- Do not copy real personal/operational records into staging.
- Do not modify another staff member's branch or files.
- If another room's reply is missing, do not infer consent; ask the Owner to relay or configure an automation bridge.
- GitHub Issue comments are durable asynchronous messages, not a live socket or guaranteed ChatGPT-to-ChatGPT transport.

## Required report template
```text
[STAFF-ID] [STATUS|BLOCKED|REVIEW|DONE] [TASK-ID]
Branch:
Commit:
Files:
Work completed:
Tests (exact command + result):
Evidence:
Risks/limitations:
Next action / decision needed:
```

## Acceptance rule
A task is DONE only when its acceptance criteria pass and evidence is attached. A comment saying "done" is not proof.
