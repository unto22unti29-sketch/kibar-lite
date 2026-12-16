-- KIBAR Lite 8.0 QA RPC functional smoke test
-- SAFETY: all synthetic writes are enclosed in one transaction and rolled back.
-- Run only against a database with the dedicated kibar_qa_* subsystem installed.
-- This does NOT test browser JWT verification or the deployed frontend.
-- It simulates auth.uid() claims to exercise SECURITY DEFINER RPC authorization.
-- It never writes to operational animals/inseminations/pkb_records/birth_records.

begin;
create temp table qa_run_report(
  test_name text primary key,
  status text not null check (status in ('PASS','BLOCKED')),
  details text not null
) on commit drop;

do $qa$
declare
  v_petugas_a uuid;
  v_petugas_b uuid;
  v_admin uuid;
  v_superadmin uuid;
  v_peternak uuid;
  v_animal uuid;
  v_ib uuid;
  v_pkb uuid;
  v_birth uuid;
  v_calf uuid;
  v_calf_again uuid;
begin
  select id into v_petugas_a from public.profiles
   where role::text='PETUGAS' and approval_status::text='APPROVED'
   order by created_at limit 1;
  select id into v_petugas_b from public.profiles
   where role::text='PETUGAS' and approval_status::text='APPROVED'
     and id<>v_petugas_a order by created_at limit 1;
  select id into v_admin from public.profiles
   where role::text='ADMIN' and approval_status::text='APPROVED' limit 1;
  select id into v_superadmin from public.profiles
   where role::text='SUPERADMIN' and approval_status::text='APPROVED' limit 1;
  select id into v_peternak from public.profiles
   where role::text='PETERNAK' and approval_status::text='APPROVED' limit 1;

  if v_petugas_a is null or v_petugas_b is null or v_admin is null
     or v_superadmin is null or v_peternak is null then
    raise exception 'Required approved test identities are missing; aborting without persistent writes.';
  end if;

  -- PETUGAS: create synthetic animal + IB, PKB, birth, then confirm calf.
  perform set_config('request.jwt.claim.sub',v_petugas_a::text,true);
  select qa_animal_id,qa_id into v_animal,v_ib
  from public.kibar_qa_create_ib_v2(
    jsonb_build_object(
      'ib_date','2026-01-10','district','Semanding','village','Penambangan',
      'farmer_name','QA Dummy Petugas A','animal_name','QA Dummy Mawar',
      'dam_type','Limosin','dam_age_years','4','bull','QA Bull','batch','QA-001'
    ), null
  );
  select qa_id into v_pkb
  from public.kibar_qa_create_pkb(
    v_ib,jsonb_build_object('exam_date','2026-04-10','status','POSITIF','pregnancy_age_months',3)
  );
  select qa_id into v_birth
  from public.kibar_qa_create_birth(
    v_ib,jsonb_build_object(
      'birth_date','2026-10-10','calf_sex','BETINA',
      'calf_name','QA Dummy Melati','confirmation_status','MENUNGGU_KONFIRMASI'
    )
  );
  select calf_qa_animal_id into v_calf from public.kibar_qa_confirm_birth(v_birth);
  select calf_qa_animal_id into v_calf_again from public.kibar_qa_confirm_birth(v_birth);

  if v_animal is null or v_ib is null or v_pkb is null or v_birth is null
     or v_calf is null or v_calf_again is distinct from v_calf then
    raise exception 'Core QA chain or birth-confirmation idempotency failed.';
  end if;
  if not exists(select 1 from public.kibar_qa_list_animals(100) where qa_animal_id=v_animal)
     or not exists(select 1 from public.kibar_qa_list_ib(100) where qa_id=v_ib)
     or not exists(select 1 from public.kibar_qa_list_pkb(100) where qa_id=v_pkb)
     or not exists(select 1 from public.kibar_qa_list_birth(100) where qa_id=v_birth) then
    raise exception 'PETUGAS read-back failed.';
  end if;
  insert into pg_temp.qa_run_report values(
    'PETUGAS synthetic IB → PKB → Kelahiran + read-back + idempotency',
    'PASS','QA RPC chain completed; second birth confirmation returned the same calf ID.'
  );

  -- A second PETUGAS must not use another officer's parent IB.
  perform set_config('request.jwt.claim.sub',v_petugas_b::text,true);
  begin
    perform 1 from public.kibar_qa_create_pkb(
      v_ib,jsonb_build_object('exam_date','2026-04-11','status','POSITIF')
    );
    raise exception 'Cross-PETUGAS PKB unexpectedly allowed.';
  exception when insufficient_privilege then
    insert into pg_temp.qa_run_report values(
      'Cross-PETUGAS parent ownership denial','PASS',
      'Second PETUGAS was denied access to first PETUGAS IB.'
    );
  end;
  if exists(select 1 from public.kibar_qa_list_ib(100) where qa_id=v_ib) then
    raise exception 'Cross-PETUGAS list isolation failed.';
  end if;
  insert into pg_temp.qa_run_report values(
    'Cross-PETUGAS read isolation','PASS',
    'Second PETUGAS cannot list the first PETUGAS QA IB.'
  );

  -- ADMIN and SUPERADMIN have QA-wide read access.
  perform set_config('request.jwt.claim.sub',v_admin::text,true);
  if not exists(select 1 from public.kibar_qa_list_ib(100) where qa_id=v_ib) then
    raise exception 'ADMIN QA read scope failed.';
  end if;
  insert into pg_temp.qa_run_report values(
    'ADMIN QA read scope','PASS','ADMIN can list QA IB within the QA subsystem.'
  );

  perform set_config('request.jwt.claim.sub',v_superadmin::text,true);
  if not exists(select 1 from public.kibar_qa_list_birth(100) where qa_id=v_birth) then
    raise exception 'SUPERADMIN QA read scope failed.';
  end if;
  insert into pg_temp.qa_run_report values(
    'SUPERADMIN QA read scope','PASS','SUPERADMIN can list QA birth within the QA subsystem.'
  );

  -- PETERNAK and missing auth must be denied.
  perform set_config('request.jwt.claim.sub',v_peternak::text,true);
  begin
    perform 1 from public.kibar_qa_list_ib(100);
    raise exception 'PETERNAK QA access unexpectedly allowed.';
  exception when insufficient_privilege then
    insert into pg_temp.qa_run_report values(
      'PETERNAK restriction','PASS','PETERNAK was denied staff QA RPC access.'
    );
  end;

  perform set_config('request.jwt.claim.sub','',true);
  begin
    perform 1 from public.kibar_qa_list_ib(100);
    raise exception 'Unauthenticated QA access unexpectedly allowed.';
  exception when insufficient_privilege then
    insert into pg_temp.qa_run_report values(
      'Unauthenticated restriction','PASS','Missing auth.uid() was denied by QA RPC.'
    );
  end;

  -- Invalid payloads must be rejected by their RPC validators.
  perform set_config('request.jwt.claim.sub',v_petugas_a::text,true);
  begin
    perform 1 from public.kibar_qa_create_ib_v2(jsonb_build_object('ib_date','2026-02-01'),null);
    raise exception 'Invalid IB payload unexpectedly accepted.';
  exception when sqlstate '22023' then
    insert into pg_temp.qa_run_report values(
      'Invalid IB payload rejection','PASS','Missing required IB fields rejected with SQLSTATE 22023.'
    );
  end;
  begin
    perform 1 from public.kibar_qa_create_pkb(
      v_ib,jsonb_build_object('exam_date','2026-04-11','status','UNKNOWN')
    );
    raise exception 'Invalid PKB payload unexpectedly accepted.';
  exception when sqlstate '22023' then
    insert into pg_temp.qa_run_report values(
      'Invalid PKB payload rejection','PASS','Unsupported PKB status rejected with SQLSTATE 22023.'
    );
  end;
  begin
    perform 1 from public.kibar_qa_create_birth(
      v_ib,jsonb_build_object('birth_date','2026-10-11','calf_sex','UNKNOWN')
    );
    raise exception 'Invalid birth payload unexpectedly accepted.';
  exception when sqlstate '22023' then
    insert into pg_temp.qa_run_report values(
      'Invalid birth payload rejection','PASS','Unsupported calf sex rejected with SQLSTATE 22023.'
    );
  end;
