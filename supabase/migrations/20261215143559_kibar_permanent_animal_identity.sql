-- KIBAR Lite: permanent animal identity (expand-only, safe rollout)
-- Applied to Supabase project ulrkpktdtchsrcdoevum as migration 20261215143559.
-- Expand-only rollout: existing operational records are retained; no historical auto-linking.
-- Existing IB rows intentionally remain animal_id NULL. No historical auto-linking
-- is performed because matching names/location are not proof of animal identity.

create table if not exists public.animals (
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

alter table public.inseminations
  add column if not exists animal_id uuid;

do $migration$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'inseminations_animal_id_fkey'
      and conrelid = 'public.inseminations'::regclass
  ) then
    alter table public.inseminations
      add constraint inseminations_animal_id_fkey
      foreign key (animal_id) references public.animals(id) on delete restrict;
  end if;
end
$migration$;

create index if not exists animals_created_by_idx on public.animals(created_by);
create index if not exists animals_farmer_profile_id_idx on public.animals(farmer_profile_id);
create index if not exists inseminations_animal_id_ib_date_idx
  on public.inseminations(animal_id, ib_date desc)
  where animal_id is not null;

alter table public.animals enable row level security;
grant select, insert, update on public.animals to authenticated;

drop policy if exists animals_staff_insert on public.animals;
create policy animals_staff_insert on public.animals
for insert to authenticated
with check (
  created_by = (select auth.uid())
  and exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.approval_status = 'APPROVED'::public.kibar_approval_status
      and p.role = any(array[
        'SUPERADMIN'::public.kibar_role,
        'ADMIN'::public.kibar_role,
        'PETUGAS'::public.kibar_role
      ])
  )
);

drop policy if exists animals_staff_read on public.animals;
create policy animals_staff_read on public.animals
for select to authenticated
using (
  exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.approval_status = 'APPROVED'::public.kibar_approval_status
      and (
        p.role = any(array['SUPERADMIN'::public.kibar_role,'ADMIN'::public.kibar_role])
        or (p.role = 'PETUGAS'::public.kibar_role and animals.created_by = (select auth.uid()))
        or (p.role = 'PETERNAK'::public.kibar_role and animals.farmer_profile_id = (select auth.uid()))
      )
  )
);

drop policy if exists animals_staff_update on public.animals;
create policy animals_staff_update on public.animals
for update to authenticated
using (
  exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.approval_status = 'APPROVED'::public.kibar_approval_status
      and (
        p.role = any(array['SUPERADMIN'::public.kibar_role,'ADMIN'::public.kibar_role])
        or (p.role = 'PETUGAS'::public.kibar_role and animals.created_by = (select auth.uid()))
      )
  )
)
with check (
  exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.approval_status = 'APPROVED'::public.kibar_approval_status
      and (
        p.role = any(array['SUPERADMIN'::public.kibar_role,'ADMIN'::public.kibar_role])
        or (p.role = 'PETUGAS'::public.kibar_role and animals.created_by = (select auth.uid()))
      )
  )
);

-- Transactional creation: first IB creates its parent animal and child IB atomically.
-- A repeat IB passes the existing p_animal_id and reuses that identity.
create or replace function public.kibar_create_animal_ib(
  p_ib jsonb,
  p_animal_id uuid default null
)
returns table(animal_id uuid, insemination_id uuid)
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
declare
  v_uid uuid := auth.uid();
  v_profile public.profiles%rowtype;
  v_animal_id uuid;
  v_ib_id uuid;
begin
  if v_uid is null then
    raise exception 'Autentikasi diperlukan.' using errcode = '42501';
  end if;

  select * into v_profile
  from public.profiles
  where id = v_uid
    and approval_status = 'APPROVED'::public.kibar_approval_status
    and role = any(array[
      'SUPERADMIN'::public.kibar_role,
      'ADMIN'::public.kibar_role,
      'PETUGAS'::public.kibar_role
    ]);

  if not found then
    raise exception 'Akun tidak memiliki izin mencatat IB.' using errcode = '42501';
  end if;

  if jsonb_typeof(p_ib) <> 'object'
     or nullif(trim(p_ib->>'ib_date'), '') is null
     or nullif(trim(p_ib->>'district'), '') is null
     or nullif(trim(p_ib->>'village'), '') is null
     or nullif(trim(p_ib->>'farmer_name'), '') is null
     or nullif(trim(p_ib->>'animal_name'), '') is null
     or nullif(trim(p_ib->>'dam_type'), '') is null then
    raise exception 'Data IB wajib belum lengkap.' using errcode = '22023';
  end if;

  if p_animal_id is null then
    insert into public.animals (
      created_by, farmer_profile_id, farmer_name, animal_name,
      district, village, dam_type
    ) values (
      v_uid, null, trim(p_ib->>'farmer_name'), trim(p_ib->>'animal_name'),
      trim(p_ib->>'district'), trim(p_ib->>'village'), nullif(trim(p_ib->>'dam_type'), '')
    )
    returning id into v_animal_id;
  else
    select a.id into v_animal_id
    from public.animals a
    where a.id = p_animal_id
      and (
        v_profile.role in ('ADMIN'::public.kibar_role, 'SUPERADMIN'::public.kibar_role)
        or a.created_by = v_uid
      )
      and lower(trim(a.farmer_name)) = lower(trim(p_ib->>'farmer_name'))
      and lower(trim(a.animal_name)) = lower(trim(p_ib->>'animal_name'))
      and lower(trim(a.district)) = lower(trim(p_ib->>'district'))
      and lower(trim(a.village)) = lower(trim(p_ib->>'village'))
      and coalesce(lower(trim(a.dam_type)), '') = coalesce(lower(trim(p_ib->>'dam_type')), '');

    if v_animal_id is null then
      raise exception 'Identitas ternak tidak ditemukan, tidak dapat diakses, atau data identitas tidak cocok.' using errcode = '42501';
    end if;
  end if;

  insert into public.inseminations (
    animal_id, created_by, farmer_profile_id, ib_date, district, village,
    farmer_name, animal_name, dam_type, dam_age_years, bull, batch
  ) values (
    v_animal_id, v_uid, null, (p_ib->>'ib_date')::date,
    trim(p_ib->>'district'), trim(p_ib->>'village'),
    trim(p_ib->>'farmer_name'), trim(p_ib->>'animal_name'),
    nullif(trim(p_ib->>'dam_type'), ''),
    nullif(p_ib->>'dam_age_years', '')::numeric,
    nullif(trim(p_ib->>'bull'), ''),
    nullif(trim(p_ib->>'batch'), '')
  )
  returning id into v_ib_id;

  return query select v_animal_id, v_ib_id;
end;
$function$;

revoke all on function public.kibar_create_animal_ib(jsonb, uuid) from public;
grant execute on function public.kibar_create_animal_ib(jsonb, uuid) to authenticated;

comment on table public.animals is
  'Permanent animal identity. Legacy inseminations remain unassigned until manually reconciled.';
comment on column public.inseminations.animal_id is
  'Nullable permanent animal identity; NULL denotes legacy/unreconciled IB.';
