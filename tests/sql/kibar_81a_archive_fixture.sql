-- Minimal isolated schema for KIBAR 8.1A archive/restore integration tests.
create role anon;
create role authenticated;
create schema auth;
create or replace function auth.uid() returns uuid
language sql stable
as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;

create table public.profiles (
  id uuid primary key,
  role text not null,
  approval_status text not null
);
create table public.animals (
  id uuid primary key,
  created_by uuid not null,
  farmer_profile_id uuid,
  farmer_name text not null,
  animal_name text not null,
  district text not null,
  village text not null,
  dam_type text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.inseminations (
  id uuid primary key,
  animal_id uuid,
  animal_name text not null,
  farmer_name text not null,
  district text not null,
  village text not null,
  dam_type text,
  created_by uuid not null,
  ib_date date not null,
  created_at timestamptz not null default now()
);
create table public.pkb_records (
  id uuid primary key,
  insemination_id uuid not null references public.inseminations(id) on delete cascade,
  created_by uuid,
  exam_date date not null,
  created_at timestamptz not null default now(),
  status text not null default 'POSITIF',
  pregnancy_age_months numeric,
  is_automatic boolean not null default false
);
create table public.birth_records (
  id uuid primary key,
  insemination_id uuid not null references public.inseminations(id) on delete cascade,
  created_by uuid,
  birth_date date not null,
  created_at timestamptz not null default now(),
  calf_name text
);
create table public.kibar_spam_items (
  id uuid primary key default gen_random_uuid(),
  entity_type text not null,
  entity_id uuid not null,
  original_created_by uuid,
  moved_by uuid not null,
  moved_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '7 days'),
  payload jsonb not null,
  restored_at timestamptz,
  restored_by uuid
);
create table public.kibar_audit_logs (
  id bigserial primary key,
  actor_id uuid,
  entity_type text not null,
  entity_id uuid not null,
  action text not null,
  old_values jsonb,
  new_values jsonb,
  source text not null,
  created_at timestamptz not null default now()
);
