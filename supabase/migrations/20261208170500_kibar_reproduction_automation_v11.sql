-- KIBAR Lite v1.1 SAFE PATCH
-- Reproduction automation: PKB follow-up and birth follow-up (never fabricate actual births).
-- Apply only after verified backup and controlled review.
-- Daily schedule: 17:05 UTC = 00:05 Asia/Jakarta.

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

-- One active automatic PKB per IB. Existing active duplicates were checked before patching.
create unique index if not exists pkb_one_active_automatic_per_ib
  on public.pkb_records (insemination_id)
  where is_automatic = true and is_superseded = false;

create or replace function private.kibar_audit_reproduction_changes()
returns trigger
language plpgsql
security definer
set search_path = ''
as $kibar_audit$
declare
  v_source text := case
    when current_setting('kibar.automation_running', true) = 'on' then 'AUTOMATION'
    else 'USER'
  end;
begin
  new.updated_at := now();
  if v_source = 'USER' then
    new.updated_by := auth.uid();
    -- Only PKB rows have is_automatic. Birth records are always manually confirmed.
    if tg_table_name = 'pkb_records' and old.is_automatic then
      new.is_manual_override := true;
    elsif tg_table_name = 'birth_records' then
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
$kibar_audit$;

revoke all on function private.kibar_audit_reproduction_changes() from public, anon, authenticated;

drop trigger if exists audit_pkb_reproduction_changes on public.pkb_records;
create trigger audit_pkb_reproduction_changes
  before update on public.pkb_records
  for each row execute function private.kibar_audit_reproduction_changes();

drop trigger if exists audit_birth_reproduction_changes on public.birth_records;
create trigger audit_birth_reproduction_changes
  before update on public.birth_records
  for each row execute function private.kibar_audit_reproduction_changes();

-- Identity match prefers stable farmer_profile_id; if unavailable, use normalized
-- farmer name plus animal name and village/district. This remains a conservative
-- fallback because the current IB schema has no immutable animal ID.
create or replace function private.kibar_same_reproduction_identity(
  p_old public.inseminations,
  p_new public.inseminations
)
returns boolean
language sql
immutable
set search_path = ''
as $kibar_identity$
  select
    lower(btrim(coalesce(p_old.animal_name,''))) = lower(btrim(coalesce(p_new.animal_name,'')))
    and lower(btrim(coalesce(p_old.district,''))) = lower(btrim(coalesce(p_new.district,'')))
    and lower(btrim(coalesce(p_old.village,''))) = lower(btrim(coalesce(p_new.village,'')))
    and (
      (p_old.farmer_profile_id is not null
        and p_new.farmer_profile_id is not null
        and p_old.farmer_profile_id = p_new.farmer_profile_id)
      or
      (p_old.farmer_profile_id is null
        and p_new.farmer_profile_id is null
        and lower(btrim(coalesce(p_old.farmer_name,''))) =
            lower(btrim(coalesce(p_new.farmer_name,''))))
    );
$kibar_identity$;

revoke all on function private.kibar_same_reproduction_identity(public.inseminations, public.inseminations)
  from public, anon, authenticated;

create or replace function private.kibar_supersede_prior_automation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $kibar_supersede$
begin
  update public.pkb_records p
     set is_superseded = true
   where p.is_automatic = true
     and p.is_superseded = false
     and exists (
       select 1
         from public.inseminations old
        where old.id = p.insemination_id
          and private.kibar_same_reproduction_identity(old, new)
          and (old.ib_date, old.created_at, old.id) < (new.ib_date, new.created_at, new.id)
     );

  update public.kibar_birth_followups f
     set is_superseded = true
   where f.is_superseded = false
     and exists (
       select 1
         from public.inseminations old
        where old.id = f.insemination_id
          and private.kibar_same_reproduction_identity(old, new)
          and (old.ib_date, old.created_at, old.id) < (new.ib_date, new.created_at, new.id)
     );
  return new;
end;
$kibar_supersede$;

revoke all on function private.kibar_supersede_prior_automation() from public, anon, authenticated;

drop trigger if exists supersede_prior_reproduction_automation on public.inseminations;
create trigger supersede_prior_reproduction_automation
after insert on public.inseminations
for each row execute function private.kibar_supersede_prior_automation();

create or replace function private.kibar_process_reproduction_automation()
returns void
language plpgsql
security definer
set search_path = ''
as $kibar_process$
declare
  v_today date := (now() at time zone 'Asia/Jakarta')::date;
  r record;
  v_due date;
