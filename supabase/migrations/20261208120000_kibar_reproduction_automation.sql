-- KIBAR Lite reproduction automation rules
-- Additive migration. Do not remove or rewrite existing operational records.

create schema if not exists private;

alter table public.pkb_records
  add column if not exists is_manual_override boolean not null default false,
  add column if not exists is_superseded boolean not null default false,
  add column if not exists updated_by uuid references public.profiles(id),
  add column if not exists updated_at timestamptz not null default now(),
  add column if not exists correction_reason text;

alter table public.birth_records
  add column if not exists is_manual_override boolean not null default false,
  add column if not exists is_superseded boolean not null default false,
  add column if not exists updated_by uuid references public.profiles(id),
  add column if not exists updated_at timestamptz not null default now(),
  add column if not exists correction_reason text,
  add column if not exists expected_birth_date date,
  add column if not exists recommended_calf_sex text
    check (recommended_calf_sex is null or recommended_calf_sex in ('JANTAN','BETINA')),
  add column if not exists sex_overridden boolean not null default false;

-- The existing UI previously saved manually entered PKB rows with is_automatic=true.
-- There was no prior database automation trigger/job for PKB, so normalize these legacy
-- UI-created rows as manual before enabling the new automation.
update public.pkb_records
   set is_automatic = false
 where is_automatic = true
   and created_by is not null;

create unique index if not exists pkb_one_automatic_row_per_ib
  on public.pkb_records(insemination_id)
  where is_automatic = true;

-- PETUGAS may read and edit automatically generated reports without ADMIN approval.
drop policy if exists approved_petugas_read_automatic_pkb on public.pkb_records;
create policy approved_petugas_read_automatic_pkb
  on public.pkb_records for select to authenticated
  using (
    is_automatic = true
    and exists (
      select 1 from public.profiles p
      where p.id = (select auth.uid())
        and p.role = 'PETUGAS'::public.kibar_role
        and p.approval_status = 'APPROVED'::public.kibar_approval_status
    )
  );

drop policy if exists approved_petugas_update_automatic_pkb on public.pkb_records;
create policy approved_petugas_update_automatic_pkb
  on public.pkb_records for update to authenticated
  using (
    is_automatic = true
    and exists (
      select 1 from public.profiles p
      where p.id = (select auth.uid())
        and p.role = 'PETUGAS'::public.kibar_role
        and p.approval_status = 'APPROVED'::public.kibar_approval_status
    )
  )
  with check (
    is_automatic = true
    and exists (
      select 1 from public.profiles p
      where p.id = (select auth.uid())
        and p.role = 'PETUGAS'::public.kibar_role
        and p.approval_status = 'APPROVED'::public.kibar_approval_status
    )
  );

drop policy if exists approved_petugas_read_automatic_births on public.birth_records;
create policy approved_petugas_read_automatic_births
  on public.birth_records for select to authenticated
  using (
    is_automatic = true
    and exists (
      select 1 from public.profiles p
      where p.id = (select auth.uid())
        and p.role = 'PETUGAS'::public.kibar_role
        and p.approval_status = 'APPROVED'::public.kibar_approval_status
    )
  );

drop policy if exists approved_petugas_update_automatic_births on public.birth_records;
create policy approved_petugas_update_automatic_births
  on public.birth_records for update to authenticated
  using (
    is_automatic = true
    and exists (
      select 1 from public.profiles p
      where p.id = (select auth.uid())
        and p.role = 'PETUGAS'::public.kibar_role
        and p.approval_status = 'APPROVED'::public.kibar_approval_status
    )
  )
  with check (
    is_automatic = true
    and exists (
      select 1 from public.profiles p
      where p.id = (select auth.uid())
        and p.role = 'PETUGAS'::public.kibar_role
        and p.approval_status = 'APPROVED'::public.kibar_approval_status
    )
  );

create or replace function private.kibar_audit_reproduction_changes()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_source text := case
    when current_setting('kibar.automation_running', true) = 'on' then 'AUTOMATION'
    else 'USER'
  end;
begin
  new.updated_at := now();
  if v_source = 'USER' then
    new.updated_by := auth.uid();
    if old.is_automatic then
      new.is_manual_override := true;
    end if;
  end if;

  insert into public.kibar_audit_logs
    (actor_id, entity_type, entity_id, action, old_values, new_values, source)
  values
    (auth.uid(), tg_table_name, new.id, 'UPDATE',
     to_jsonb(old), to_jsonb(new), v_source);

  return new;
end;
$$;

