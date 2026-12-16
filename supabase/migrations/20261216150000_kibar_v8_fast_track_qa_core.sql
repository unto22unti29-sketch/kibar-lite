-- KIBAR Lite 8.0 Fast Track: isolated QA transactional core.
-- Staging project only. No operational tables or production rows are referenced.
begin;

create extension if not exists pgcrypto with schema extensions;

do $$ begin
  create type public.kibar_role as enum ('ADMIN','PETUGAS','PETERNAK','SUPERADMIN');
exception when duplicate_object then null; end $$;
do $$ begin
  create type public.kibar_approval_status as enum ('PENDING','APPROVED','REJECTED');
exception when duplicate_object then null; end $$;
do $$ begin
  create type public.kibar_pkb_status as enum ('POSITIF','NEGATIF');
exception when duplicate_object then null; end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  phone text not null unique,
  full_name text not null,
  role public.kibar_role,
  requested_role public.kibar_role not null default 'PETERNAK'::public.kibar_role,
  approval_status public.kibar_approval_status not null default 'PENDING',
  created_at timestamptz not null default now(),
  approved_at timestamptz,
  approved_by uuid references public.profiles(id) on delete set null,
  work_district text
);

create table if not exists public.kibar_qa_animals (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references public.profiles(id) on delete restrict,
  farmer_name text not null,
  animal_name text not null,
  district text not null,
  village text not null,
  dam_type text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.kibar_qa_ib_records (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references public.profiles(id) on delete restrict,
  qa_animal_id uuid not null references public.kibar_qa_animals(id) on delete restrict,
  payload jsonb not null check (jsonb_typeof(payload)='object'),
  created_at timestamptz not null default now()
);

create table if not exists public.kibar_qa_pkb_records (
  id uuid primary key default gen_random_uuid(),
  qa_ib_id uuid not null references public.kibar_qa_ib_records(id) on delete restrict,
  created_by uuid not null references public.profiles(id) on delete restrict,
  payload jsonb not null check (jsonb_typeof(payload)='object'),
  created_at timestamptz not null default now()
);

create table if not exists public.kibar_qa_birth_records (
  id uuid primary key default gen_random_uuid(),
  qa_ib_id uuid not null references public.kibar_qa_ib_records(id) on delete restrict,
  created_by uuid not null references public.profiles(id) on delete restrict,
  payload jsonb not null check (jsonb_typeof(payload)='object'),
  created_at timestamptz not null default now(),
  mother_qa_animal_id uuid references public.kibar_qa_animals(id) on delete restrict,
  calf_qa_animal_id uuid references public.kibar_qa_animals(id) on delete restrict
);

create table if not exists public.kibar_qa_animal_parentage (
  id uuid primary key default gen_random_uuid(),
  mother_qa_animal_id uuid not null references public.kibar_qa_animals(id) on delete restrict,
  calf_qa_animal_id uuid not null references public.kibar_qa_animals(id) on delete restrict,
  qa_birth_record_id uuid not null unique references public.kibar_qa_birth_records(id) on delete restrict,
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  constraint kibar_qa_parentage_not_self check (mother_qa_animal_id <> calf_qa_animal_id),
  constraint kibar_qa_parentage_unique_pair unique (mother_qa_animal_id,calf_qa_animal_id)
);

create index if not exists kibar_qa_ib_actor_idx on public.kibar_qa_ib_records(created_by,created_at desc);
create index if not exists kibar_qa_pkb_ib_idx on public.kibar_qa_pkb_records(qa_ib_id,created_at desc);
create index if not exists kibar_qa_birth_ib_idx on public.kibar_qa_birth_records(qa_ib_id,created_at desc);
create index if not exists kibar_qa_animal_actor_idx on public.kibar_qa_animals(created_by,created_at desc);
create index if not exists kibar_qa_parentage_mother_idx on public.kibar_qa_animal_parentage(mother_qa_animal_id);
create index if not exists kibar_qa_parentage_calf_idx on public.kibar_qa_animal_parentage(calf_qa_animal_id);

alter table public.profiles enable row level security;
alter table public.kibar_qa_animals enable row level security;
alter table public.kibar_qa_ib_records enable row level security;
alter table public.kibar_qa_pkb_records enable row level security;
alter table public.kibar_qa_birth_records enable row level security;
alter table public.kibar_qa_animal_parentage enable row level security;

revoke all on public.profiles,public.kibar_qa_animals,public.kibar_qa_ib_records,
 public.kibar_qa_pkb_records,public.kibar_qa_birth_records,public.kibar_qa_animal_parentage
 from public,anon,authenticated;
grant select on public.profiles to authenticated;

create or replace function public.kibar_qa_actor_role()
returns public.kibar_role
language sql stable security definer set search_path=public,pg_temp
as $$
 select p.role from public.profiles p
 where p.id=auth.uid() and p.approval_status='APPROVED'::public.kibar_approval_status
   and p.role in ('SUPERADMIN'::public.kibar_role,'ADMIN'::public.kibar_role,'PETUGAS'::public.kibar_role)
$$;

create or replace function public.kibar_qa_list_animals(p_limit integer default 200)
returns table(qa_animal_id uuid,animal_name text,farmer_name text,district text,village text,dam_type text,created_at timestamptz)
language plpgsql security definer set search_path=public,pg_temp
as $$
declare v_role public.kibar_role:=public.kibar_qa_actor_role(); v_uid uuid:=auth.uid();
begin
 if v_role is null then raise exception 'Akses ditolak.' using errcode='42501'; end if;
 return query select a.id,a.animal_name,a.farmer_name,a.district,a.village,a.dam_type,a.created_at
 from public.kibar_qa_animals a
 where v_role in ('ADMIN'::public.kibar_role,'SUPERADMIN'::public.kibar_role) or a.created_by=v_uid
 order by a.animal_name limit greatest(1,least(coalesce(p_limit,200),1000));
end $$;

create or replace function public.kibar_qa_create_ib_v2(p_ib jsonb,p_qa_animal_id uuid default null)
returns table(qa_animal_id uuid,qa_id uuid,created_at timestamptz)
language plpgsql security definer set search_path=public,pg_temp
as $$
declare v_uid uuid:=auth.uid(); v_role public.kibar_role:=public.kibar_qa_actor_role(); v_animal uuid; v_ib uuid; v_created timestamptz;
begin
 if v_role is null then raise exception 'Akses ditolak.' using errcode='42501'; end if;
 if jsonb_typeof(p_ib)<>'object' or nullif(trim(p_ib->>'ib_date'),'') is null
 or nullif(trim(p_ib->>'district'),'') is null or nullif(trim(p_ib->>'village'),'') is null
 or nullif(trim(p_ib->>'farmer_name'),'') is null or nullif(trim(p_ib->>'animal_name'),'') is null
 or nullif(trim(p_ib->>'dam_type'),'') is null or nullif(trim(p_ib->>'dam_age_years'),'') is null
 then raise exception 'Data IB QA wajib belum lengkap.' using errcode='22023'; end if;
 if p_qa_animal_id is null then
  insert into public.kibar_qa_animals(created_by,farmer_name,animal_name,district,village,dam_type)
  values(v_uid,trim(p_ib->>'farmer_name'),trim(p_ib->>'animal_name'),trim(p_ib->>'district'),trim(p_ib->>'village'),trim(p_ib->>'dam_type'))
  returning id into v_animal;
 else
  select a.id into v_animal from public.kibar_qa_animals a where a.id=p_qa_animal_id
   and (v_role in ('ADMIN'::public.kibar_role,'SUPERADMIN'::public.kibar_role) or a.created_by=v_uid);
  if v_animal is null then raise exception 'Identitas QA tidak ditemukan atau tidak dapat diakses.' using errcode='42501'; end if;
 end if;
 insert into public.kibar_qa_ib_records(created_by,qa_animal_id,payload)
 values(v_uid,v_animal,p_ib-'created_by'-'farmer_profile_id')
 returning id,kibar_qa_ib_records.created_at into v_ib,v_created;
 return query select v_animal,v_ib,v_created;
end $$;

create or replace function public.kibar_qa_list_ib(p_limit integer default 50)
returns table(qa_id uuid,payload jsonb,created_at timestamptz)
language plpgsql security definer set search_path=public,pg_temp
as $$
declare v_uid uuid:=auth.uid(); v_role public.kibar_role:=public.kibar_qa_actor_role();
begin
 if v_role is null then raise exception 'Akses ditolak.' using errcode='42501'; end if;
 return query select q.id,q.payload,q.created_at from public.kibar_qa_ib_records q
 where v_role in ('ADMIN'::public.kibar_role,'SUPERADMIN'::public.kibar_role) or q.created_by=v_uid
 order by q.created_at desc limit greatest(1,least(coalesce(p_limit,50),500));
end $$;

create or replace function public.kibar_qa_create_pkb(p_qa_ib_id uuid,p_payload jsonb)
returns table(qa_id uuid)
language plpgsql security definer set search_path=public,pg_temp
as $$
declare v_uid uuid:=auth.uid(); v_role public.kibar_role:=public.kibar_qa_actor_role(); v_new uuid;
begin
 if v_role is null then raise exception 'Akses ditolak.' using errcode='42501'; end if;
 if jsonb_typeof(p_payload)<>'object' or nullif(trim(p_payload->>'exam_date'),'') is null
 or coalesce(p_payload->>'status','') not in ('POSITIF','NEGATIF') then raise exception 'Payload PKB tidak valid.' using errcode='22023'; end if;
 if not exists(select 1 from public.kibar_qa_ib_records q where q.id=p_qa_ib_id
   and (v_role in ('ADMIN'::public.kibar_role,'SUPERADMIN'::public.kibar_role) or q.created_by=v_uid))
 then raise exception 'Data IB QA tidak ditemukan atau tidak dapat diakses.' using errcode='42501'; end if;
 insert into public.kibar_qa_pkb_records(qa_ib_id,created_by,payload)
 values(p_qa_ib_id,v_uid,p_payload-'created_by') returning id into v_new;
 return query select v_new;
end $$;

create or replace function public.kibar_qa_list_pkb(p_limit integer default 100)
returns table(qa_id uuid,qa_ib_id uuid,payload jsonb,created_at timestamptz)
language plpgsql security definer set search_path=public,pg_temp
as $$
declare v_uid uuid:=auth.uid(); v_role public.kibar_role:=public.kibar_qa_actor_role();
begin
 if v_role is null then raise exception 'Akses ditolak.' using errcode='42501'; end if;
 return query select p.id,p.qa_ib_id,p.payload,p.created_at from public.kibar_qa_pkb_records p
 where v_role in ('ADMIN'::public.kibar_role,'SUPERADMIN'::public.kibar_role) or p.created_by=v_uid
 order by p.created_at desc limit greatest(1,least(coalesce(p_limit,100),500));
end $$;

create or replace function public.kibar_qa_create_birth(p_qa_ib_id uuid,p_payload jsonb)
returns table(qa_id uuid)
language plpgsql security definer set search_path=public,pg_temp
as $$
declare v_uid uuid:=auth.uid(); v_role public.kibar_role:=public.kibar_qa_actor_role(); v_new uuid;
begin
 if v_role is null then raise exception 'Akses ditolak.' using errcode='42501'; end if;
 if jsonb_typeof(p_payload)<>'object' or nullif(trim(p_payload->>'birth_date'),'') is null
 or nullif(trim(p_payload->>'calf_name'),'') is null or coalesce(p_payload->>'calf_sex','') not in ('JANTAN','BETINA')
 then raise exception 'Payload Kelahiran tidak valid.' using errcode='22023'; end if;
 if not exists(select 1 from public.kibar_qa_ib_records q where q.id=p_qa_ib_id
   and (v_role in ('ADMIN'::public.kibar_role,'SUPERADMIN'::public.kibar_role) or q.created_by=v_uid))
 then raise exception 'Data IB QA tidak ditemukan atau tidak dapat diakses.' using errcode='42501'; end if;
 insert into public.kibar_qa_birth_records(qa_ib_id,created_by,payload)
 values(p_qa_ib_id,v_uid,p_payload-'created_by') returning id into v_new;
 return query select v_new;
end $$;

create or replace function public.kibar_qa_list_birth(p_limit integer default 100)
returns table(qa_id uuid,qa_ib_id uuid,payload jsonb,created_at timestamptz)
language plpgsql security definer set search_path=public,pg_temp
as $$
declare v_uid uuid:=auth.uid(); v_role public.kibar_role:=public.kibar_qa_actor_role();
begin
 if v_role is null then raise exception 'Akses ditolak.' using errcode='42501'; end if;
 return query select b.id,b.qa_ib_id,b.payload,b.created_at from public.kibar_qa_birth_records b
 where v_role in ('ADMIN'::public.kibar_role,'SUPERADMIN'::public.kibar_role) or b.created_by=v_uid
 order by b.created_at desc limit greatest(1,least(coalesce(p_limit,100),500));
end $$;

create or replace function public.kibar_qa_confirm_birth(p_qa_birth_id uuid)
returns table(qa_birth_id uuid,calf_qa_animal_id uuid)
language plpgsql security definer set search_path=public,pg_temp
as $$
declare v_uid uuid:=auth.uid(); v_role public.kibar_role:=public.kibar_qa_actor_role();
 v_birth public.kibar_qa_birth_records%rowtype; v_ib public.kibar_qa_ib_records%rowtype; v_calf uuid; v_payload jsonb;
begin
 if v_role is null then raise exception 'Akses ditolak.' using errcode='42501'; end if;
 select * into v_birth from public.kibar_qa_birth_records b where b.id=p_qa_birth_id
 and (v_role in ('ADMIN'::public.kibar_role,'SUPERADMIN'::public.kibar_role) or b.created_by=v_uid) for update;
 if not found then raise exception 'Catatan Kelahiran QA tidak ditemukan.' using errcode='42501'; end if;
 if v_birth.calf_qa_animal_id is not null then return query select v_birth.id,v_birth.calf_qa_animal_id; return; end if;
 select * into v_ib from public.kibar_qa_ib_records where id=v_birth.qa_ib_id;
 if not found then raise exception 'IB QA induk tidak ditemukan.' using errcode='23503'; end if;
 v_payload:=jsonb_set(v_birth.payload,'{confirmation_status}','"TERKONFIRMASI"'::jsonb,true);
 insert into public.kibar_qa_animals(created_by,farmer_name,animal_name,district,village,dam_type)
 select v_uid,a.farmer_name,trim(v_payload->>'calf_name'),a.district,a.village,a.dam_type
 from public.kibar_qa_animals a where a.id=v_ib.qa_animal_id returning id into v_calf;
 if v_calf is null then raise exception 'Identitas induk QA tidak ditemukan.' using errcode='23503'; end if;
 update public.kibar_qa_birth_records set payload=v_payload,mother_qa_animal_id=v_ib.qa_animal_id,calf_qa_animal_id=v_calf
 where id=v_birth.id;
 insert into public.kibar_qa_animal_parentage(mother_qa_animal_id,calf_qa_animal_id,qa_birth_record_id,created_by)
 values(v_ib.qa_animal_id,v_calf,v_birth.id,v_uid);
 return query select v_birth.id,v_calf;
end $$;

revoke all on function public.kibar_qa_actor_role() from public,anon;
revoke all on function public.kibar_qa_list_animals(integer) from public,anon;
revoke all on function public.kibar_qa_create_ib_v2(jsonb,uuid) from public,anon;
revoke all on function public.kibar_qa_list_ib(integer) from public,anon;
revoke all on function public.kibar_qa_create_pkb(uuid,jsonb) from public,anon;
revoke all on function public.kibar_qa_list_pkb(integer) from public,anon;
revoke all on function public.kibar_qa_create_birth(uuid,jsonb) from public,anon;
revoke all on function public.kibar_qa_list_birth(integer) from public,anon;
revoke all on function public.kibar_qa_confirm_birth(uuid) from public,anon;
grant execute on function public.kibar_qa_list_animals(integer),public.kibar_qa_create_ib_v2(jsonb,uuid),
 public.kibar_qa_list_ib(integer),public.kibar_qa_create_pkb(uuid,jsonb),public.kibar_qa_list_pkb(integer),
 public.kibar_qa_create_birth(uuid,jsonb),public.kibar_qa_list_birth(integer),public.kibar_qa_confirm_birth(uuid)
 to authenticated;

commit;
