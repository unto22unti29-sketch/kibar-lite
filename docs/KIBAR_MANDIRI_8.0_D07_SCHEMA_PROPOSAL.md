# KIBAR MANDIRI 8.0 — D07 One-Birth-to-Many-Calves Schema Proposal

Status: DESIGN PROPOSAL ONLY — NOT IMPLEMENTED
Date: 2026-12-17
Target: isolated `kibar_demo` domain only
Authority: D07 is OWNER-APPROVED in `KIBAR80_OWNER_DECISION_REGISTER_WC04.md`; this document proposes a technical shape, not permission to apply SQL.

## 1. Binding business invariant

One observed birth event may contain one or more calves. Every calf must have:
- Its own immutable animal UUID.
- Its own calf attributes and identity.
- A parentage/genealogy link to the mother and birth event.
- An independently auditable membership in the birth event.

A single calf column, a twins boolean, or a JSON-only list without normalized calf identities does not satisfy D07.

## 2. Current isolated demo schema — verified read-only

The current `kibar_demo` schema is not D07-compliant:
- `birth_records` has `UNIQUE (tenant_id, ib_id)`, which permits one event per IB cycle.
- `birth_records` contains a singular `calf_animal_id` column.
- `animal_parentage` has `UNIQUE (birth_record_id)`, allowing at most one parentage row per birth event.
- `kibar_demo_confirm_birth(p_birth_id)` creates one calf animal, writes one `calf_animal_id`, and inserts one parentage row.

The one-event-per-IB constraint is not itself the D07 problem. The singular calf reference and unique parentage-per-event are the blockers.

## 3. Proposed relational shape

Keep `kibar_demo.birth_records` as the birth-event header (event date, mother, linked IB cycle, reporter, confirmation state, audit metadata). Store each offspring in a child relation, for example `kibar_demo.birth_calves`, with:
- `id` — calf-event membership UUID;
- `tenant_id`;
- `birth_record_id`;
- `calf_animal_id`;
- per-calf attributes required by approved P-15 (sex, name, known/unknown state, and other owner-approved attributes);
- `created_by`, `created_at`.

Required integrity:
- Composite tenant-scoped FK from `(tenant_id, birth_record_id)` to the birth event.
- Composite tenant-scoped FK from `(tenant_id, calf_animal_id)` to `kibar_demo.animals`.
- Unique `(tenant_id, birth_record_id, calf_animal_id)` to prevent duplicate membership.
- A separate uniqueness rule preventing one calf identity from being attached to multiple birth events, unless an explicit approved correction model says otherwise.
- RLS on the new relation, scoped through the same active demo membership and owner/ADMIN rule as the other demo tables.
- No direct anon or authenticated table grants; browser writes remain through narrow RPCs.

The singular `birth_records.calf_animal_id` and `animal_parentage.birth_record_id` uniqueness must be deprecated/replaced only through a reviewed compatibility plan. Do not silently drop existing constraints or columns.

## 4. RPC contract changes required

- `kibar_demo_save_birth`: create/update the event header only; must preserve the exact linked IB cycle and reject unauthorized parent references.
- A dedicated calf-save operation (or a single atomic event-confirm command) must accept a validated array of calf payloads and create one permanent animal UUID per calf.
- `kibar_demo_confirm_birth`: atomically confirm the event, create/link every calf, create one genealogy relation per calf, and return the complete calf ID list.
- Repeated confirmation must return the same event and calf IDs without duplicates. A replay with a different calf payload must be rejected or routed to the approved D08 correction flow.
- Confirmed event and calf membership must be immutable through ordinary save/delete paths. D08 corrections require a separate privileged, reasoned and audited command.

## 5. Required tests before any release claim

1. One birth event with one calf creates one animal and one genealogy row.
2. One birth event with two calves creates two distinct animal UUIDs and two genealogy rows.
3. One birth event with N calves preserves all N identities after reload.
4. A repeated confirmation returns the same IDs and does not duplicate animals or parentage.
5. Same calf UUID cannot be attached to a different birth event.
6. Cross-tenant mother, IB, birth event or calf IDs are rejected.
7. PETUGAS ownership rules and ADMIN same-tenant scope are enforced server-side.
8. Direct table writes and unauthorized correction/deletion are denied.
9. Partial/unknown calf fields follow Owner-approved P-15; no default is invented.
10. Every correction preserves before/after values, actor, approver (if required), reason and timestamps.

## 6. Migration and release boundary

- This is not an executable migration and must not be copied into `supabase/migrations/` as-is.
- Exact applied migration source and migration-ledger provenance must be reconciled first.
- No SQL, schema, RLS, grants, Auth, data, deployment or merge was changed by preparing this proposal.
- A separate explicit approval is required before any Supabase schema change.
