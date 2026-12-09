-- KIBAR Lite v1.1: automatic PKB positive at IB + 4 calendar months
-- Apply only after review/backup. This migration is committed to the development branch;
-- it is NOT applied to the connected production database by this change.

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

create table if not exists public.kibar_birth_followups (
  id uuid primary key default gen_random_uuid(),
  insemination_id uuid not null references public.inseminations(id) on delete cascade,
  expected_birth_date date not null,
  is_superseded boolean not null default false,
  created_at timestamptz not null default now(),
  unique (insemination_id)
);

alter table public.kibar_birth_followups enable row level security;
revoke all on public.kibar_birth_followups from anon;
grant select on public.kibar_birth_followups to authenticated;

drop policy if exists approved_staff_read_birth_followups on public.kibar_birth_followups;
create policy approved_staff_read_birth_followups
on public.kibar_birth_followups for select to authenticated
using (exists (
  select 1 from public.profiles p
  where p.id = (select auth.uid())
    and p.role in ('SUPERADMIN'::public.kibar_role,'ADMIN'::public.kibar_role,'PETUGAS'::public.kibar_role)
    and p.approval_status = 'APPROVED'::public.kibar_approval_status
));

-- Reproduction audit trigger: staff corrections are recorded and marked manual.
create or replace function private.kibar_audit_reproduction_changes()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare
  v_source text := case when current_setting('kibar.automation_running', true) = 'on'
    then 'AUTOMATION' else 'USER' end;
begin
  new.updated_at := now();
  if v_source = 'USER' then
    new.updated_by := auth.uid();
    if old.is_automatic then new.is_manual_override := true; end if;
  end if;
  insert into public.kibar_audit_logs
    (actor_id, entity_type, entity_id, action, old_values, new_values, source)
  values
    (auth.uid(), tg_table_name, new.id, 'UPDATE', to_jsonb(old), to_jsonb(new), v_source);
  return new;
end;
$$;
revoke all on function private.kibar_audit_reproduction_changes() from public, anon, authenticated;

drop trigger if exists audit_pkb_reproduction_changes on public.pkb_records;
create trigger audit_pkb_reproduction_changes before update on public.pkb_records
for each row execute function private.kibar_audit_reproduction_changes();
drop trigger if exists audit_birth_reproduction_changes on public.birth_records;
create trigger audit_birth_reproduction_changes before update on public.birth_records
for each row execute function private.kibar_audit_reproduction_changes();

-- A newer IB for the same explicitly recorded animal identity supersedes old automatic outcomes.
-- Matching is conservative: same farmer name, animal name, village and district (case/space normalized).
create or replace function private.kibar_supersede_prior_automation()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  update public.pkb_records p
     set is_superseded = true
   where p.is_automatic = true and coalesce(p.is_superseded,false) = false
     and exists (
       select 1 from public.inseminations old
       where old.id = p.insemination_id and old.ib_date < new.ib_date
         and lower(trim(old.farmer_name)) = lower(trim(new.farmer_name))
         and lower(trim(old.animal_name)) = lower(trim(new.animal_name))
         and lower(trim(old.district)) = lower(trim(new.district))
         and lower(trim(old.village)) = lower(trim(new.village))
     );
  update public.kibar_birth_followups f
     set is_superseded = true
   where f.is_superseded = false
     and exists (
       select 1 from public.inseminations old
       where old.id = f.insemination_id and old.ib_date < new.ib_date
         and lower(trim(old.farmer_name)) = lower(trim(new.farmer_name))
         and lower(trim(old.animal_name)) = lower(trim(new.animal_name))
         and lower(trim(old.district)) = lower(trim(new.district))
         and lower(trim(old.village)) = lower(trim(new.village))
     );
  return new;
end;
$$;
revoke all on function private.kibar_supersede_prior_automation() from public, anon, authenticated;
drop trigger if exists supersede_prior_reproduction_automation on public.inseminations;
create trigger supersede_prior_reproduction_automation
after insert on public.inseminations
for each row execute function private.kibar_supersede_prior_automation();

-- Daily job uses Jakarta calendar date. It creates PKB positive exactly on/after IB + 4 calendar months,
-- only for the latest IB in the conservative identity group, and never overrides a manual PKB.
create or replace function private.kibar_process_reproduction_automation()
returns void language plpgsql security definer set search_path = ''
as $$
declare
  v_today date := (now() at time zone 'Asia/Jakarta')::date;
  r record;
  v_due date;