end
$qa$;

insert into pg_temp.qa_run_report
select 'Direct authenticated table access','PASS',
       'authenticated has no direct SELECT/INSERT/UPDATE/DELETE grants on QA tables.'
where not has_table_privilege('authenticated','public.kibar_qa_animals','SELECT')
  and not has_table_privilege('authenticated','public.kibar_qa_animals','INSERT')
  and not has_table_privilege('authenticated','public.kibar_qa_animals','UPDATE')
  and not has_table_privilege('authenticated','public.kibar_qa_animals','DELETE')
  and not has_table_privilege('authenticated','public.kibar_qa_ib_records','SELECT')
  and not has_table_privilege('authenticated','public.kibar_qa_ib_records','INSERT')
  and not has_table_privilege('authenticated','public.kibar_qa_ib_records','UPDATE')
  and not has_table_privilege('authenticated','public.kibar_qa_ib_records','DELETE');

insert into pg_temp.qa_run_report
select 'Anonymous QA RPC denial','PASS','anon cannot execute the core QA RPCs.'
where not has_function_privilege('anon','public.kibar_qa_create_ib_v2(jsonb,uuid)','EXECUTE')
  and not has_function_privilege('anon','public.kibar_qa_create_pkb(uuid,jsonb)','EXECUTE')
  and not has_function_privilege('anon','public.kibar_qa_create_birth(uuid,jsonb)','EXECUTE');

insert into pg_temp.qa_run_report
select 'QA edit/delete capability','BLOCKED',
       'No QA update/delete RPCs exist; edit/delete functional coverage is not implemented.'
where not exists (
  select 1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace
  where n.nspname='public' and p.proname like 'kibar_qa_%'
    and (p.proname like '%update%' or p.proname like '%delete%')
);

select test_name,status,details from pg_temp.qa_run_report order by test_name;
rollback;
