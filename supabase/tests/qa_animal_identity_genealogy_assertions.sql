\set ON_ERROR_STOP on
do $$
declare
 v_user uuid := '11111111-1111-4111-8111-111111111111';
 v_mother uuid; v_ib uuid; v_repeat uuid; v_birth uuid; v_calf uuid;
 v_second_ib uuid; v_second_birth uuid; v_grandcalf uuid;
 v_result record;
begin
 select qa_animal_id,qa_id into v_mother,v_ib
 from public.kibar_qa_create_ib_v2(jsonb_build_object(
  'ib_date','2026-01-01','district','Tuban','village','Latsari',
  'farmer_name','QA Farmer','animal_name','QA Mother','dam_type','Lokal','dam_age_years',4
 ),null);
 select qa_animal_id,qa_id into v_repeat,v_second_ib
 from public.kibar_qa_create_ib_v2(jsonb_build_object(
  'ib_date','2026-02-01','district','Tuban','village','Latsari',
  'farmer_name','QA Farmer','animal_name','QA Mother','dam_type','Lokal','dam_age_years',4
 ),v_mother);
 if v_repeat<>v_mother then raise exception 'QA repeat IB did not reuse permanent identity'; end if;
 insert into public.kibar_qa_birth_records(qa_ib_id,created_by,payload)
 values(v_ib,v_user,jsonb_build_object('birth_date','2026-10-01','calf_name','QA Calf','calf_sex','BETINA','confirmation_status','MENUNGGU_KONFIRMASI'))
 returning id into v_birth;
 if exists(select 1 from public.kibar_qa_animal_parentage where qa_birth_record_id=v_birth) then raise exception 'Pending QA birth created parentage'; end if;
 select * into v_result from public.kibar_qa_confirm_birth(v_birth);
 v_calf:=v_result.calf_qa_animal_id;
 if v_calf is null or v_calf=v_mother then raise exception 'QA confirmed birth did not create distinct calf identity'; end if;
 if not exists(select 1 from public.kibar_qa_animal_parentage where qa_birth_record_id=v_birth and mother_qa_animal_id=v_mother and calf_qa_animal_id=v_calf) then raise exception 'QA parentage edge missing'; end if;
 select qa_animal_id,qa_id into v_repeat,v_second_ib
 from public.kibar_qa_create_ib_v2(jsonb_build_object(
  'ib_date','2026-11-01','district','Tuban','village','Latsari',
  'farmer_name','QA Farmer','animal_name','QA Calf','dam_type','Lokal','dam_age_years',2
 ),v_calf);
 if v_repeat<>v_calf then raise exception 'QA calf could not become next-generation mother'; end if;
 insert into public.kibar_qa_birth_records(qa_ib_id,created_by,payload)
 values(v_second_ib,v_user,jsonb_build_object('birth_date','2027-08-01','calf_name','QA Grandcalf','calf_sex','JANTAN','confirmation_status','MENUNGGU_KONFIRMASI'))
 returning id into v_second_birth;
 select * into v_result from public.kibar_qa_confirm_birth(v_second_birth);
 v_grandcalf:=v_result.calf_qa_animal_id;
 if v_grandcalf is null or not exists(select 1 from public.kibar_qa_animal_parentage where mother_qa_animal_id=v_calf and calf_qa_animal_id=v_grandcalf) then raise exception 'QA second-generation parentage missing'; end if;
 raise notice 'PASS: QA repeat IB, pending birth, confirmation-only calf, parentage and two generations';
end $$;
