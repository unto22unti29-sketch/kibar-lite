-- Isolated PostgreSQL fixture approximating the existing KIBAR schema.
-- This is disposable CI data only; it never connects to Supabase.
create role anon nologin;
create role authenticated nologin;
create schema auth;
create type public.kibar_role as enum ('SUPERADMIN','ADMIN','PETUGAS','PETERNAK');
create type public.kibar_approval_status as enum ('PENDING','APPROVED','REJECTED');
create type public.kibar_pkb_status as enum ('POSITIF','NEGATIF');
create table public.profiles (
  id uuid primary key,
  role public.kibar_role,
  approval_status public.kibar_approval_status not null default 'PENDING'
);
create function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
create table public.animals (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references public.profiles(id) on delete restrict,
  farmer_profile_id uuid references public.profiles(id) on delete restrict,
  farmer_name text not null,
  animal_name text not null,
  district text not null,
  village text not null,
  dam_type text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.inseminations (
  id uuid primary key default gen_random_uuid(),
  animal_id uuid references public.animals(id) on delete restrict,
  created_by uuid not null references public.profiles(id),
  farmer_profile_id uuid references public.profiles(id),
  ib_date date not null,
  district text not null,
  village text not null,
  farmer_name text not null,
  animal_name text not null,
  dam_type text,
  dam_age_years numeric,
  bull text,
  batch text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.pkb_records (
  id uuid primary key default gen_random_uuid(),
  insemination_id uuid not null references public.inseminations(id) on delete restrict,
  created_by uuid references public.profiles(id),
  exam_date date not null,
  status public.kibar_pkb_status not null,
  pregnancy_age_months integer,
  is_automatic boolean not null default false,
  created_at timestamptz not null default now()
);
create table public.birth_records (
  id uuid primary key default gen_random_uuid(),
  insemination_id uuid not null references public.inseminations(id) on delete restrict,
  created_by uuid references public.profiles(id),
  birth_date date not null,
  calf_name text,
  calf_age_months integer,
  is_automatic boolean not null default false,
  confirmation_status text not null,
  created_at timestamptz not null default now(),
  confirmed_at timestamptz,
  confirmed_by uuid references public.profiles(id),
  calf_sex text,
  birth_condition text,
  calf_age_days integer not null default 0,
  expected_birth_date date,
  recommended_calf_sex text,
  sex_overridden boolean not null default false
);
grant usage on schema public, auth to authenticated;

-- Isolated QA persistence fixtures for the QA-only genealogy migration.
create table public.kibar_qa_ib_records (
 id uuid primary key default gen_random_uuid(),
 created_by uuid not null references public.profiles(id) on delete restrict,
 payload jsonb not null,
 created_at timestamptz not null default now()
);
create table public.kibar_qa_pkb_records (
 id uuid primary key default gen_random_uuid(),
 qa_ib_id uuid not null references public.kibar_qa_ib_records(id) on delete restrict,
 created_by uuid not null references public.profiles(id) on delete restrict,
 payload jsonb not null,
 created_at timestamptz not null default now()
);
create table public.kibar_qa_birth_records (
 id uuid primary key default gen_random_uuid(),
 qa_ib_id uuid not null references public.kibar_qa_ib_records(id) on delete restrict,
 created_by uuid not null references public.profiles(id) on delete restrict,
 payload jsonb not null,
 created_at timestamptz not null default now()
);
