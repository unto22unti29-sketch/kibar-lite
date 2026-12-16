-- KIBAR Lite 8.0 demo isolation — PROPOSAL ONLY
-- DO NOT APPLY TO ANY DATABASE WITHOUT PROJECT OWNER APPROVAL.
-- Target: existing Supabase project, additive isolated schema, no operational-table changes.
-- This file is intentionally not in supabase/migrations/.

begin;

create schema if not exists kibar_demo;
revoke all on schema kibar_demo from public, anon, authenticated;
grant usage on schema kibar_demo to postgres;

create table if not exists kibar_demo.memberships (
  tenant_id uuid not null,
  user_id uuid not null references auth.users(id) on delete cascade,
  demo_role text not null check (demo_role in ('ADMIN','PETUGAS')),
  is_active boolean not null default true,
  expires_at timestamptz not null,
  created_at timestamptz not null default now(),
  primary key (tenant_id, user_id)
);

create table if not exists kibar_demo.animals (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  created_by uuid not null references auth.users(id),
  farmer_name text not null,
  animal_name text not null,
  district text not null,
  village text not null,
  dam_type text,
  created_at timestamptz not null default now(),
  unique (tenant_id, id),
  foreign key (tenant_id, created_by)
    references kibar_demo.memberships(tenant_id, user_id)
);

create table if not exists kibar_demo.ib_records (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  animal_id uuid not null,
  created_by uuid not null references auth.users(id),
  ib_date date not null,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique (tenant_id, id),
  foreign key (tenant_id, animal_id)
    references kibar_demo.animals(tenant_id, id),
  foreign key (tenant_id, created_by)
    references kibar_demo.memberships(tenant_id, user_id)
);

create table if not exists kibar_demo.pkb_records (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  ib_id uuid not null,
  created_by uuid not null references auth.users(id),
  exam_date date not null,
  status text not null check (status in ('POSITIF','NEGATIF')),
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  foreign key (tenant_id, ib_id)
    references kibar_demo.ib_records(tenant_id, id) on delete restrict,
  foreign key (tenant_id, created_by)
    references kibar_demo.memberships(tenant_id, user_id)
);

create table if not exists kibar_demo.birth_records (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  ib_id uuid not null,
  created_by uuid not null references auth.users(id),
  birth_date date not null,
  calf_sex text not null check (calf_sex in ('JANTAN','BETINA')),
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique (tenant_id, ib_id),
  foreign key (tenant_id, ib_id)
    references kibar_demo.ib_records(tenant_id, id) on delete restrict,
  foreign key (tenant_id, created_by)
    references kibar_demo.memberships(tenant_id, user_id)
);

alter table kibar_demo.memberships enable row level security;
alter table kibar_demo.animals enable row level security;
alter table kibar_demo.ib_records enable row level security;
alter table kibar_demo.pkb_records enable row level security;
alter table kibar_demo.birth_records enable row level security;

-- No client-facing table grants or RLS policies. Browser access must use narrow
-- public RPC functions that validate auth.uid(), active membership, expiry,
-- tenant_id, role, parent-record tenant and creator ownership on every call.
revoke all on all tables in schema kibar_demo from public, anon, authenticated;
revoke all on all sequences in schema kibar_demo from public, anon, authenticated;

-- Required indexes for tenant-scoped lookups and auditability.
create index if not exists demo_animals_tenant_created_idx
  on kibar_demo.animals(tenant_id, created_at desc);
create index if not exists demo_ib_tenant_date_idx
  on kibar_demo.ib_records(tenant_id, ib_date desc);
create index if not exists demo_pkb_tenant_ib_idx
  on kibar_demo.pkb_records(tenant_id, ib_id, exam_date desc);
create index if not exists demo_birth_tenant_date_idx
  on kibar_demo.birth_records(tenant_id, birth_date desc);

commit;

-- Required before any account activation (not included in this schema-only proposal):
-- 1. Add public SECURITY DEFINER RPCs with fixed search_path and schema-qualified names.
-- 2. Resolve tenant + demo_role exclusively from memberships where user_id=auth.uid(),
--    is_active=true and expires_at>now(); never accept tenant/role from client input.
-- 3. For PETUGAS, restrict parent IB/animal operations to created_by=auth.uid().
--    ADMIN may see records within the same tenant only.
-- 4. Validate each parent row belongs to the same tenant before INSERT.
-- 5. Revoke EXECUTE from PUBLIC/anon and grant only the specific RPCs to authenticated.
-- 6. Add negative tests for cross-tenant reads/writes, expired membership, disabled user,
--    missing auth, role escalation, foreign parent IDs and direct REST table access.
-- 7. Add audit logging and demo expiry cleanup after retention policy is approved.
--
-- Rollback proposal (only after an approved deployment and after confirming no demo data):
-- DROP SCHEMA kibar_demo CASCADE;
-- This rollback is destructive to demo data and must never be automated.