begin
  perform set_config('kibar.automation_running','on',true);
  for r in
    select i.*
      from public.inseminations i
     where i.ib_date + interval '4 months' <= v_today
       and not exists (
         select 1 from public.inseminations newer
          where newer.ib_date > i.ib_date
            and lower(trim(newer.farmer_name)) = lower(trim(i.farmer_name))
            and lower(trim(newer.animal_name)) = lower(trim(i.animal_name))
            and lower(trim(newer.district)) = lower(trim(i.district))
            and lower(trim(newer.village)) = lower(trim(i.village))
       )
       and not exists (
         select 1 from public.pkb_records manual
          where manual.insemination_id = i.id
            and manual.is_automatic = false
            and coalesce(manual.is_superseded,false) = false
       )
       and not exists (
         select 1 from public.pkb_records automatic
          where automatic.insemination_id = i.id
            and automatic.is_automatic = true
            and coalesce(automatic.is_superseded,false) = false
       )
  loop
    perform pg_advisory_xact_lock(hashtext(r.id::text));
    v_due := (r.ib_date + interval '4 months')::date;
    insert into public.pkb_records
      (insemination_id, created_by, exam_date, status, pregnancy_age_months, is_automatic)
    values
      (r.id, r.created_by, v_due, 'POSITIF'::public.kibar_pkb_status, 4, true)
    on conflict do nothing;
  end loop;

  -- Create a follow-up task (not an actual birth record) on/after expected birth date.
  insert into public.kibar_birth_followups (insemination_id, expected_birth_date)
  select i.id, (i.ib_date + interval '9 months' + interval '12 days')::date
    from public.inseminations i
   where (i.ib_date + interval '9 months' + interval '12 days')::date <= v_today
     and exists (
       select 1 from public.pkb_records p
        where p.insemination_id = i.id and p.status = 'POSITIF'::public.kibar_pkb_status
          and coalesce(p.is_superseded,false) = false
     )
     and not exists (
       select 1 from public.inseminations newer
        where newer.ib_date > i.ib_date
          and lower(trim(newer.farmer_name)) = lower(trim(i.farmer_name))
          and lower(trim(newer.animal_name)) = lower(trim(i.animal_name))
          and lower(trim(newer.district)) = lower(trim(i.district))
          and lower(trim(newer.village)) = lower(trim(i.village))
     )
  on conflict (insemination_id) do update
    set expected_birth_date = excluded.expected_birth_date
    where public.kibar_birth_followups.is_superseded = false;
end;
$$;
revoke all on function private.kibar_process_reproduction_automation() from public, anon, authenticated;


-- If a historical IB is entered late, run catch-up immediately after that insert.
create or replace function private.kibar_run_reproduction_catchup_after_ib()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  perform private.kibar_process_reproduction_automation();
  return new;
end;
$$;
revoke all on function private.kibar_run_reproduction_catchup_after_ib() from public, anon, authenticated;
drop trigger if exists catchup_reproduction_after_ib_insert on public.inseminations;
create trigger catchup_reproduction_after_ib_insert
after insert on public.inseminations
for each row execute function private.kibar_run_reproduction_catchup_after_ib();

-- A manual PKB entered later is authoritative over an automatic PKB for the same IB.
create or replace function private.kibar_supersede_automatic_pkb_on_manual()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if new.is_automatic = false then
    update public.pkb_records
       set is_superseded = true
     where insemination_id = new.insemination_id
       and is_automatic = true
       and coalesce(is_superseded,false) = false;
  end if;
  return new;
end;
$$;
revoke all on function private.kibar_supersede_automatic_pkb_on_manual() from public, anon, authenticated;
drop trigger if exists manual_pkb_supersedes_automatic on public.pkb_records;
create trigger manual_pkb_supersedes_automatic
after insert on public.pkb_records
for each row execute function private.kibar_supersede_automatic_pkb_on_manual();

-- Supabase Cron executes daily at 00:05 WIB (17:05 UTC previous day).
create extension if not exists pg_cron with schema pg_catalog;
select cron.schedule(
  'kibar-reproduction-automation-daily',
  '5 17 * * *',
  'select private.kibar_process_reproduction_automation()'
);
