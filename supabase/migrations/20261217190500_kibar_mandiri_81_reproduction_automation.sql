-- KIBAR MANDIRI 8.1 — AUTO PKB & AUTO KELAHIRAN
-- Reviewable migration only. Do NOT apply to production without explicit approval.
-- Rules:
-- 1) AUTO PKB = POSITIF at IB + 4 calendar months.
-- 2) Birth follow-up is scheduled for IB + 9 months + 12 days only when PKB is POSITIF.
-- 3) A newer IB supersedes previous automatic PKB/follow-up.
-- 4) Manual PKB supersedes automatic PKB; manual NEGATIF cancels pending birth follow-up.
-- 5) Manual birth supersedes the scheduled birth follow-up.
-- 6) A follow-up is a task/schedule, never an actual birth_records row.

create schema if not exists private;

alter table public.pkb_records
  add column if not exists is_automatic boolean not null default false,
  add column if not exists is_manual_override boolean not null default false,
  add column if not exists is_superseded boolean not null default false,
  add column if not exists updated_by uuid references public.profiles(id),
  add column if not exists updated_at timestamptz not null default now(),
  add column if not exists correction_reason text;

alter table public.birth_records
  add column if not exists is_automatic boolean not null default false,
  add column if not exists is_manual_override boolean not null default false,
  add column if not exists is_superseded boolean not null default false,
  add column if not exists updated_by uuid references public.profiles(id),
  add column if not exists updated_at timestamptz not null default now(),
  add column if not exists correction_reason text;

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

-- Shared latest-IB identity rule, matching the existing v11 convention.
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

-- Manual PKB always wins. A negative manual result also cancels a pending birth schedule.
create or replace function private.kibar_apply_manual_pkb_override()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if new.is_automatic = false then
    update public.pkb_records
       set is_superseded = true
     where insemination_id = new.insemination_id
       and is_automatic = true
       and coalesce(is_superseded,false) = false;

    if new.status = 'POSITIF'::public.kibar_pkb_status then
      insert into public.kibar_birth_followups(insemination_id, expected_birth_date)
      select i.id, (i.ib_date + interval '9 months 12 days')::date
        from public.inseminations i
       where i.id = new.insemination_id
         and not exists (
           select 1 from public.inseminations newer
            where newer.ib_date > i.ib_date
              and lower(trim(newer.farmer_name)) = lower(trim(i.farmer_name))
              and lower(trim(newer.animal_name)) = lower(trim(i.animal_name))
              and lower(trim(newer.district)) = lower(trim(i.district))
              and lower(trim(newer.village)) = lower(trim(i.village))
         )
      on conflict (insemination_id) do update
        set expected_birth_date = excluded.expected_birth_date,
            is_superseded = false;
    else
      update public.kibar_birth_followups
         set is_superseded = true
       where insemination_id = new.insemination_id
         and is_superseded = false;
    end if;
  end if;
  return new;
end;
$$;
revoke all on function private.kibar_apply_manual_pkb_override() from public, anon, authenticated;
drop trigger if exists manual_pkb_supersedes_automatic on public.pkb_records;
create trigger manual_pkb_supersedes_automatic
after insert on public.pkb_records
for each row execute function private.kibar_apply_manual_pkb_override();

-- Actual manual birth entry closes its follow-up; it does not create an automatic birth record.
create or replace function private.kibar_close_birth_followup_on_manual_birth()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if new.is_automatic = false then
    update public.kibar_birth_followups
       set is_superseded = true
     where insemination_id = new.insemination_id
       and is_superseded = false;
  end if;
  return new;
end;
$$;
revoke all on function private.kibar_close_birth_followup_on_manual_birth() from public, anon, authenticated;
drop trigger if exists manual_birth_closes_followup on public.birth_records;
create trigger manual_birth_closes_followup
after insert on public.birth_records
for each row execute function private.kibar_close_birth_followup_on_manual_birth();

-- Daily idempotent processor. It creates automatic PKB only once at/after the due date,
-- then schedules a future birth follow-up as soon as any valid positive PKB exists.
create or replace function private.kibar_process_reproduction_automation()
returns void language plpgsql security definer set search_path = ''
as $$
declare
  v_today date := (now() at time zone 'Asia/Jakarta')::date;
  r record;
  v_due date;
begin
  -- Serialize concurrent cron/catch-up executions before checking idempotency.
  perform pg_advisory_xact_lock(hashtext('kibar-reproduction-automation'));
  perform set_config('kibar.automation_running','on',true);

  for r in
    select i.*
      from public.inseminations i
     where (i.ib_date + interval '4 months')::date <= v_today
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

  -- Schedule follow-up in advance, not only on/after its due date.
  insert into public.kibar_birth_followups (insemination_id, expected_birth_date)
  select i.id, (i.ib_date + interval '9 months 12 days')::date
    from public.inseminations i
   where exists (
     select 1 from public.pkb_records p
      where p.insemination_id = i.id
        and p.status = 'POSITIF'::public.kibar_pkb_status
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
     and not exists (
       select 1 from public.birth_records b
        where b.insemination_id = i.id
          and b.is_automatic = false
          and coalesce(b.is_superseded,false) = false
     )
  on conflict (insemination_id) do update
    set expected_birth_date = excluded.expected_birth_date
    where public.kibar_birth_followups.is_superseded = false;
end;
$$;
revoke all on function private.kibar_process_reproduction_automation() from public, anon, authenticated;

-- Catch up immediately when an old-dated IB is entered.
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

-- Supabase Cron daily at 00:05 WIB (17:05 UTC). Replace same named job idempotently.
create extension if not exists pg_cron with schema pg_catalog;
do $$
declare j record;
begin
  for j in select jobid from cron.job where jobname = 'kibar-reproduction-automation-daily'
  loop
    perform cron.unschedule(j.jobid);
  end loop;
end;
$$;
select cron.schedule(
  'kibar-reproduction-automation-daily',
  '5 17 * * *',
  'select private.kibar_process_reproduction_automation()'
);
