-- KIBAR Mandiri 8.1A: archive only the latest active reproductive service.
-- Existing service rows are moved to the established Spam payload and can be restored.
alter table public.kibar_spam_items
  add column if not exists archive_reason text;

create or replace function public.kibar_archive_latest_service(
  p_entity_type text,
  p_entity_id uuid,
  p_reason text
) returns uuid
language plpgsql
security definer
set search_path = public, auth
as $function$
declare
  v_uid uuid := auth.uid();
  v_role text;
  v_ib public.inseminations%rowtype;
  v_pkb public.pkb_records%rowtype;
  v_birth public.birth_records%rowtype;
  v_type text;
  v_id uuid;
  v_owner uuid;
  v_date date;
  v_created_at timestamptz;
  v_spam_id uuid;
  v_payload jsonb;
  v_child_count integer := 0;
  v_group_key text;
  v_latest_type text;
  v_latest_id uuid;
begin
  select role::text into v_role
    from public.profiles
   where id = v_uid and approval_status = 'APPROVED';

  if v_role is distinct from 'PETUGAS' then
    raise exception 'Hanya Petugas yang dapat mengarsipkan layanan miliknya.';
  end if;
  if nullif(trim(p_reason), '') is null then
    raise exception 'Alasan pengarsipan wajib diisi.';
  end if;
  if length(trim(p_reason)) > 500 then
    raise exception 'Alasan pengarsipan maksimal 500 karakter.';
  end if;
  if p_entity_type is null or p_entity_type not in ('insemination','pkb_record','birth_record') then
    raise exception 'Jenis layanan tidak didukung.';
  end if;

  if p_entity_type = 'insemination' then
    select * into v_ib from public.inseminations where id=p_entity_id for update;
    if not found then raise exception 'Data IB tidak ditemukan.'; end if;
    v_owner:=v_ib.created_by; v_date:=v_ib.ib_date; v_created_at:=v_ib.created_at;
  elsif p_entity_type = 'pkb_record' then
    select * into v_pkb from public.pkb_records where id=p_entity_id for update;
    if not found then raise exception 'Data PKB tidak ditemukan.'; end if;
    select * into v_ib from public.inseminations where id=v_pkb.insemination_id for update;
    if not found then raise exception 'Data IB induk PKB tidak ditemukan.'; end if;
    v_owner:=v_pkb.created_by; v_date:=v_pkb.exam_date; v_created_at:=v_pkb.created_at;
  else
    select * into v_birth from public.birth_records where id=p_entity_id for update;
    if not found then raise exception 'Data kelahiran tidak ditemukan.'; end if;
    select * into v_ib from public.inseminations where id=v_birth.insemination_id for update;
    if not found then raise exception 'Data IB induk kelahiran tidak ditemukan.'; end if;
    v_owner:=v_birth.created_by; v_date:=v_birth.birth_date; v_created_at:=v_birth.created_at;
  end if;

  if v_owner is distinct from v_uid then
    raise exception 'Petugas hanya dapat mengarsipkan layanan yang dicatat olehnya sendiri.';
  end if;

  v_group_key := coalesce(v_ib.animal_id::text,
    lower(trim(v_ib.animal_name))||'|'||lower(trim(v_ib.farmer_name))||'|'||
    lower(trim(v_ib.district))||'|'||lower(trim(v_ib.village))||'|'||lower(trim(coalesce(v_ib.dam_type,''))));
  perform pg_advisory_xact_lock(hashtextextended(v_group_key, 0));

  -- Fail closed when this legacy identity is only partially linked to permanent animal IDs.
  -- Otherwise the UI/RPC could compute a partial timeline and allow archiving the wrong event.
  if exists (
    select 1
      from public.inseminations i
     where i.id <> v_ib.id
       and i.animal_id is distinct from v_ib.animal_id
       and (i.animal_id is null or v_ib.animal_id is null)
       and lower(trim(i.animal_name)) = lower(trim(v_ib.animal_name))
       and lower(trim(i.farmer_name)) = lower(trim(v_ib.farmer_name))
       and lower(trim(i.district)) = lower(trim(v_ib.district))
       and lower(trim(i.village)) = lower(trim(v_ib.village))
       and lower(trim(coalesce(i.dam_type,''))) = lower(trim(coalesce(v_ib.dam_type,'')))
  ) then
    raise exception 'Timeline belum lengkap: ada IB lama yang belum terhubung ke identitas ternak. Hubungkan atau rekonsiliasi histori terlebih dahulu.';
  end if;

  -- The latest event is determined across every IB, PKB and birth record
  -- for this animal, not separately within each service category.
  with animal_ibs as (
    select i.* from public.inseminations i
     where (v_ib.animal_id is not null and i.animal_id=v_ib.animal_id)
        or (v_ib.animal_id is null and i.animal_id is null
            and lower(trim(i.animal_name))=lower(trim(v_ib.animal_name))
            and lower(trim(i.farmer_name))=lower(trim(v_ib.farmer_name))
            and lower(trim(i.district))=lower(trim(v_ib.district))
            and lower(trim(i.village))=lower(trim(v_ib.village))
            and lower(trim(coalesce(i.dam_type,'')))=lower(trim(coalesce(v_ib.dam_type,''))))
  ), timeline as (
    select 'insemination'::text as entity_type,i.id,i.ib_date as service_date,i.created_at
      from animal_ibs i
    union all
    select 'pkb_record',p.id,p.exam_date,p.created_at
      from public.pkb_records p join animal_ibs i on i.id=p.insemination_id
    union all
    select 'birth_record',b.id,b.birth_date,b.created_at
      from public.birth_records b join animal_ibs i on i.id=b.insemination_id
  )
  select entity_type,id into v_latest_type,v_latest_id
    from timeline order by service_date desc,created_at desc,id desc limit 1;

  if v_latest_type is distinct from p_entity_type or v_latest_id is distinct from p_entity_id then
    raise exception 'Hanya layanan paling akhir pada timeline ternak yang boleh diarsipkan.';
  end if;

  if p_entity_type='insemination' then
    select (select count(*) from public.pkb_records where insemination_id=p_entity_id)
         + (select count(*) from public.birth_records where insemination_id=p_entity_id)
      into v_child_count;
    if v_child_count>0 then
      raise exception 'Arsipkan terlebih dahulu layanan PKB atau kelahiran yang masih terkait dengan IB ini.';
    end if;
    v_payload:=jsonb_build_object('insemination',to_jsonb(v_ib),'pkb_records','[]'::jsonb,'birth_records','[]'::jsonb);
    insert into public.kibar_spam_items(entity_type,entity_id,original_created_by,moved_by,payload,archive_reason)
      values(p_entity_type,p_entity_id,v_owner,v_uid,v_payload,trim(p_reason)) returning id into v_spam_id;
    delete from public.inseminations where id=p_entity_id;
  elsif p_entity_type='pkb_record' then
    -- Older birth events may remain in the same timeline. Since the requested PKB
    -- has already been proven to be the latest event, archive it first; the older
    -- birth event can then become the latest candidate and be archived next.
    -- The parent IB is still protected below by the child-count check.
    v_payload:=jsonb_build_object('pkb_record',to_jsonb(v_pkb));
    insert into public.kibar_spam_items(entity_type,entity_id,original_created_by,moved_by,payload,archive_reason)
      values(p_entity_type,p_entity_id,v_owner,v_uid,v_payload,trim(p_reason)) returning id into v_spam_id;
    delete from public.pkb_records where id=p_entity_id;
  else
    v_payload:=jsonb_build_object('birth_record',to_jsonb(v_birth));
    insert into public.kibar_spam_items(entity_type,entity_id,original_created_by,moved_by,payload,archive_reason)
      values(p_entity_type,p_entity_id,v_owner,v_uid,v_payload,trim(p_reason)) returning id into v_spam_id;
    delete from public.birth_records where id=p_entity_id;
  end if;
  insert into public.kibar_audit_logs
    (actor_id, entity_type, entity_id, action, old_values, new_values, source)
  values
    (v_uid, p_entity_type, p_entity_id, 'MOVE_TO_SPAM', v_payload,
     jsonb_build_object('spam_id', v_spam_id, 'sequence_guarded', true, 'reason', trim(p_reason)), 'USER');

  return v_spam_id;
