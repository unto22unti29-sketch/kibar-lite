-- KIBAR Lite: persist the operator-entered insemination sequence number.
-- This migration is reviewed in a development PR only; do not apply to production without backup and approval.
alter table public.inseminations
  add column if not exists ib_sequence integer
  check (ib_sequence is null or ib_sequence >= 1);

-- Admin/Superadmin may create a new IB on behalf of the selected petugas while
-- preserving the original petugas as the data owner. The actor is separately audited.
-- Keep the privilege-escalating implementation in the non-exposed private schema.
create or replace function private.kibar_quick_create_ib_internal(
  p_owner_id uuid,
  p_ib_date date,
  p_district text,
  p_village text,
  p_farmer_name text,
  p_animal_name text,
  p_dam_type text,
  p_dam_age_years numeric,
  p_bull text,
  p_batch text,
  p_ib_sequence integer,
  p_farmer_profile_id uuid default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $quick_ib$
declare
  v_actor public.profiles%rowtype;
  v_owner public.profiles%rowtype;
  v_new_id uuid;
  v_values jsonb;
begin
  select * into v_actor
    from public.profiles
   where id = auth.uid()
     and approval_status = 'APPROVED'::public.kibar_approval_status;

  if not found or v_actor.role not in (
    'PETUGAS'::public.kibar_role,
    'ADMIN'::public.kibar_role,
    'SUPERADMIN'::public.kibar_role
  ) then
    raise exception 'Akun tidak memiliki izin membuat catatan IB.';
  end if;

  if p_owner_id is null then
    raise exception 'Pemilik data petugas wajib ditentukan.';
  end if;

  if v_actor.role = 'PETUGAS'::public.kibar_role then
    if p_owner_id <> v_actor.id then
      raise exception 'Petugas hanya dapat membuat IB untuk data miliknya sendiri.';
    end if;
  else
    select * into v_owner
      from public.profiles
     where id = p_owner_id
       and approval_status = 'APPROVED'::public.kibar_approval_status
       and role in ('PETUGAS'::public.kibar_role, 'ADMIN'::public.kibar_role, 'SUPERADMIN'::public.kibar_role);

    if not found then
      raise exception 'Pemilik data tidak valid atau belum disetujui.';
    end if;
  end if;

  if p_ib_date is null or nullif(btrim(p_district),'') is null
     or nullif(btrim(p_village),'') is null
     or nullif(btrim(p_farmer_name),'') is null
     or nullif(btrim(p_animal_name),'') is null
     or p_ib_sequence is null or p_ib_sequence < 1 then
    raise exception 'Tanggal, identitas ternak, dan nomor IB wajib diisi.';
  end if;

  if p_farmer_profile_id is not null and not exists (
    select 1 from public.profiles farmer
     where farmer.id = p_farmer_profile_id
       and farmer.role = 'PETERNAK'::public.kibar_role
       and farmer.approval_status = 'APPROVED'::public.kibar_approval_status
  ) then
    raise exception 'Profil peternak tidak valid atau belum disetujui.';
  end if;

  if p_dam_age_years is not null and p_dam_age_years < 0 then
    raise exception 'Umur indukan tidak boleh negatif.';
  end if;

  insert into public.inseminations (
    created_by, farmer_profile_id, ib_date, district, village,
    farmer_name, animal_name, dam_type, dam_age_years, bull, batch, ib_sequence
  ) values (
    p_owner_id, p_farmer_profile_id, p_ib_date, btrim(p_district), btrim(p_village),
    btrim(p_farmer_name), btrim(p_animal_name), nullif(btrim(p_dam_type),''),
    p_dam_age_years, nullif(btrim(p_bull),''), nullif(btrim(p_batch),''), p_ib_sequence
  )
  returning id into v_new_id;

  select to_jsonb(i) into v_values
    from public.inseminations i
   where i.id = v_new_id;

  insert into public.kibar_audit_logs
    (actor_id, entity_type, entity_id, action, new_values, source)
  values
    (auth.uid(), 'inseminations', v_new_id, 'QUICK_UPDATE_IB_CREATED', v_values, 'QUICK_UPDATE');

  return v_new_id;
end;
$quick_ib$;

revoke all on function private.kibar_quick_create_ib_internal(
  uuid,date,text,text,text,text,text,numeric,text,text,integer,uuid
) from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.kibar_quick_create_ib_internal(
  uuid,date,text,text,text,text,text,numeric,text,text,integer,uuid
) to authenticated;

-- The public RPC is only an invoker wrapper; the privileged implementation is not exposed.
create or replace function public.kibar_quick_create_ib(
  p_owner_id uuid,
  p_ib_date date,
  p_district text,
  p_village text,
  p_farmer_name text,
  p_animal_name text,
  p_dam_type text,
  p_dam_age_years numeric,
  p_bull text,
  p_batch text,
  p_ib_sequence integer,
  p_farmer_profile_id uuid default null
)
returns uuid
language sql
security invoker
set search_path = ''
as $quick_ib_wrapper$
  select private.kibar_quick_create_ib_internal(
    p_owner_id, p_ib_date, p_district, p_village, p_farmer_name,
    p_animal_name, p_dam_type, p_dam_age_years, p_bull, p_batch,
    p_ib_sequence, p_farmer_profile_id
  );
$quick_ib_wrapper$;
revoke all on function public.kibar_quick_create_ib(
  uuid,date,text,text,text,text,text,numeric,text,text,integer,uuid
) from public, anon;
grant execute on function public.kibar_quick_create_ib(
  uuid,date,text,text,text,text,text,numeric,text,text,integer,uuid
) to authenticated;