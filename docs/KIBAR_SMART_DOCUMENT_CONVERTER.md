# KIBAR Smart Document Converter — implementation notes

## Scope and safety
- Isolated feature branch: `feat/petugas-smart-document-converter`.
- Base: `feat/petugas-password-approval` at `a64316dbc405d9398a597b0cf774a6dff91e3acd`.
- Petugas-only, read-only UI. Data reads use the signed-in Supabase session and RLS; never use service-role credentials in the browser.
- Operational tables only. QA tables are never queried or exported.
- No schema, RLS, authentication, or existing transaction workflow changes in this feature.

## Report structure
- IB: one row per animal group, with Nama Ternak, IB transaction dates placed using the stored `ib_number`, dam type and age, bull and batch codes. No generated IB number is inferred.
- PKB: every actual PKB record, including rechecks; ordered by animal group then examination date.
- Kelahiran: one row per actual birth record/child. Current production schema has one `birth_records` row per insemination and only one `calf_name` and `calf_sex`. Twin rows and the associated IB spacer rows cannot be reconstructed reliably until a normalized child table/model exists. This converter does not fabricate them.
- Exceptions: separate sheet/CSV for uncertain identity, invalid/missing IB number and other mapping exceptions. Exceptions are never mixed into operational sheets.
- Each sheet filters independently on its own transaction date using the selected service year and optional service month. IB uses `ib_date`, PKB uses `exam_date`, and birth uses `birth_date`. Reference dates outside the selected period may remain visible when needed for traceability.
- Stable `animal_id` is the grouping key; display name is never treated as identity.

## Data quality and age
- `RAGU`: relation/identity cannot be verified, or a required field cannot be calculated safely.
- `EXPIRED`: only when source state explicitly marks the record superseded. Age alone never expires a record.
- Truly absent values remain blank; no guesses or fabricated history.
- The current `dam_age_years` values sampled in the operational table are integer years. The mapper renders integer values as years plus zero months. Confirm the data-entry convention before relying on fractional values as month precision.
- The available source does not expose a verified Peternak ID, so the export does not invent one.

## Export adapters
- XLSX is a genuine multi-sheet workbook, with grouped animal shading, filters, frozen header row, readable column widths, A4 landscape fit-to-width print settings, and page numbering.
- XLSX loads ExcelJS from a version-pinned CDN at export time; export reports a visible error if the library cannot be loaded.
- CSV is one file per selected sheet; selecting all sheets triggers separate downloads.
- PDF opens a print-ready A4 landscape document with repeated table headings, grouped shading, page breaks between sheets and page numbering. Browser print/save-to-PDF remains a user-controlled browser action.

## Verification gates
- Unit and existing KIBAR 8.1A Playwright smoke workflows passed on commit `adf67504857f881d7d9f3396801c6ebdc13bdcc8`.
- Additional regression tests and XLSX/PDF adapter changes were committed after that SHA; those later changes still require fresh CI.
- The converter itself still requires a browser preview and direct MATA/TANGAN testing of Petugas login, data loading, sheet selection, CSV/XLSX/PDF downloads and error states before it can be declared ready.
- No merge, production deployment, or database mutation is authorized by this feature work.
\n## Service period filters\n- The Petugas document page provides Tahun Pelayanan and Bulan Pelayanan. Month defaults to Semua Bulan.\n- Choosing a month filters each sheet by its own actual service date; exports (CSV/XLSX/PDF) use the same filtered canonical report.\n