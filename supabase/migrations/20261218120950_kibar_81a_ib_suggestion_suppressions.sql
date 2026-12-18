-- KIBAR Mandiri 8.1A: shared soft suppression for Input IB autocomplete.
-- This migration only stores hidden suggestion metadata; historical inseminations are untouched.
create table if not exists public.ib_suggestion_suppressions (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('bull','batch')),
  value text not null check (length(trim(value)) between 1 and 120),
  normalized_value text not null check (normalized_value = lower(trim(normalized_value))),
  created_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now(),
  constraint ib_suggestion_suppressions_kind_normalized_key unique (kind, normalized_value)
);

create index if not exists ib_suggestion_suppressions_kind_idx
  on public.ib_suggestion_suppressions(kind);

alter table public.ib_suggestion_suppressions enable row level security;

revoke all on public.ib_suggestion_suppressions from anon, public;
grant select, insert on public.ib_suggestion_suppressions to authenticated;

drop policy if exists ib_suggestion_suppressions_read_approved on public.ib_suggestion_suppressions;
create policy ib_suggestion_suppressions_read_approved
  on public.ib_suggestion_suppressions
  for select to authenticated
  using (
    exists (
      select 1 from public.profiles p
       where p.id = auth.uid()
         and p.approval_status = 'APPROVED'
         and p.role in ('SUPERADMIN','ADMIN','PETUGAS','PETERNAK')
    )
  );

drop policy if exists ib_suggestion_suppressions_insert_staff on public.ib_suggestion_suppressions;
create policy ib_suggestion_suppressions_insert_staff
  on public.ib_suggestion_suppressions
  for insert to authenticated
  with check (
    created_by = auth.uid()
    and exists (
      select 1 from public.profiles p
       where p.id = auth.uid()
         and p.approval_status = 'APPROVED'
         and p.role in ('SUPERADMIN','ADMIN','PETUGAS')
    )
  );

comment on table public.ib_suggestion_suppressions is
  'Global soft suppression list for Bull/Batch autocomplete. Never deletes or updates historical inseminations.';