end;
$function$;

revoke all on function public.kibar_archive_latest_service(text,uuid,text) from public, anon;
grant execute on function public.kibar_archive_latest_service(text,uuid,text) to authenticated;

-- Restore is deliberately dependency-aware. Child records cannot be restored
-- before their parent IB, and an ID collision leaves the SPAM row untouched.
create or replace function public.kibar_restore_from_spam(p_spam_id uuid)
returns boolean
language plpgsql
security definer
set search_path = public, auth
as $function$
declare
  v_uid uuid := auth.uid();
  v_role text;
  v_item public.kibar_spam_items%rowtype;
  v_row jsonb;
  v_parent_id uuid;
begin
  select role::text into v_role
    from public.profiles
   where id=v_uid and approval_status='APPROVED';
  if v_role is null or v_role not in ('PETUGAS','ADMIN','SUPERADMIN') then
    raise exception 'Akses ditolak.';
  end if;

  select * into v_item
    from public.kibar_spam_items
   where id=p_spam_id and restored_at is null
   for update;
  if not found then
    raise exception 'Item Spam tidak ditemukan atau sudah dipulihkan.';
  end if;
  if v_role='PETUGAS'
     and v_item.moved_by<>v_uid
     and v_item.original_created_by<>v_uid then
    raise exception 'Petugas hanya dapat memulihkan data miliknya sendiri.';
  end if;
  if v_item.expires_at<=now() then
    raise exception 'Masa pemulihan 7 hari telah berakhir.';
  end if;

  if v_item.entity_type='insemination' then
    if exists(select 1 from public.inseminations where id=v_item.entity_id) then
      raise exception 'Konflik pemulihan: ID IB sudah digunakan oleh catatan aktif.';
    end if;
    if exists (
      select 1 from jsonb_array_elements(coalesce(v_item.payload->'pkb_records','[]'::jsonb)) as pkb_item(value)
       where exists(select 1 from public.pkb_records p where p.id=(pkb_item.value->>'id')::uuid)
    ) or exists (
      select 1 from jsonb_array_elements(coalesce(v_item.payload->'birth_records','[]'::jsonb)) as birth_item(value)
       where exists(select 1 from public.birth_records b where b.id=(birth_item.value->>'id')::uuid)
    ) then
      raise exception 'Konflik pemulihan: salah satu ID layanan turunan sudah digunakan.';
    end if;
    insert into public.inseminations
      select (jsonb_populate_record(null::public.inseminations,v_item.payload->'insemination')).*;
    for v_row in
      select value from jsonb_array_elements(coalesce(v_item.payload->'pkb_records','[]'::jsonb))
    loop
      insert into public.pkb_records
        select (jsonb_populate_record(null::public.pkb_records,v_row)).*;
    end loop;
    for v_row in
      select value from jsonb_array_elements(coalesce(v_item.payload->'birth_records','[]'::jsonb))
    loop
      insert into public.birth_records
        select (jsonb_populate_record(null::public.birth_records,v_row)).*;
    end loop;
  elsif v_item.entity_type='pkb_record' then
    v_row:=v_item.payload->'pkb_record';
    v_parent_id:=(v_row->>'insemination_id')::uuid;
    if not exists(select 1 from public.inseminations where id=v_parent_id) then
      raise exception 'IB induk belum dipulihkan. Pulihkan IB terlebih dahulu.';
    end if;
    if exists(select 1 from public.pkb_records where id=v_item.entity_id) then
      raise exception 'Konflik pemulihan: ID PKB sudah digunakan oleh catatan aktif.';
    end if;
    insert into public.pkb_records
      select (jsonb_populate_record(null::public.pkb_records,v_row)).*;
  elsif v_item.entity_type='birth_record' then
    v_row:=v_item.payload->'birth_record';
    v_parent_id:=(v_row->>'insemination_id')::uuid;
    if not exists(select 1 from public.inseminations where id=v_parent_id) then
      raise exception 'IB induk belum dipulihkan. Pulihkan IB terlebih dahulu.';
    end if;
    if exists(select 1 from public.birth_records where id=v_item.entity_id) then
      raise exception 'Konflik pemulihan: ID kelahiran sudah digunakan oleh catatan aktif.';
    end if;
    insert into public.birth_records
      select (jsonb_populate_record(null::public.birth_records,v_row)).*;
  else
    raise exception 'Jenis item Spam tidak dikenal dan tidak dapat dipulihkan.';
  end if;

  update public.kibar_spam_items
     set restored_at=now(),restored_by=v_uid
   where id=p_spam_id;
  return true;
end;
$function$;

revoke all on function public.kibar_restore_from_spam(uuid) from public, anon;
grant execute on function public.kibar_restore_from_spam(uuid) to authenticated;

