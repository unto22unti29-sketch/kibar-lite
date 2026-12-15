-- KIBAR Lite 8.0: isolated QA IB storage. No writes to operational animals/inseminations.
create table if not exists public.kibar_qa_ib_records (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references auth.users(id) on delete restrict,
  payload jsonb not null check (jsonb_typeof(payload) = 'object'),
  created_at timestamptz not null default now()
);
create index if not exists kibar_qa_ib_records_actor_created_idx
  on public.kibar_qa_ib_records (created_by, created_at desc);
alter table public.kibar_qa_ib_records enable row level security;
revoke all on table public.kibar_qa_ib_records from anon, authenticated;

create or replace function public.kibar_qa_create_ib(p_ib jsonb)
returns table(qa_id uuid, created_at timestamptz)
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare v_uid uuid := auth.uid(); v_profile public.profiles%rowtype; v_id uuid; v_created timestamptz;
begin
  if v_uid is null then raise exception 'Autentikasi diperlukan.' using errcode='42501'; end if;
  select * into v_profile from public.profiles
   where id=v_uid and approval_status='APPROVED'::public.kibar_approval_status
     and role=any(array['SUPERADMIN'::public.kibar_role,'ADMIN'::public.kibar_role,'PETUGAS'::public.kibar_role]);
  if not found then raise exception 'Akun tidak memiliki izin mencatat IB QA.' using errcode='42501'; end if;
  if jsonb_typeof(p_ib)<>'object'
    or nullif(trim(p_ib->>'ib_date'),'') is null
    or nullif(trim(p_ib->>'district'),'') is null
    or nullif(trim(p_ib->>'village'),'') is null
    or nullif(trim(p_ib->>'farmer_name'),'') is null
    or nullif(trim(p_ib->>'animal_name'),'') is null
    or nullif(trim(p_ib->>'dam_type'),'') is null
    or nullif(trim(p_ib->>'dam_age_years'),'') is null
  then raise exception 'Data IB QA wajib belum lengkap.' using errcode='22023'; end if;
  insert into public.kibar_qa_ib_records(created_by,payload)
  values(v_uid, p_ib - 'created_by' - 'farmer_profile_id')
  returning id, public.kibar_qa_ib_records.created_at into v_id,v_created;
  return query select v_id,v_created;
end; $$;

create or replace function public.kibar_qa_list_ib(p_limit integer default 50)
returns table(qa_id uuid, payload jsonb, created_at timestamptz)
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare v_uid uuid := auth.uid(); v_profile public.profiles%rowtype;
begin
  if v_uid is null then raise exception 'Autentikasi diperlukan.' using errcode='42501'; end if;
  select * into v_profile from public.profiles
   where id=v_uid and approval_status='APPROVED'::public.kibar_approval_status
     and role=any(array['SUPERADMIN'::public.kibar_role,'ADMIN'::public.kibar_role,'PETUGAS'::public.kibar_role]);
  if not found then raise exception 'Akun tidak memiliki izin melihat Riwayat IB QA.' using errcode='42501'; end if;
  return query
   select q.id,q.payload,q.created_at from public.kibar_qa_ib_records q
   where (v_profile.role in ('SUPERADMIN'::public.kibar_role,'ADMIN'::public.kibar_role) or q.created_by=v_uid)
   order by q.created_at desc limit greatest(1,least(coalesce(p_limit,50),100));
end; $$;

revoke all on function public.kibar_qa_create_ib(jsonb) from public, anon;
revoke all on function public.kibar_qa_list_ib(integer) from public, anon;
grant execute on function public.kibar_qa_create_ib(jsonb) to authenticated;
grant execute on function public.kibar_qa_list_ib(integer) to authenticated;
