-- Additive correction RPC. Commit-only; do not execute against production until reviewed.
create or replace function public.kibar_correct_reproduction_record(
 p_entity_type text,p_entity_id uuid,p_changes jsonb,p_correction_reason text default null
) returns jsonb language plpgsql security definer set search_path='' as $function$
declare
 v_uid uuid:=auth.uid(); v_role text; v_owner uuid; v_old jsonb; v_new jsonb;
 v_ib_id uuid; v_today date:=(now() at time zone 'Asia/Jakarta')::date;
 v_pkb_due date; v_birth_due date; v_age_months integer; v_age_days integer; v_age_interval interval; v_reason text:=coalesce(nullif(trim(p_correction_reason),''),'Koreksi data reproduksi');
begin
 if v_uid is null then raise exception 'Sesi login tidak valid.'; end if;
 select role::text into v_role from public.profiles where id=v_uid and approval_status::text='APPROVED';
 if v_role is null or v_role not in ('PETUGAS','ADMIN','SUPERADMIN') then raise exception 'Akses koreksi ditolak.'; end if;
 if jsonb_typeof(p_changes)<>'object' then raise exception 'Payload koreksi tidak valid.'; end if;

 if p_entity_type='insemination' then
  select to_jsonb(i),i.created_by into v_old,v_owner from public.inseminations i where i.id=p_entity_id for update;
  if v_old is null then raise exception 'Catatan IB tidak ditemukan.'; end if;
  if v_role='PETUGAS' and v_owner is distinct from v_uid then raise exception 'Petugas hanya dapat mengoreksi IB miliknya.'; end if;
  if nullif(p_changes->>'ib_date','') is null or nullif(trim(p_changes->>'bull'),'') is null or nullif(trim(p_changes->>'batch'),'') is null then raise exception 'Tanggal IB, Bull, dan Batch wajib diisi.'; end if;
  if (p_changes->>'ib_date')::date>v_today then raise exception 'Tanggal IB tidak boleh di masa depan.'; end if;
  if exists (
    select 1 from public.inseminations newer
    where lower(trim(newer.animal_name))=lower(trim(v_old->>'animal_name'))
      and lower(trim(newer.farmer_name))=lower(trim(v_old->>'farmer_name'))
      and lower(trim(newer.district))=lower(trim(v_old->>'district'))
      and lower(trim(newer.village))=lower(trim(v_old->>'village'))
      and (newer.ib_date,newer.created_at,newer.id) >
          ((v_old->>'ib_date')::date,(v_old->>'created_at')::timestamptz,p_entity_id)
  ) then raise exception 'Koreksi hanya diizinkan untuk catatan IB terbaru pada identitas ternak ini.'; end if;
  if exists (
    select 1 from public.inseminations other_ib
    where other_ib.id<>p_entity_id
      and lower(trim(other_ib.animal_name))=lower(trim(v_old->>'animal_name'))
      and lower(trim(other_ib.farmer_name))=lower(trim(v_old->>'farmer_name'))
      and lower(trim(other_ib.district))=lower(trim(v_old->>'district'))
      and lower(trim(other_ib.village))=lower(trim(v_old->>'village'))
      and (other_ib.ib_date,other_ib.created_at,other_ib.id) >
          ((p_changes->>'ib_date')::date,(v_old->>'created_at')::timestamptz,p_entity_id)
  ) then raise exception 'Tanggal koreksi akan membuat IB ini lebih lama daripada IB lain pada identitas ternak yang sama.'; end if;
  update public.inseminations i set ib_date=(p_changes->>'ib_date')::date,bull=trim(p_changes->>'bull'),batch=trim(p_changes->>'batch')
   where i.id=p_entity_id returning to_jsonb(i) into v_new;
  v_pkb_due:=((p_changes->>'ib_date')::date+interval '4 months')::date;
  v_birth_due:=((p_changes->>'ib_date')::date+interval '9 months'+interval '12 days')::date;
  -- This corrected IB becomes the newest event. Supersede older automatic outcomes
  -- for the same animal identity, while retaining manual PKB records as authoritative.
  perform set_config('kibar.automation_running','on',true);
  update public.pkb_records p set is_superseded=true
   where p.is_automatic=true and coalesce(p.is_superseded,false)=false
     and exists(select 1 from public.inseminations older
       where older.id=p.insemination_id and older.id<>p_entity_id
         and lower(trim(older.animal_name))=lower(trim(v_old->>'animal_name'))
         and lower(trim(older.farmer_name))=lower(trim(v_old->>'farmer_name'))
         and lower(trim(older.district))=lower(trim(v_old->>'district'))
         and lower(trim(older.village))=lower(trim(v_old->>'village'))
         and older.ib_date<(p_changes->>'ib_date')::date);
  update public.kibar_birth_followups f set is_superseded=true
   where f.is_superseded=false
     and exists(select 1 from public.inseminations older
       where older.id=f.insemination_id and older.id<>p_entity_id
         and lower(trim(older.animal_name))=lower(trim(v_old->>'animal_name'))
         and lower(trim(older.farmer_name))=lower(trim(v_old->>'farmer_name'))
         and lower(trim(older.district))=lower(trim(v_old->>'district'))
         and lower(trim(older.village))=lower(trim(v_old->>'village'))
         and older.ib_date<(p_changes->>'ib_date')::date);
  if not exists(select 1 from public.pkb_records p where p.insemination_id=p_entity_id and p.is_automatic=false and coalesce(p.is_superseded,false)=false) then
   update public.pkb_records p set is_superseded=true where p.insemination_id=p_entity_id and p.is_automatic=true and coalesce(p.is_superseded,false)=false;
   if v_pkb_due<=v_today then
    insert into public.pkb_records(insemination_id,created_by,exam_date,status,pregnancy_age_months,is_automatic)
    values(p_entity_id,v_owner,v_pkb_due,'POSITIF'::public.kibar_pkb_status,4,true) on conflict do nothing;
   end if;
  end if;
  if exists(select 1 from public.pkb_records p where p.insemination_id=p_entity_id and p.status='POSITIF'::public.kibar_pkb_status and coalesce(p.is_superseded,false)=false) then
   insert into public.kibar_birth_followups(insemination_id,expected_birth_date,is_superseded) values(p_entity_id,v_birth_due,false)
   on conflict(insemination_id) do update set expected_birth_date=excluded.expected_birth_date,is_superseded=false;
  elsif exists(select 1 from public.pkb_records p where p.insemination_id=p_entity_id and p.status='NEGATIF'::public.kibar_pkb_status and coalesce(p.is_superseded,false)=false) then
   -- A manual negative PKB is authoritative: do not leave an active expected-birth follow-up.
   update public.kibar_birth_followups set expected_birth_date=v_birth_due,is_superseded=true where insemination_id=p_entity_id;
  else
   -- No active positive PKB means the expected-birth task must remain inactive.
   update public.kibar_birth_followups set expected_birth_date=v_birth_due,is_superseded=true where insemination_id=p_entity_id;
  end if;
  perform set_config('kibar.automation_running','off',true);
  insert into public.kibar_audit_logs(actor_id,entity_type,entity_id,action,old_values,new_values,source)
   values(v_uid,'insemination',p_entity_id,'CORRECTION',v_old,jsonb_build_object('record',v_new,'reason',v_reason,'pkb_due',v_pkb_due,'expected_birth_date',v_birth_due),'USER');

 elsif p_entity_type='pkb_record' then
  select to_jsonb(p),p.created_by,p.insemination_id into v_old,v_owner,v_ib_id from public.pkb_records p where p.id=p_entity_id for update;
  if v_old is null then raise exception 'Catatan PKB tidak ditemukan.'; end if;
  if v_role='PETUGAS' and v_owner is distinct from v_uid then raise exception 'Petugas hanya dapat mengoreksi PKB miliknya.'; end if;
  if nullif(p_changes->>'exam_date','') is null or coalesce(p_changes->>'status','') not in ('POSITIF','NEGATIF') then raise exception 'Tanggal dan hasil PKB wajib valid.'; end if;
  if (p_changes->>'exam_date')::date>v_today then raise exception 'Tanggal PKB tidak boleh di masa depan.'; end if;
  if p_changes->>'status'='NEGATIF' and exists(select 1 from public.birth_records b where b.insemination_id=v_ib_id) then
   raise exception 'PKB tidak dapat dikoreksi menjadi negatif karena sudah ada catatan kelahiran aktual.';
  end if;
  update public.pkb_records p set exam_date=(p_changes->>'exam_date')::date,status=(p_changes->>'status')::public.kibar_pkb_status,
   pregnancy_age_months=case when p_changes->>'status'='POSITIF' then greatest(0,coalesce((p_changes->>'pregnancy_age_months')::int,0)) else 0 end,
   is_manual_override=true,updated_by=v_uid,updated_at=now(),correction_reason=v_reason
   where p.id=p_entity_id returning to_jsonb(p) into v_new;
  -- Existing BEFORE UPDATE audit trigger records this correction and its reason.

 elsif p_entity_type='birth_record' then
  select to_jsonb(b),b.created_by into v_old,v_owner from public.birth_records b where b.id=p_entity_id for update;
  if v_old is null then raise exception 'Catatan kelahiran tidak ditemukan.'; end if;
  if v_role='PETUGAS' and v_owner is distinct from v_uid then raise exception 'Petugas hanya dapat mengoreksi catatan kelahiran miliknya.'; end if;
  if nullif(p_changes->>'birth_date','') is null or coalesce(p_changes->>'calf_sex','') not in ('JANTAN','BETINA') then raise exception 'Tanggal lahir dan jenis kelamin wajib valid.'; end if;
  if (p_changes->>'birth_date')::date>v_today then raise exception 'Tanggal kelahiran tidak boleh di masa depan.'; end if;
  v_age_interval:=age(v_today,(p_changes->>'birth_date')::date);
  v_age_months:=greatest(0,(extract(year from v_age_interval)::int*12)+extract(month from v_age_interval)::int);
  v_age_days:=greatest(0,extract(day from v_age_interval)::int);
  update public.birth_records b set birth_date=(p_changes->>'birth_date')::date,calf_name=nullif(trim(p_changes->>'calf_name'),''),
   calf_sex=p_changes->>'calf_sex',calf_age_months=v_age_months,
   calf_age_days=v_age_days,birth_condition=nullif(trim(p_changes->>'birth_condition'),''),
   sex_overridden=coalesce((p_changes->>'sex_overridden')::boolean,false),
   is_manual_override=true,updated_by=v_uid,updated_at=now(),correction_reason=v_reason
   where b.id=p_entity_id returning to_jsonb(b) into v_new;
  -- Existing BEFORE UPDATE audit trigger records this correction and its reason.
 else raise exception 'Jenis catatan tidak dikenal.';
 end if;
 return jsonb_build_object('success',true,'entity_type',p_entity_type,'entity_id',p_entity_id,'record',v_new);
end; $function$;
revoke all on function public.kibar_correct_reproduction_record(text,uuid,jsonb,text) from public,anon;
grant execute on function public.kibar_correct_reproduction_record(text,uuid,jsonb,text) to authenticated;