begin
  perform set_config('kibar.automation_running','on',true);

  for r in
    select i.*
      from public.inseminations i
     where (i.ib_date + interval '4 months')::date <= v_today
       and not exists (
         select 1
           from public.inseminations newer
          where private.kibar_same_reproduction_identity(i, newer)
            and (newer.ib_date, newer.created_at, newer.id) > (i.ib_date, i.created_at, i.id)
       )
       and not exists (
         select 1 from public.pkb_records manual
          where manual.insemination_id = i.id
            and manual.is_automatic = false
            and manual.is_superseded = false
       )
       and not exists (
         select 1 from public.pkb_records automatic
          where automatic.insemination_id = i.id
            and automatic.is_automatic = true
            and automatic.is_superseded = false
       )
  loop
    perform pg_advisory_xact_lock(hashtextextended(r.id::text, 0));

    -- Re-check after lock to make concurrent retries safe.
    if not exists (
      select 1 from public.pkb_records p
       where p.insemination_id = r.id
         and p.is_automatic = true
         and p.is_superseded = false
    ) and not exists (
      select 1 from public.pkb_records p
       where p.insemination_id = r.id
         and p.is_automatic = false
         and p.is_superseded = false
    ) and not exists (
      select 1 from public.inseminations newer
       where private.kibar_same_reproduction_identity(r, newer)
         and (newer.ib_date, newer.created_at, newer.id) > (r.ib_date, r.created_at, r.id)
    ) then
      v_due := (r.ib_date + interval '4 months')::date;
      insert into public.pkb_records
        (insemination_id, created_by, exam_date, status, pregnancy_age_months, is_automatic, is_superseded)
      values
        (r.id, r.created_by, v_due, 'POSITIF'::public.kibar_pkb_status, 4, true, false)
      on conflict (insemination_id)
        where is_automatic = true and is_superseded = false
      do nothing;
    end if;
  end loop;

  -- A follow-up reminder is not an actual birth record.
  insert into public.kibar_birth_followups (insemination_id, expected_birth_date)
  select i.id, (i.ib_date + interval '9 months' + interval '12 days')::date
    from public.inseminations i
   where (i.ib_date + interval '9 months' + interval '12 days')::date <= v_today
     and exists (
       select 1 from public.pkb_records p
        where p.insemination_id = i.id
          and p.status = 'POSITIF'::public.kibar_pkb_status
          and p.is_superseded = false
     )
     and not exists (
       select 1 from public.inseminations newer
        where private.kibar_same_reproduction_identity(i, newer)
          and (newer.ib_date, newer.created_at, newer.id) > (i.ib_date, i.created_at, i.id)
     )
  on conflict (insemination_id) do update
    set expected_birth_date = excluded.expected_birth_date
    where public.kibar_birth_followups.is_superseded = false;

end;
$kibar_process$;

revoke all on function private.kibar_process_reproduction_automation() from public, anon, authenticated;

create or replace function private.kibar_run_reproduction_catchup_after_ib()
returns trigger
language plpgsql
security definer
set search_path = ''
as $kibar_catchup$
begin
  perform private.kibar_process_reproduction_automation();
  return new;
end;
$kibar_catchup$;

revoke all on function private.kibar_run_reproduction_catchup_after_ib() from public, anon, authenticated;

drop trigger if exists catchup_reproduction_after_ib_insert on public.inseminations;
create trigger catchup_reproduction_after_ib_insert
after insert on public.inseminations
for each row execute function private.kibar_run_reproduction_catchup_after_ib();

create or replace function private.kibar_supersede_automatic_pkb_on_manual()
returns trigger
language plpgsql
security definer
set search_path = ''
as $kibar_manual$
begin
  if new.is_automatic = false then
    update public.pkb_records
       set is_superseded = true
     where insemination_id = new.insemination_id
       and is_automatic = true
       and is_superseded = false;
  end if;
  return new;
end;
$kibar_manual$;

revoke all on function private.kibar_supersede_automatic_pkb_on_manual() from public, anon, authenticated;

drop trigger if exists manual_pkb_supersedes_automatic on public.pkb_records;
create trigger manual_pkb_supersedes_automatic
after insert on public.pkb_records
for each row execute function private.kibar_supersede_automatic_pkb_on_manual();

-- Re-install by name so repeated migration execution cannot create duplicate jobs.
do $kibar_cron$
declare
  v_job_id bigint;
begin
  for v_job_id in
    select jobid from cron.job
     where jobname = 'kibar-reproduction-automation-daily'
  loop
    perform cron.unschedule(v_job_id);
  end loop;

  perform cron.schedule(
    'kibar-reproduction-automation-daily',
    '5 17 * * *',
    'select private.kibar_process_reproduction_automation()'
  );
end;
$kibar_cron$;
