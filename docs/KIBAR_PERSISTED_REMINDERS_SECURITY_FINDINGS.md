# KIBAR Persisted Reminders — Security and Behavior Findings

Audit date: 2026-12-25
Scope: read-only inspection of active Supabase RLS policies and current `api/reminders.js` implementation.
No database writes or schema changes were made.

## Active RLS observations

RLS is enabled on `public.inseminations`, `public.pkb_records`, `public.birth_records`, `public.animals`, and `public.profiles`.

### Parent IB records

The active `approved_users_read_inseminations` policy allows:
- ADMIN/SUPERADMIN: all approved operational IB rows.
- PETUGAS: rows where `inseminations.created_by = auth.uid()`.
- PETERNAK: rows where `inseminations.farmer_profile_id = auth.uid()`.

### PKB and birth records

The general read policies scope PETUGAS to records whose `created_by = auth.uid()`, and PETERNAK to child records whose parent IB belongs to their `farmer_profile_id`.

However, additional permissive policies named:
- `approved_petugas_read_automatic_pkb`
- `approved_petugas_read_automatic_births`

allow any approved PETUGAS to read rows where `is_automatic = true`, without an ownership predicate. PostgreSQL permissive SELECT policies are OR-combined, so these policies broaden direct authenticated access to automatic child rows.

The current reminder API first reads IB rows using the authenticated token and PETUGAS `created_by` filter, then requests PKB/birth rows only for those returned IB IDs. This parent-first filter limits the reminder API's requested child set, but it does not remove the broader direct table access created by the existing RLS policies.

## Required checks before enabling persisted reminders

1. Add two-petugas integration tests proving the reminder endpoint cannot return another petugas' IB or child records, including automatic PKB/birth records.
2. Test direct Supabase reads separately; do not assume API filtering proves table-level RLS isolation.
3. If owner-level isolation is the intended policy for automatic child records, review the existing broad automatic-row policies as a separate security correction. Do not silently change them as part of this reminder feature.
4. The persisted reminder table must derive access from its parent IB and approved role. Do not trust a client-supplied `created_by` value alone.
5. Verify ADMIN/SUPERADMIN scope and PETERNAK parent ownership independently.

## Current API behavior and parity cases

The existing `api/reminders.js` computes reminder rows at read time from operational IB, PKB, and birth records. It is not a persisted reminder store.

- Latest IB is selected by `animal_id` where present; rows without `animal_id` fall back to a normalized composite of animal/farmer/location/type fields.
- PKB due date is IB + 4 calendar months.
- Birth follow-up is IB + 9 calendar months + 12 days, only after a non-superseded effective PKB with status POSITIF.
- A non-superseded PKB record is currently treated as completing the PKB reminder, regardless of whether it was manual or automatic.
- A non-superseded birth record completes the birth reminder.
- Superseded PKB/birth rows are ignored.

These rules must be preserved and tested before replacing the read-time path. In particular, the composite identity fallback must be tested for false grouping; it must not silently merge two distinct animals.

## CI boundary

CI Run #3 passed 6 API tests and 22 unit tests, including the existing isolated PostgreSQL/RLS test for batch ownership and staff profile documents. That test does not cover the reminder endpoint's two-petugas isolation matrix and does not apply/rollback a persisted-reminder migration.

No reminder schema migration, paired rollback SQL, feature activation, production DDL/DML, merge, or deployment has been performed.
