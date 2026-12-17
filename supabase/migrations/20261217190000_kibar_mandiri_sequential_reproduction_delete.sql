-- KIBAR Mandiri 8.0: guarded, reversible, strictly sequential reproduction-history deletion.
-- This adds a dedicated RPC; the existing generic Spam workflow remains unchanged.
create or replace function public.kibar_move_latest_reproduction_to_spam(
  p_entity_type text,
  p_entity_id uuid
)
returns uuid
language plpgsql
security definer
set search_path = 'public', 'auth'
as $function$
declare
  v_uid uuid := auth.uid();
  v_role text;
  v_created_by uuid;
  v_payload jsonb;
  v_spam_id uuid;
  v_ib_id uuid;
  v_event_date date;
  v_event_created_at timestamptz;
  v_event_id uuid;
  v_event_rank integer;
  v_animal_name text;
  v_farmer_name text;
  v_district text;
  v_village text;
  v_dam_type text;
begin
  select role::text into v_role
    from public.profiles
   where id = v_uid and approval_status = 'APPROVED';

  if v_role is null or v_role not in ('PETUGAS','ADMIN','SUPERADMIN') then
    raise exception 'Akses ditolak.';
  end if;

  if p_entity_type = 'insemination' then
    select to_jsonb(i), i.created_by, i.id, i.ib_date, i.created_at,
           i.animal_name, i.farmer_name, i.district, i.village, i.dam_type
      into v_payload, v_created_by, v_ib_id, v_event_date, v_event_created_at,
           v_animal_name, v_farmer_name, v_district, v_village, v_dam_type
      from public.inseminations i
     where i.id = p_entity_id
     for update;
    if v_payload is null then raise exception 'Data IB tidak ditemukan.'; end if;
    v_event_id := p_entity_id;
    v_event_rank := 1;

  elsif p_entity_type = 'pkb_record' then
    select to_jsonb(p), p.created_by, p.insemination_id, p.exam_date, p.created_at,
           i.animal_name, i.farmer_name, i.district, i.village, i.dam_type
      into v_payload, v_created_by, v_ib_id, v_event_date, v_event_created_at,
           v_animal_name, v_farmer_name, v_district, v_village, v_dam_type
      from public.pkb_records p
      join public.inseminations i on i.id = p.insemination_id
     where p.id = p_entity_id
     for update of p, i;
    if v_payload is null then raise exception 'Data PKB tidak ditemukan atau induk IB tidak tersedia.'; end if;
    v_event_id := p_entity_id;
    v_event_rank := 2;

  elsif p_entity_type = 'birth_record' then
    select to_jsonb(b), b.created_by, b.insemination_id, b.birth_date, b.created_at,
           i.animal_name, i.farmer_name, i.district, i.village, i.dam_type
      into v_payload, v_created_by, v_ib_id, v_event_date, v_event_created_at,
           v_animal_name, v_farmer_name, v_district, v_village, v_dam_type
      from public.birth_records b
      join public.inseminations i on i.id = b.insemination_id
     where b.id = p_entity_id
     for update of b, i;
    if v_payload is null then raise exception 'Data kelahiran tidak ditemukan atau induk IB tidak tersedia.'; end if;
    v_event_id := p_entity_id;
    v_event_rank := 3;

  else
    raise exception 'Jenis histori tidak didukung.';
  end if;

  if v_role = 'PETUGAS' and v_created_by is distinct from v_uid then
    raise exception 'Petugas hanya dapat memindahkan data input miliknya sendiri.';
  end if;

  -- Serialize deletion attempts for the same animal identity.
  perform pg_advisory_xact_lock(hashtext(
    lower(trim(v_animal_name)) || '|' ||
    lower(trim(v_farmer_name)) || '|' ||
    lower(trim(v_district)) || '|' ||
    lower(trim(v_village)) || '|' ||
    coalesce(lower(trim(v_dam_type)), '')
  ));

  -- A parent IB cannot be removed while any child reproduction record/task remains.
  if p_entity_type = 'insemination' then
    if exists (select 1 from public.pkb_records p where p.insemination_id = v_ib_id)
       or exists (select 1 from public.birth_records b where b.insemination_id = v_ib_id)
       or exists (select 1 from public.kibar_birth_followups f where f.insemination_id = v_ib_id) then
      raise exception 'IB tidak dapat dihapus karena masih memiliki histori PKB atau tindak lanjut kelahiran. Hapus histori turunannya terlebih dahulu.';
    end if;
  elsif p_entity_type = 'pkb_record' then
    if exists (select 1 from public.birth_records b where b.insemination_id = v_ib_id) then
      raise exception 'PKB tidak dapat dihapus karena masih memiliki data kelahiran. Hapus histori kelahiran terlebih dahulu.';
    end if;
  end if;

  -- Only the globally newest event in this animal's IB -> PKB -> Birth timeline may be moved.
  -- Same-day tie order follows the reproduction chain: IB, then PKB, then Birth.
  if exists (
    select 1 from public.inseminations i
     where lower(trim(i.animal_name)) = lower(trim(v_animal_name))
       and lower(trim(i.farmer_name)) = lower(trim(v_farmer_name))
       and lower(trim(i.district)) = lower(trim(v_district))
       and lower(trim(i.village)) = lower(trim(v_village))
       and coalesce(lower(trim(i.dam_type)), '') = coalesce(lower(trim(v_dam_type)), '')
       and (i.ib_date, 1, i.created_at, i.id) >
           (v_event_date, v_event_rank, v_event_created_at, v_event_id)
  ) or exists (
    select 1 from public.pkb_records p
    join public.inseminations i on i.id = p.insemination_id
     where lower(trim(i.animal_name)) = lower(trim(v_animal_name))
       and lower(trim(i.farmer_name)) = lower(trim(v_farmer_name))
       and lower(trim(i.district)) = lower(trim(v_district))
       and lower(trim(i.village)) = lower(trim(v_village))
       and coalesce(lower(trim(i.dam_type)), '') = coalesce(lower(trim(v_dam_type)), '')
       and (p.exam_date, 2, p.created_at, p.id) >
           (v_event_date, v_event_rank, v_event_created_at, v_event_id)
  ) or exists (
    select 1 from public.birth_records b
    join public.inseminations i on i.id = b.insemination_id
     where lower(trim(i.animal_name)) = lower(trim(v_animal_name))
       and lower(trim(i.farmer_name)) = lower(trim(v_farmer_name))
       and lower(trim(i.district)) = lower(trim(v_district))
       and lower(trim(i.village)) = lower(trim(v_village))
       and coalesce(lower(trim(i.dam_type)), '') = coalesce(lower(trim(v_dam_type)), '')
       and (b.birth_date, 3, b.created_at, b.id) >
           (v_event_date, v_event_rank, v_event_created_at, v_event_id)
  ) then
    raise exception 'Penghapusan harus berurutan. Pindahkan histori reproduksi yang tanggalnya lebih baru terlebih dahulu.';
  end if;

  if p_entity_type = 'insemination' then
    v_payload := jsonb_build_object(
      'insemination', v_payload,
      'pkb_records', '[]'::jsonb,
      'birth_records', '[]'::jsonb
    );
  elsif p_entity_type = 'pkb_record' then
    v_payload := jsonb_build_object('pkb_record', v_payload);
  else
    v_payload := jsonb_build_object('birth_record', v_payload);
  end if;

  insert into public.kibar_spam_items
    (entity_type, entity_id, original_created_by, moved_by, payload)
  values
    (p_entity_type, p_entity_id, v_created_by, v_uid, v_payload)
  returning id into v_spam_id;

  if p_entity_type = 'insemination' then
    delete from public.inseminations where id = p_entity_id;
  elsif p_entity_type = 'pkb_record' then
    delete from public.pkb_records where id = p_entity_id;
  else
    delete from public.birth_records where id = p_entity_id;
  end if;

  insert into public.kibar_audit_logs
    (actor_id, entity_type, entity_id, action, old_values, new_values, source)
  values
    (v_uid, p_entity_type, p_entity_id, 'MOVE_TO_SPAM', v_payload,
     jsonb_build_object('spam_id', v_spam_id, 'sequence_guarded', true), 'USER');

  return v_spam_id;
end;
$function$;

revoke all on function public.kibar_move_latest_reproduction_to_spam(text, uuid) from public, anon;
grant execute on function public.kibar_move_latest_reproduction_to_spam(text, uuid) to authenticated;