drop trigger if exists audit_pkb_reproduction_changes on public.pkb_records;
create trigger audit_pkb_reproduction_changes
  before update on public.pkb_records
  for each row execute function private.kibar_audit_reproduction_changes();

drop trigger if exists audit_birth_reproduction_changes on public.birth_records;
create trigger audit_birth_reproduction_changes
  before update on public.birth_records
  for each row execute function private.kibar_audit_reproduction_changes();

create or replace function private.kibar_process_reproduction_automation(
  p_today date default (now() at time zone 'Asia/Jakarta')::date
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_pkb_count integer := 0;
  v_birth_count integer := 0;
  v_cancelled_pkb integer := 0;
  v_cancelled_birth integer := 0;
  v_rows integer := 0;
begin
  -- Trigger callers must be approved operational staff; scheduled calls run as postgres.
  if auth.uid() is not null and not exists (
    select 1 from public.profiles p
    where p.id = auth.uid()
      and p.approval_status = 'APPROVED'::public.kibar_approval_status
      and p.role in ('SUPERADMIN'::public.kibar_role, 'ADMIN'::public.kibar_role, 'PETUGAS'::public.kibar_role)
  ) then
    raise exception 'Not authorized to process KIBAR reproduction automation';
  end if;

  perform set_config('kibar.automation_running', 'on', true);

  -- An IB ulang supersedes automatic results tied to earlier IB records for the same
  -- natural animal key. Keep the old rows as history; do not delete them.
  with latest as (
    select distinct on (
      lower(trim(coalesce(i.animal_name,''))),
      lower(trim(coalesce(i.farmer_name,''))),
      lower(trim(coalesce(i.district,''))),
      lower(trim(coalesce(i.village,'')))
    ) i.id,
      lower(trim(coalesce(i.animal_name,''))) as animal_key,
      lower(trim(coalesce(i.farmer_name,''))) as farmer_key,
      lower(trim(coalesce(i.district,''))) as district_key,
      lower(trim(coalesce(i.village,''))) as village_key
    from public.inseminations i
    where nullif(trim(i.animal_name),'') is not null
      and nullif(trim(i.farmer_name),'') is not null
      and nullif(trim(i.district),'') is not null
      and nullif(trim(i.village),'') is not null
    order by
      lower(trim(coalesce(i.animal_name,''))),
      lower(trim(coalesce(i.farmer_name,''))),
      lower(trim(coalesce(i.district,''))),
      lower(trim(coalesce(i.village,''))),
      i.ib_date desc, i.created_at desc, i.id desc
  ),
  older as (
    select i.id
    from public.inseminations i
    join latest l
      on lower(trim(coalesce(i.animal_name,''))) = l.animal_key
     and lower(trim(coalesce(i.farmer_name,''))) = l.farmer_key
     and lower(trim(coalesce(i.district,''))) = l.district_key
     and lower(trim(coalesce(i.village,''))) = l.village_key
    where i.id <> l.id
  )
  update public.pkb_records p
     set status = 'NEGATIF'::public.kibar_pkb_status,
         is_superseded = true,
         correction_reason = coalesce(p.correction_reason, 'Diperbarui otomatis karena terdapat IB ulang yang lebih baru.'),
         updated_at = now()
   where p.insemination_id in (select id from older)
     and p.is_automatic = true
     and p.is_manual_override = false
     and p.is_superseded = false;
  get diagnostics v_cancelled_pkb = row_count;

  with latest as (
    select distinct on (
      lower(trim(coalesce(i.animal_name,''))),
      lower(trim(coalesce(i.farmer_name,''))),
      lower(trim(coalesce(i.district,''))),
      lower(trim(coalesce(i.village,'')))
    ) i.id, i.animal_name, i.farmer_name, i.district, i.village, i.ib_date, i.created_by
    from public.inseminations i
    where nullif(trim(i.animal_name),'') is not null
      and nullif(trim(i.farmer_name),'') is not null
      and nullif(trim(i.district),'') is not null
      and nullif(trim(i.village),'') is not null
    order by
      lower(trim(coalesce(i.animal_name,''))),
      lower(trim(coalesce(i.farmer_name,''))),
      lower(trim(coalesce(i.district,''))),
      lower(trim(coalesce(i.village,''))),
      i.ib_date desc, i.created_at desc, i.id desc
  )
  update public.birth_records b
     set confirmation_status = 'DIBATALKAN',
         is_superseded = true,
         correction_reason = coalesce(b.correction_reason, 'Jadwal dibatalkan otomatis karena terdapat IB ulang yang lebih baru.'),
         updated_at = now()
   where b.insemination_id in (
     select old_i.id
     from public.inseminations old_i
     join latest l
       on lower(trim(coalesce(old_i.animal_name,''))) = lower(trim(coalesce(l.animal_name,'')))
      and lower(trim(coalesce(old_i.farmer_name,''))) = lower(trim(coalesce(l.farmer_name,'')))
      and lower(trim(coalesce(old_i.district,''))) = lower(trim(coalesce(l.district,'')))
      and lower(trim(coalesce(old_i.village,''))) = lower(trim(coalesce(l.village,'')))
     where old_i.id <> l.id
   )
     and b.is_automatic = true
     and b.is_manual_override = false
     and b.confirmation_status <> 'DIBATALKAN';
  get diagnostics v_cancelled_birth = row_count;

  -- Create one automatic PKB row per latest IB after four calendar months.
  with latest as (
    select distinct on (
      lower(trim(coalesce(i.animal_name,''))),
      lower(trim(coalesce(i.farmer_name,''))),
      lower(trim(coalesce(i.district,''))),
      lower(trim(coalesce(i.village,'')))
    ) i.id, i.ib_date, i.created_by
    from public.inseminations i
    where nullif(trim(i.animal_name),'') is not null
      and nullif(trim(i.farmer_name),'') is not null
      and nullif(trim(i.district),'') is not null
      and nullif(trim(i.village),'') is not null
    order by
      lower(trim(coalesce(i.animal_name,''))),
      lower(trim(coalesce(i.farmer_name,''))),
      lower(trim(coalesce(i.district,''))),
      lower(trim(coalesce(i.village,''))),
      i.ib_date desc, i.created_at desc, i.id desc
  ),
  ins as (
    insert into public.pkb_records
      (insemination_id, created_by, exam_date, status, pregnancy_age_months, is_automatic, is_manual_override, is_superseded)
    select l.id, l.created_by, p_today,
           'POSITIF'::public.kibar_pkb_status,
           (extract(year from age(p_today::timestamp, l.ib_date::timestamp)) * 12
             + extract(month from age(p_today::timestamp, l.ib_date::timestamp)))::numeric,
           true, false, false
    from latest l
    where (l.ib_date + interval '4 months')::date <= p_today
      and not exists (
        select 1 from public.pkb_records p
        where p.insemination_id = l.id and p.is_automatic = true
      )
      and not exists (
        select 1 from public.pkb_records p
        where p.insemination_id = l.id and p.is_automatic = false
      )
    on conflict do nothing
    returning id
  )
  select count(*) into v_pkb_count from ins;

  -- A negative current PKB (manual or a petugas correction) cancels an unedited automatic birth schedule.
  with latest as (
    select distinct on (
      lower(trim(coalesce(i.animal_name,''))),
      lower(trim(coalesce(i.farmer_name,''))),
      lower(trim(coalesce(i.district,''))),
      lower(trim(coalesce(i.village,'')))
    ) i.id,
      lower(trim(coalesce(i.animal_name,''))) as animal_key,
      lower(trim(coalesce(i.farmer_name,''))) as farmer_key,
      lower(trim(coalesce(i.district,''))) as district_key,
      lower(trim(coalesce(i.village,''))) as village_key
    from public.inseminations i
    where nullif(trim(i.animal_name),'') is not null
      and nullif(trim(i.farmer_name),'') is not null
      and nullif(trim(i.district),'') is not null
      and nullif(trim(i.village),'') is not null
    order by
      lower(trim(coalesce(i.animal_name,''))),
      lower(trim(coalesce(i.farmer_name,''))),
      lower(trim(coalesce(i.district,''))),
      lower(trim(coalesce(i.village,''))),
      i.ib_date desc, i.created_at desc, i.id desc
  ),
  pkb_state as (
    select distinct on (p.insemination_id) p.insemination_id, p.status
    from public.pkb_records p
    where p.is_superseded = false
    order by p.insemination_id,
      case when p.is_automatic = false then 0 else 1 end,
      p.exam_date desc, p.created_at desc
  )
  update public.birth_records b
     set confirmation_status = 'DIBATALKAN',
         is_superseded = true,
         correction_reason = coalesce(b.correction_reason, 'Jadwal kelahiran otomatis dibatalkan karena hasil PKB terakhir Tidak Bunting.'),
         updated_at = now()
   where b.insemination_id in (
     select l.id from latest l
     join pkb_state ps on ps.insemination_id = l.id
     where ps.status = 'NEGATIF'::public.kibar_pkb_status
   )
     and b.is_automatic = true
     and b.is_manual_override = false
     and b.confirmation_status <> 'DIBATALKAN';
  get diagnostics v_rows = row_count;
  v_cancelled_birth := v_cancelled_birth + v_rows;

  -- A manual PKB result takes precedence over an automatic result for the same IB.
  -- If multiple manual examinations exist, the latest examination date wins.
  with latest as (
    select distinct on (
      lower(trim(coalesce(i.animal_name,''))),
      lower(trim(coalesce(i.farmer_name,''))),
      lower(trim(coalesce(i.district,''))),
      lower(trim(coalesce(i.village,'')))
    ) i.id, i.ib_date, i.created_by
    from public.inseminations i
    where nullif(trim(i.animal_name),'') is not null
      and nullif(trim(i.farmer_name),'') is not null
      and nullif(trim(i.district),'') is not null
      and nullif(trim(i.village),'') is not null
    order by
      lower(trim(coalesce(i.animal_name,''))),
      lower(trim(coalesce(i.farmer_name,''))),
      lower(trim(coalesce(i.district,''))),
      lower(trim(coalesce(i.village,''))),
      i.ib_date desc, i.created_at desc, i.id desc
  ),
  pkb_state as (
    select distinct on (p.insemination_id) p.insemination_id, p.status
    from public.pkb_records p
    where p.is_superseded = false
    order by p.insemination_id,
      case when p.is_automatic = false then 0 else 1 end,
      p.exam_date desc, p.created_at desc
  ),
  ins as (
    insert into public.birth_records
      (insemination_id, created_by, birth_date, expected_birth_date,
       calf_name, calf_age_months, calf_age_days, is_automatic,
       is_manual_override, is_superseded, confirmation_status,
       calf_sex, recommended_calf_sex, sex_overridden)
    select l.id, l.created_by, (l.ib_date + interval '9 months 12 days')::date,
           (l.ib_date + interval '9 months 12 days')::date,
           null, 0, 0, true, false, false, 'MENUNGGU_KONFIRMASI',
           case when extract(day from (l.ib_date + interval '9 months 12 days')::date)::int % 2 = 0 then 'JANTAN' else 'BETINA' end,
           case when extract(day from (l.ib_date + interval '9 months 12 days')::date)::int % 2 = 0 then 'JANTAN' else 'BETINA' end,
           false
    from latest l
    join pkb_state ps on ps.insemination_id = l.id and ps.status = 'POSITIF'::public.kibar_pkb_status
    where (l.ib_date + interval '9 months 12 days')::date <= p_today
      and not exists (select 1 from public.birth_records b where b.insemination_id = l.id)
    on conflict (insemination_id) do nothing
    returning id
  )
  select count(*) into v_birth_count from ins;

  return jsonb_build_object(
    'pkb_created', v_pkb_count,
    'birth_created', v_birth_count,
    'old_pkb_superseded', v_cancelled_pkb,
    'old_birth_cancelled', v_cancelled_birth,
    'evaluated_on', p_today
  );
end;
$$;

-- Internal-only execution; triggers and the scheduled job invoke this function.
revoke all on function private.kibar_process_reproduction_automation(date) from public, anon, authenticated;
revoke all on function private.kibar_audit_reproduction_changes() from public, anon, authenticated;

create or replace function private.kibar_run_reproduction_automation_trigger()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if current_setting('kibar.automation_running', true) = 'on' then
    return null;
  end if;
  perform private.kibar_process_reproduction_automation((now() at time zone 'Asia/Jakarta')::date);
  return coalesce(new, old);
end;
$$;
revoke all on function private.kibar_run_reproduction_automation_trigger() from public, anon, authenticated;

drop trigger if exists kibar_reproduction_after_ib on public.inseminations;
create trigger kibar_reproduction_after_ib
  after insert or update of ib_date, animal_name, farmer_name, district, village
  on public.inseminations
  for each statement execute function private.kibar_run_reproduction_automation_trigger();

drop trigger if exists kibar_reproduction_after_manual_pkb on public.pkb_records;
create trigger kibar_reproduction_after_manual_pkb
  after insert or update of status, exam_date, is_automatic
  on public.pkb_records
  for each statement execute function private.kibar_run_reproduction_automation_trigger();

-- Run periodically for due dates and catch-up. Re-running is idempotent.
select cron.schedule(
  'kibar-reproduction-automation',
  '*/15 * * * *',
  $$select private.kibar_process_reproduction_automation((now() at time zone 'Asia/Jakarta')::date);$$
);
