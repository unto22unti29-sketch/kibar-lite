-- Disposable PostgreSQL fixture for persisted reminder migration tests.
-- Mirrors only the active operational columns/relations needed by this migration.

create extension if not exists pgcrypto;

do $$ begin create role anon nologin; exception when duplicate_object then null; end $$;
do $$ begin create role authenticated nologin; exception when duplicate_object then null; end $$;
do $$ begin create role service_role nologin bypassrls; exception when duplicate_object then null; end $$;

create schema if not exists auth;
create schema if not exists private;

create or replace function auth.uid()
returns uuid
language sql
stable
as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;

create type public.kibar_role as enum ('ADMIN','SUPERADMIN','PETUGAS','PETERNAK');
create type public.kibar_approval_status as enum ('PENDING','APPROVED','REJECTED');
create type public.kibar_pkb_status as enum ('POSITIF','NEGATIF');

create table public.profiles (
  id uuid primary key,
  role public.kibar_role not null,
  approval_status public.kibar_approval_status not null
);

create table public.inseminations (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null,
  farmer_profile_id uuid,
  animal_id uuid,
  ib_date date not null,
  animal_name text not null,
  farmer_name text not null,
  district text not null,
  village text not null,
  dam_type text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.pkb_records (
  id uuid primary key default gen_random_uuid(),
  insemination_id uuid not null references public.inseminations(id) on delete cascade,
  created_by uuid,
  exam_date date not null,
  status public.kibar_pkb_status not null,
  is_automatic boolean not null default false,
  is_superseded boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.birth_records (
  id uuid primary key default gen_random_uuid(),
  insemination_id uuid not null references public.inseminations(id) on delete cascade,
  created_by uuid,
  birth_date date not null,
  is_automatic boolean not null default false,
  is_superseded boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.inseminations enable row level security;

create policy fixture_inseminations_read_scope
on public.inseminations
for select to authenticated
using (
  exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.approval_status = 'APPROVED'::public.kibar_approval_status
      and (
        p.role in ('ADMIN'::public.kibar_role, 'SUPERADMIN'::public.kibar_role)
        or (p.role = 'PETUGAS'::public.kibar_role and inseminations.created_by = (select auth.uid()))
        or (p.role = 'PETERNAK'::public.kibar_role and inseminations.farmer_profile_id = (select auth.uid()))
      )
  )
);

grant usage on schema public, auth, private to anon, authenticated, service_role;
grant execute on function auth.uid() to anon, authenticated, service_role;
grant select on public.profiles, public.inseminations to authenticated, service_role;
grant all on public.inseminations, public.pkb_records, public.birth_records, public.profiles to service_role;
