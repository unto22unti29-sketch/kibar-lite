-- Runs after the shared archive fixture and the legacy reconciliation migration.
create table if not exists public.animals (
  id uuid primary key,
  created_by uuid not null,
  farmer_profile_id uuid,
  farmer_name text not null,
  animal_name text not null,
  district text not null,
  village text not null,
  dam_type text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.inseminations add column if not exists updated_at timestamptz not null default now();
insert into public.profiles(id,role,approval_status) values
 ('33333333-3333-4333-8333-333333333333','ADMIN','APPROVED'),
 ('11111111-1111-4111-8111-111111111111','PETUGAS','APPROVED')
on conflict(id) do update set role=excluded.role,approval_status=excluded.approval_status;

do $tests$
declare
  v_admin uuid := '33333333-3333-4333-8333-333333333333';
  v_petugas uuid := '11111111-1111-4111-8111-111111111111';
  v_ib uuid := 'dddddddd-dddd-4ddd-8ddd-ddddddddddd1';
  v_animal uuid := 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeee1';
  v_animal2 uuid := 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeee2';
begin
  insert into public.inseminations(id,created_by,ib_date,district,village,farmer_name,animal_name,dam_type,animal_id)
  values(v_ib,v_petugas,'2027-12-17','Kerek','Karanglo','Kemal','Poi','ANGUS',null);

  insert into public.animals(id,created_by,farmer_name,animal_name,district,village,dam_type)
  values(v_animal,v_petugas,'Kemal','Poi','Kerek','Karanglo','ANGUS');

  perform set_config('request.jwt.claim.sub',v_petugas::text,true);
  begin
    perform public.kibar_reconcile_legacy_ib(v_ib,v_animal,'test petugas denial');
    raise exception 'TEST_EXPECTED_ADMIN_DENIAL';
  exception when others then
    if sqlerrm='TEST_EXPECTED_ADMIN_DENIAL' then raise; end if;
    if position('Hanya ADMIN atau SUPERADMIN' in sqlerrm)=0 then raise; end if;
  end;

  perform set_config('request.jwt.claim.sub',v_admin::text,true);
  begin
    perform public.kibar_reconcile_legacy_ib(v_ib,'ffffffff-ffff-4fff-8fff-ffffffffffff','missing animal');
    raise exception 'TEST_EXPECTED_MISSING_ANIMAL';
  exception when others then
    if sqlerrm='TEST_EXPECTED_MISSING_ANIMAL' then raise; end if;
    if position('Identitas ternak tujuan tidak ditemukan' in sqlerrm)=0 then raise; end if;
  end;

  perform public.kibar_reconcile_legacy_ib(v_ib,v_animal,'Identitas dan petugas cocok persis');
  if (select animal_id from public.inseminations where id=v_ib) is distinct from v_animal then
    raise exception 'Reconciliation did not attach the permanent animal ID';
  end if;
  if not exists(select 1 from public.kibar_audit_logs where entity_id=v_ib and action='LEGACY_IB_RECONCILED') then
    raise exception 'Reconciliation audit event was not recorded';
  end if;

  -- A second exact candidate must fail closed rather than choosing arbitrarily.
  insert into public.inseminations(id,created_by,ib_date,district,village,farmer_name,animal_name,dam_type,animal_id)
  values('dddddddd-dddd-4ddd-8ddd-ddddddddddd2',v_petugas,'2027-12-18','Kerek','Karanglo','Kemal','Poi','ANGUS',null);
  insert into public.animals(id,created_by,farmer_name,animal_name,district,village,dam_type)
  values(v_animal2,v_petugas,'Kemal','Poi','Kerek','Karanglo','ANGUS');
  begin
    perform public.kibar_reconcile_legacy_ib('dddddddd-dddd-4ddd-8ddd-ddddddddddd2',v_animal,'ambiguous candidates');
    raise exception 'TEST_EXPECTED_AMBIGUOUS_DENIAL';
  exception when others then
    if sqlerrm='TEST_EXPECTED_AMBIGUOUS_DENIAL' then raise; end if;
    if position('Kandidat identitas tidak tunggal' in sqlerrm)=0 then raise; end if;
  end;
  if (select animal_id from public.inseminations where id='dddddddd-dddd-4ddd-8ddd-ddddddddddd2') is not null then
    raise exception 'Ambiguous reconciliation must not modify the legacy IB';
  end if;
end;
$tests$;
