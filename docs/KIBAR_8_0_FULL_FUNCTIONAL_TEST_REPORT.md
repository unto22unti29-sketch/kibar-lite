# KIBAR Lite 8.0 — Full Functional Testing: Initial Evidence

Date: 2026-12-16  
Repository: `unto22unti29-sketch/kibar-lite`  
Branch: `feature/kibar-8.0-integration`  
PR: [#40](https://github.com/unto22unti29-sketch/kibar-lite/pull/40)  
Test target: existing isolated `public.kibar_qa_*` RPC subsystem  
Supabase project: KIBAR Lite (existing project)

## Executive result

**12 PASS, 1 BLOCKED** in the available QA RPC backend checks. This is an initial backend functional test, **not** a full release acceptance and **not** proof that the deployed DEV UI is connected to QA storage.

## Passed checks

1. PETUGAS synthetic animal + IB creation through `kibar_qa_create_ib_v2`.
2. PKB creation linked to the QA IB.
3. Kelahiran creation linked to the QA IB.
4. Birth confirmation creates a calf identity and parentage.
5. Repeating birth confirmation returns the same calf ID (idempotency).
6. PETUGAS can read back its own QA animal, IB, PKB and birth.
7. A second PETUGAS is denied when attempting PKB against the first PETUGAS' IB.
8. A second PETUGAS cannot list the first PETUGAS' IB.
9. ADMIN can read QA records.
10. SUPERADMIN can read QA records.
11. PETERNAK is denied access to staff QA RPCs.
12. Missing authentication is denied.
13. Invalid IB, PKB and birth payloads are rejected.
14. Direct authenticated table grants are absent for checked QA tables.
15. Anonymous execution is denied for core QA RPCs.

The tool returned 12 PASS rows across two transaction-isolated test runs; the numbered checks above group related assertions.

## Rollback / data integrity

All synthetic QA writes were run inside explicit transactions followed by `ROLLBACK`. QA row counts were checked before and after and remained unchanged:

| QA table | Before | After |
|---|---:|---:|
| kibar_qa_animals | 0 | 0 |
| kibar_qa_ib_records | 2 | 2 |
| kibar_qa_pkb_records | 3 | 3 |
| kibar_qa_birth_records | 2 | 2 |
| kibar_qa_animal_parentage | 0 | 0 |

No operational `animals`, `inseminations`, `pkb_records`, or `birth_records` rows were written.

## Blockers to full functional acceptance

- **Edit/delete not available:** the current QA RPC set has no update/delete operations.
- **DEV UI not connected to QA:** current `index.html` still calls operational tables (e.g. `animals`, `inseminations`, `pkb_records`, `birth_records`) and contains no `kibar_qa_*` integration.
- **Browser E2E not run:** no authenticated browser session / dedicated QA credentials were used.
- **Auth transport not verified:** SQL tests simulate `auth.uid()` using transaction-local JWT claim settings; this does not validate signed JWT handling over PostgREST.
- **All-role write matrix incomplete:** create/read chain was exercised as PETUGAS; ADMIN/SUPERADMIN visibility was checked, but full CRUD per role is not yet tested.
- **Scheduler not tested:** IB→PKB→Kelahiran scheduled automation, catch-up, timezone, retry and idempotency remain separate release gates.
- **Operational Kelahiran RLS gap remains:** the operational INSERT policy does not independently enforce parent-IB creator ownership for PETUGAS.

## Environment / security findings

- Supabase project is ACTIVE_HEALTHY.
- No Supabase development branches currently exist.
- QA tables have RLS enabled, no direct client grants, and are exposed only through selected SECURITY DEFINER RPCs.
- Security Advisor reports 13 authenticated-executable SECURITY DEFINER functions (including intentional QA RPCs), plus disabled leaked-password protection. These findings require function-by-function review and Auth configuration review; they are not silently treated as passing.
- The QA subsystem is an engineering test surface, not yet the client DEMO tenant.

## Safety boundaries maintained

- No migration applied.
- No schema, grant, policy, Auth user or Edge Function changed.
- No operational data inserted, updated or deleted.
- No PR merge; PR #40 remains DRAFT.
- No new paid project/branch created.

## Next required work

1. Add a dedicated DEV QA mode that routes every test workflow exclusively through QA RPCs.
2. Add narrowly scoped QA update/delete RPCs and their negative authorization tests.
3. Add a repeatable browser E2E suite for login, role navigation, forms, data read-back, and responsive layouts.
4. Verify browser JWT transport with a dedicated QA identity and no operational-table access.
5. Complete scheduler tests and the Kelahiran RLS remediation proposal.
6. Only after all tests pass, promote the isolated QA environment into a client DEMO design.

**Status: BACKEND QA RPC SMOKE TESTS PASSED; FULL APPLICATION FUNCTIONAL TESTING BLOCKED / IN PROGRESS.**
