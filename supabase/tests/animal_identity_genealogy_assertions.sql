\set ON_ERROR_STOP on
insert into public.profiles(id, role, approval_status)
values ('11111111-1111-4111-8111-111111111111','PETUGAS','APPROVED');
select set_config('request.jwt.claim.sub','11111111-1111-4111-8111-111111111111',false);
do $$
declare
  v_user uuid := '11111111-1111-4111-8111-111111111111';
  v_mother uuid;
  v_same_mother uuid;
  v_ib1 uuid;
  v_ib2 uuid;
  v_ib_calf uuid;
  v_pkb_animal uuid;
  v_birth uuid;
  v_calf uuid;
  v_next_calf uuid;
  v_spoof uuid := '99999999-9999-4999-8999-999999999999';
  v_count integer;
begin
  select animal_id, insemination_id into v_mother, v_ib1
  from public.kibar_create_animal_ib(
    jsonb_build_object('ib_date','2026-01-01','district','Tuban','village','Latsari',
      'farmer_name','Peternak QA','animal_name','Induk A','dam_type','Lokal'), null
  );
  select animal_id, insemination_id into v_same_mother, v_ib2
  from public.kibar_create_animal_ib(
    jsonb_build_object('ib_date','2026-02-01','district','Tuban','village','Latsari',
      'farmer_name','Peternak QA','animal_name','Induk A','dam_type','Lokal'), v_mother
  );
  if v_same_mother <> v_mother then raise exception 'Repeat IB created a different animal identity'; end if;

  insert into public.pkb_records(insemination_id, created_by, exam_date, status)
  values(v_ib1, v_user, '2026-05-01', 'POSITIF')
  returning animal_id into v_pkb_animal;
  if v_pkb_animal <> v_mother then raise exception 'PKB animal identity is not anchored to IB'; end if;

  insert into public.birth_records(insemination_id, created_by, birth_date, calf_name, confirmation_status)
  values(v_ib1, v_user, '2026-10-01', 'Anak A', 'MENUNGGU_KONFIRMASI')
  returning id into v_birth;
  if (select calf_animal_id from public.birth_records where id=v_birth) is not null then
    raise exception 'Unconfirmed birth unexpectedly created calf identity';
  end if;
  select count(*) into v_count from public.animal_parentage where birth_record_id=v_birth;
  if v_count <> 0 then raise exception 'Unconfirmed birth unexpectedly created parentage'; end if;

  update public.birth_records set confirmation_status='TERKONFIRMASI', confirmed_by=v_user
  where id=v_birth;
  select calf_animal_id into v_calf from public.birth_records where id=v_birth;
  if v_calf is null or v_calf = v_mother then raise exception 'Confirmed birth did not mint a distinct calf identity'; end if;
  if (select mother_animal_id from public.birth_records where id=v_birth) <> v_mother then
    raise exception 'Birth mother identity is not derived from linked IB';
  end if;
  if not exists(select 1 from public.animal_parentage where birth_record_id=v_birth and mother_animal_id=v_mother and calf_animal_id=v_calf) then
    raise exception 'Confirmed birth parentage edge missing';
  end if;

  -- Directly supplied mother ID is overwritten from the linked IB, not accepted.
  update public.birth_records set mother_animal_id=v_calf where id=v_birth;
  if (select mother_animal_id from public.birth_records where id=v_birth) <> v_mother then
    raise exception 'Direct mother ID tampering was not neutralized';
  end if;

  -- Direct calf ID replacement and moving the confirmed birth to another IB must fail.
  begin
    update public.birth_records set calf_animal_id=v_spoof where id=v_birth;
    raise exception 'Direct calf ID replacement unexpectedly succeeded';
  exception when check_violation then null;
  end;
  begin
    update public.birth_records set insemination_id=v_ib2 where id=v_birth;
    raise exception 'Confirmed birth reassignment unexpectedly succeeded';
  exception when check_violation then null;
  end;
  begin
    update public.birth_records set confirmation_status='DIBATALKAN' where id=v_birth;
    raise exception 'Confirmed birth cancellation unexpectedly succeeded';
  exception when check_violation then null;
  end;

  -- The calf is itself a valid permanent animal and can later become a mother.
  select animal_id, insemination_id into v_same_mother, v_ib_calf
  from public.kibar_create_animal_ib(
    jsonb_build_object('ib_date','2026-11-01','district','Tuban','village','Latsari',
      'farmer_name','Peternak QA','animal_name','Anak A','dam_type','Lokal'), v_calf
  );
  if v_same_mother <> v_calf then raise exception 'Calf could not be reused as a mother'; end if;

  insert into public.birth_records(insemination_id, created_by, birth_date, calf_name, confirmation_status, calf_animal_id)
  values(v_ib_calf, v_user, '2027-08-01', 'Cucu A', 'TERKONFIRMASI', v_spoof)
  returning calf_animal_id into v_next_calf;
  if v_next_calf is null or v_next_calf=v_spoof then
    raise exception 'Client-supplied calf identity was trusted on first confirmation';
  end if;
  if not exists(select 1 from public.animal_parentage where mother_animal_id=v_calf and calf_animal_id=v_next_calf) then
    raise exception 'Second-generation parentage edge missing';
  end if;

  raise notice 'PASS: repeat IB, PKB identity, pending birth, confirmed calf, immutable genealogy, and multi-generation chain';
end $$;
