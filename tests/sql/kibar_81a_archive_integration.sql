-- Integration tests execute against a disposable PostgreSQL service.
do $tests$
declare
  v_user uuid := '11111111-1111-4111-8111-111111111111';
  v_other uuid := '22222222-2222-4222-8222-222222222222';
  v_admin uuid := '33333333-3333-4333-8333-333333333333';
  v_ib uuid := 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1';
  v_pkb uuid := 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1';
  v_birth uuid := 'cccccccc-cccc-4ccc-8ccc-ccccccccccc1';
  v_spam_ib uuid;
  v_spam_pkb uuid;
  v_spam_birth uuid;
  v_dummy uuid;
begin
  insert into public.profiles values
    (v_user,'PETUGAS','APPROVED'),
    (v_other,'PETUGAS','APPROVED'),
    (v_admin,'ADMIN','APPROVED');
  perform set_config('request.jwt.claim.sub',v_user::text,true);

  -- Deliberately non-monotonic dates: PKB is newest, birth is older.
  insert into public.inseminations(id,animal_id,animal_name,farmer_name,district,village,dam_type,created_by,ib_date,created_at)
  values(v_ib,'aaaaaaaa-0000-4000-8000-000000000001','Sapi A','Peternak A','Kerek','Karanglo','ANGUS',v_user,'2028-01-01','2028-01-01');
  insert into public.pkb_records(id,insemination_id,created_by,exam_date,created_at)
  values(v_pkb,v_ib,v_user,'2028-04-01','2028-04-01');
  insert into public.birth_records(id,insemination_id,created_by,birth_date,created_at)
  values(v_birth,v_ib,v_user,'2028-03-01','2028-03-01');

  -- Reject non-latest IB and older birth; allow latest PKB.
  begin
    perform public.kibar_archive_latest_service('insemination',v_ib,'test');
    raise exception 'TEST_EXPECTED_IB_NOT_LATEST';
  exception when others then
    if sqlerrm='TEST_EXPECTED_IB_NOT_LATEST' then raise; end if;
    if position('Hanya layanan paling akhir' in sqlerrm)=0 then raise; end if;
  end;
  begin
    perform public.kibar_archive_latest_service('birth_record',v_birth,'test');
    raise exception 'TEST_EXPECTED_BIRTH_NOT_LATEST';
  exception when others then
    if sqlerrm='TEST_EXPECTED_BIRTH_NOT_LATEST' then raise; end if;
    if position('Hanya layanan paling akhir' in sqlerrm)=0 then raise; end if;
  end;
  v_spam_pkb:=public.kibar_archive_latest_service('pkb_record',v_pkb,'PKB paling akhir');
  v_spam_birth:=public.kibar_archive_latest_service('birth_record',v_birth,'Kelahiran berikutnya');
  v_spam_ib:=public.kibar_archive_latest_service('insemination',v_ib,'IB terakhir');

  if (select count(*) from public.kibar_spam_items where id in (v_spam_ib,v_spam_pkb,v_spam_birth))<>3 then
    raise exception 'Expected all three events to be moved into SPAM';
  end if;
  if exists(select 1 from public.inseminations where id=v_ib)
     or exists(select 1 from public.pkb_records where id=v_pkb)
     or exists(select 1 from public.birth_records where id=v_birth) then
    raise exception 'Archived service rows still exist in active tables';
  end if;

  -- Child restore before parent must fail atomically.
  begin
    perform public.kibar_restore_from_spam(v_spam_pkb);
    raise exception 'TEST_EXPECTED_PARENT_REQUIRED';
  exception when others then
    if sqlerrm='TEST_EXPECTED_PARENT_REQUIRED' then raise; end if;
    if position('IB induk belum dipulihkan' in sqlerrm)=0 then raise; end if;
  end;
  if (select restored_at from public.kibar_spam_items where id=v_spam_pkb) is not null then
    raise exception 'Failed child restore must leave SPAM item active';
  end if;

  perform public.kibar_restore_from_spam(v_spam_ib);

  -- A reused primary key must not overwrite the active record or consume SPAM.
  insert into public.pkb_records(id,insemination_id,created_by,exam_date,created_at)
  values(v_pkb,v_ib,v_user,'2028-04-01','2028-04-01');
  begin
    perform public.kibar_restore_from_spam(v_spam_pkb);
    raise exception 'TEST_EXPECTED_ID_CONFLICT';
  exception when others then
    if sqlerrm='TEST_EXPECTED_ID_CONFLICT' then raise; end if;
    if position('Konflik pemulihan: ID PKB sudah digunakan' in sqlerrm)=0 then raise; end if;
  end;
  if (select restored_at from public.kibar_spam_items where id=v_spam_pkb) is not null then
    raise exception 'ID conflict must leave SPAM item active';
  end if;
  delete from public.pkb_records where id=v_pkb;
  perform public.kibar_restore_from_spam(v_spam_pkb);
  perform public.kibar_restore_from_spam(v_spam_birth);

  if (select count(*) from public.inseminations where id=v_ib)<>1
     or (select count(*) from public.pkb_records where id=v_pkb)<>1
     or (select count(*) from public.birth_records where id=v_birth)<>1 then
    raise exception 'Restore did not return all original service records';
  end if;

  -- Parent IB cannot be archived while an older child remains active.
  insert into public.inseminations(id,animal_id,animal_name,farmer_name,district,village,dam_type,created_by,ib_date,created_at)
  values('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2','aaaaaaaa-0000-4000-8000-000000000002','Sapi B','Peternak A','Kerek','Karanglo','ANGUS',v_user,'2028-06-01','2028-06-01');
  insert into public.pkb_records(id,insemination_id,created_by,exam_date,created_at)
  values('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb2','aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2',v_user,'2028-05-01','2028-05-01');
  begin
    perform public.kibar_archive_latest_service('insemination','aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2','test');
    raise exception 'TEST_EXPECTED_CHILD_DEPENDENCY';
  exception when others then
    if sqlerrm='TEST_EXPECTED_CHILD_DEPENDENCY' then raise; end if;
    if position('Arsipkan terlebih dahulu layanan PKB atau kelahiran' in sqlerrm)=0 then raise; end if;
  end;

  -- Ownership and role restrictions.
  insert into public.inseminations(id,animal_id,animal_name,farmer_name,district,village,dam_type,created_by,ib_date,created_at)
  values('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa3','aaaaaaaa-0000-4000-8000-000000000003','Sapi C','Peternak C','Kerek','Karanglo','ANGUS',v_user,'2028-07-01','2028-07-01');
  perform set_config('request.jwt.claim.sub',v_other::text,true);
  begin
    perform public.kibar_archive_latest_service('insemination','aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa3','test');
    raise exception 'TEST_EXPECTED_OWNER_DENIAL';
  exception when others then
    if sqlerrm='TEST_EXPECTED_OWNER_DENIAL' then raise; end if;
    if position('Petugas hanya dapat mengarsipkan' in sqlerrm)=0 then raise; end if;
  end;
  perform set_config('request.jwt.claim.sub',v_admin::text,true);
  begin
    perform public.kibar_archive_latest_service('insemination','aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa3','test');
    raise exception 'TEST_EXPECTED_ROLE_DENIAL';
  exception when others then
    if sqlerrm='TEST_EXPECTED_ROLE_DENIAL' then raise; end if;
    if position('Hanya Petugas' in sqlerrm)=0 then raise; end if;
  end;

  -- Mixed linked/legacy identity must fail closed.
  perform set_config('request.jwt.claim.sub',v_user::text,true);
  insert into public.inseminations(id,animal_id,animal_name,farmer_name,district,village,dam_type,created_by,ib_date,created_at)
  values
   ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa4','aaaaaaaa-0000-4000-8000-000000000004','Sapi Campur','Peternak D','Kerek','Karanglo','ANGUS',v_user,'2028-08-01','2028-08-01'),
   ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa5',null,'Sapi Campur','Peternak D','Kerek','Karanglo','ANGUS',v_user,'2028-07-01','2028-07-01');
  begin
    perform public.kibar_archive_latest_service('insemination','aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa4','test');
    raise exception 'TEST_EXPECTED_MIXED_IDENTITY_DENIAL';
  exception when others then
    if sqlerrm='TEST_EXPECTED_MIXED_IDENTITY_DENIAL' then raise; end if;
    if position('Timeline belum lengkap' in sqlerrm)=0 then raise; end if;
  end;
end;
$tests$;
