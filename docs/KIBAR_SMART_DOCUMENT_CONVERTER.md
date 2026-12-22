# KIBAR Smart Document Converter — implementation notes

## Scope and safety
- Isolated feature branch: `feat/petugas-smart-document-converter`.
- Base: `feat/petugas-password-approval` at `a64316dbc405d9398a597b0cf774a6dff91e3acd`.
- This stage adds only a pure canonical mapping module and tests. It does not change operational tables, RLS, login, existing IB/PKB/birth workflows, navigation, or deployment.
- The caller must fetch operational tables under the signed-in Petugas' existing Supabase/RLS session. Never use service-role credentials in the browser. Never pass QA tables into this converter.

## Agreed workbook structure
- IB: No, Nama Peternak / ID Peternak, Alamat, Nama Ternak, Tanggal IB, Jenis Indukan, Usia Indukan, Kode Bull, Kode Batch, IB 1, IB 2, IB 3, IB Lain.
- PKB: all PKB transactions and rechecks, ordered by animal order in IB then date.
- Kelahiran: one row per actual child record. Current production schema has one `birth_records` row per insemination with one `calf_name` and `calf_sex`; this code does not invent twins. A normalized child table/model is required before multiple children can be represented faithfully.
- Date filter uses each sheet's own transaction date.
- Stable `animal_id` is used for grouping; display name is not treated as identity.

## Data quality labels
- `RAGU`: relation/identity cannot be verified, or a required field cannot be calculated safely.
- `EXPIRED`: only when explicit source state says superseded/expired or a separately approved cutoff rule is supplied. No automatic assumption based only on age.
- Truly absent values remain blank.
- Valid fields remain visible even when another field in the same record is uncertain. Exceptions are returned separately.
- No guesses, fabricated history, or write operations.

## Current boundary
This is not yet connected to the Petugas UI and does not yet generate XLSX/PDF. Next stage must inspect the current auth/session and Petugas navigation code, add a minimal isolated entry point, then implement workbook/CSV/PDF adapters and run integration/E2E tests. XLSX must be a genuine multi-sheet workbook; CSV must be delivered as one file per sheet (or a ZIP); PDF must be A4 landscape, ready to print, with repeated headings and stable group shading.
