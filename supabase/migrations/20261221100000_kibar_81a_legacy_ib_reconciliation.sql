-- KIBAR Mandiri 8.1A: explicitly reconcile legacy IB rows to permanent animal identities.
-- This migration only defines a guarded RPC. It does not rewrite existing operational rows.
create or replace function public.kibar_reconcile_legacy_ib(
  p_ib_id uuid,
  p_animal_id uuid,
  p_reason text
) returns boolean
language plpgsql
security definer
set search_path = public, auth
as $function$
declare
  v_uid uuid := auth.uid();
  v_role text;
  v_ib public.inseminations%rowtype;
  v_animal public.animals%rowtype;
  v_candidate_count integer;
begin
  select role::text into v_role
    from public.profiles
   where id = v_uid and approval_status = 'APPROVED';

  if v_role is null or v_role not in ('ADMIN','SUPERADMIN') then
    raise exception 'Hanya ADMIN atau SUPERADMIN yang dapat merekonsiliasi histori IB lama.';
  end if;
  if nullif(trim(p_reason), '') is null or length(trim(p_reason)) > 500 then
    raise exception 'Alasan rekonsiliasi wajib diisi dan maksimal 500 karakter.';
  end if;

  select * into v_ib
    from public.inseminations
   where id = p_ib_id
   for update;
  if not found then raise exception 'Catatan IB tidak ditemukan.'; end if;
  if v_ib.animal_id is not null then
    raise exception 'Catatan IB sudah terhubung ke identitas ternak.'; 
  end if;

  select * into v_animal
    from public.animals
   where id = p_animal_id
   for update;
  if not found then raise exception 'Identitas ternak tujuan tidak ditemukan.'; end if;

  -- Exact identity match plus same recording petugas. No fuzzy matching.
  if lower(trim(v_ib.animal_name)) <> lower(trim(v_animal.animal_name))
     or lower(trim(v_ib.farmer_name)) <> lower(trim(v_animal.farmer_name))
     or lower(trim(v_ib.district)) <> lower(trim(v_animal.district))
     or lower(trim(v_ib.village)) <> lower(trim(v_animal.village))
     or lower(trim(coalesce(v_ib.dam_type,''))) <> lower(trim(coalesce(v_animal.dam_type,'')))
     or v_ib.created_by is distinct from v_animal.created_by then
    raise exception 'Identitas tidak cocok persis. Rekonsiliasi otomatis ditolak; periksa data secara manual.';
  end if;

  if v_ib.farmer_profile_id is not null
     and v_animal.farmer_profile_id is distinct from v_ib.farmer_profile_id then
    raise exception 'Profil peternak pada IB dan identitas ternak berbeda.';
  end if;

  select count(*) into v_candidate_count
    from public.animals a
   where lower(trim(a.animal_name)) = lower(trim(v_ib.animal_name))
     and lower(trim(a.farmer_name)) = lower(trim(v_ib.farmer_name))
     and lower(trim(a.district)) = lower(trim(v_ib.district))
     and lower(trim(a.village)) = lower(trim(v_ib.village))
     and lower(trim(coalesce(a.dam_type,''))) = lower(trim(coalesce(v_ib.dam_type,'')))
     and a.created_by = v_ib.created_by;

  if v_candidate_count <> 1 then
    raise exception 'Kandidat identitas tidak tunggal. Ditemukan % kandidat; pemeriksaan manual diperlukan.', v_candidate_count;
  end if;

  update public.inseminations
     set animal_id = v_animal.id,
         farmer_profile_id = coalesce(v_ib.farmer_profile_id, v_animal.farmer_profile_id),
         updated_at = now()
   where id = v_ib.id
     and animal_id is null;

  if not found then raise exception 'Catatan IB berubah saat rekonsiliasi. Silakan muat ulang.'; end if;

  insert into public.kibar_audit_logs
    (actor_id, entity_type, entity_id, action, old_values, new_values, source)
  values
    (v_uid, 'insemination', v_ib.id, 'LEGACY_IB_RECONCILED',
     jsonb_build_object('animal_id', null, 'farmer_profile_id', v_ib.farmer_profile_id),
     jsonb_build_object('animal_id', v_animal.id, 'farmer_profile_id', coalesce(v_ib.farmer_profile_id, v_animal.farmer_profile_id),
                        'reason', trim(p_reason), 'matching', 'exact_fields_and_same_creator'),
     'ADMIN_RECONCILIATION');

  return true;
end;
$function$;

revoke all on function public.kibar_reconcile_legacy_ib(uuid,uuid,text) from public, anon;
grant execute on function public.kibar_reconcile_legacy_ib(uuid,uuid,text) to authenticated;
