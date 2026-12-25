-- DRAFT ONLY: KIBAR persisted service reminders.
-- Kept under tests/sql until active migration provenance is reconciled.
-- Do not apply through Supabase CLI or to any connected database.
-- This migration only writes a new reminder table; it never creates PKB/birth clinical records.

create schema if not exists private;

create table if not exists public.kibar_service_reminders (
  id uuid primary key default gen_random_uuid(),
  insemination_id uuid not null references public.inseminations(id) on delete cascade,
  reminder_type text not null check (reminder_type in ('PKB', 'KELAHIRAN')),
  due_date date not null,
  state text not null default 'TERJADWAL'
    check (state in ('TERJADWAL', 'SELESAI', 'DIBATALKAN', 'DIGANTIKAN')),
  completed_record_id uuid,
  completed_at timestamptz,
  cancelled_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint kibar_service_reminders_ib_type_unique unique (insemination_id, reminder_type)
);

create index if not exists kibar_service_reminders_due_state_idx
  on public.kibar_service_reminders (due_date, state, reminder_type);
create index if not exists kibar_service_reminders_ib_idx
  on public.kibar_service_reminders (insemination_id);

alter table public.kibar_service_reminders enable row level security;
revoke all on public.kibar_service_reminders from anon, authenticated;
grant select on public.kibar_service_reminders to authenticated;
grant all on public.kibar_service_reminders to service_role;

drop policy if exists kibar_service_reminders_parent_scope_read
  on public.kibar_service_reminders;
create policy kibar_service_reminders_parent_scope_read
  on public.kibar_service_reminders
  for select to authenticated
  using (
    exists (
      select 1
      from public.inseminations i
      where i.id = kibar_service_reminders.insemination_id
    )
  );

create or replace function private.kibar_refresh_service_reminder_group(
  p_animal_id uuid,
  p_animal_name text,
  p_farmer_name text,
  p_district text,
  p_village text,
  p_dam_type text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_latest_ib_id uuid;
  v_ib public.inseminations%rowtype;
  v_pkb_id uuid;
  v_pkb_status public.kibar_pkb_status;
  v_pkb_created_at timestamptz;
  v_birth_id uuid;
  v_birth_created_at timestamptz;
  v_pkb_due date;
  v_birth_due date;
  v_has_pkb boolean := false;
  v_has_birth boolean := false;
begin
  select i.id
    into v_latest_ib_id
    from public.inseminations i
   where (
      p_animal_id is not null
      and i.animal_id = p_animal_id
   ) or (
      p_animal_id is null
      and i.animal_id is null
      and lower(trim(coalesce(i.animal_name, ''))) = coalesce(p_animal_name, '')
      and lower(trim(coalesce(i.farmer_name, ''))) = coalesce(p_farmer_name, '')
      and lower(trim(coalesce(i.district, ''))) = coalesce(p_district, '')
      and lower(trim(coalesce(i.village, ''))) = coalesce(p_village, '')
      and lower(trim(coalesce(i.dam_type, ''))) = coalesce(p_dam_type, '')
   )
   order by i.ib_date desc, i.created_at desc, i.id desc
   limit 1;

  if v_latest_ib_id is null then
    return;
  end if;

  -- Older IB cycles are retained as history, but their pending schedules are superseded.
  update public.kibar_service_reminders r
     set state = 'DIGANTIKAN',
         cancelled_reason = 'IB_TERBARU_MENGGANTIKAN_SIKLUS_LAMA',
         updated_at = now()
    from public.inseminations old_ib
   where r.insemination_id = old_ib.id
     and old_ib.id <> v_latest_ib_id
     and (
       (p_animal_id is not null and old_ib.animal_id = p_animal_id)
       or (
         p_animal_id is null
         and old_ib.animal_id is null
         and lower(trim(coalesce(old_ib.animal_name, ''))) = coalesce(p_animal_name, '')
         and lower(trim(coalesce(old_ib.farmer_name, ''))) = coalesce(p_farmer_name, '')
         and lower(trim(coalesce(old_ib.district, ''))) = coalesce(p_district, '')
         and lower(trim(coalesce(old_ib.village, ''))) = coalesce(p_village, '')
         and lower(trim(coalesce(old_ib.dam_type, ''))) = coalesce(p_dam_type, '')
       )
     )
     and r.state <> 'DIGANTIKAN';

  select *
    into v_ib
    from public.inseminations
   where id = v_latest_ib_id;

  v_pkb_due := (v_ib.ib_date + interval '4 months')::date;
  v_birth_due := (v_ib.ib_date + interval '9 months 12 days')::date;

  insert into public.kibar_service_reminders
    (insemination_id, reminder_type, due_date, state)
  values
    (v_latest_ib_id, 'PKB', v_pkb_due, 'TERJADWAL')
  on conflict (insemination_id, reminder_type)
  do update set
    due_date = excluded.due_date,
    state = 'TERJADWAL',
    completed_record_id = null,
    completed_at = null,
    cancelled_reason = null,
    updated_at = now();

  select p.id, p.status, p.created_at
    into v_pkb_id, v_pkb_status, v_pkb_created_at
    from public.pkb_records p
   where p.insemination_id = v_latest_ib_id
     and coalesce(p.is_superseded, false) = false
   order by p.exam_date desc, p.created_at desc, p.id desc
   limit 1;
  v_has_pkb := found;

  if v_has_pkb then
    update public.kibar_service_reminders
       set state = 'SELESAI',
           completed_record_id = v_pkb_id,
           completed_at = coalesce(v_pkb_created_at, now()),
           cancelled_reason = null,
           updated_at = now()
     where insemination_id = v_latest_ib_id
       and reminder_type = 'PKB';
  end if;

  if v_has_pkb and v_pkb_status = 'POSITIF'::public.kibar_pkb_status then
    insert into public.kibar_service_reminders
      (insemination_id, reminder_type, due_date, state)
    values
      (v_latest_ib_id, 'KELAHIRAN', v_birth_due, 'TERJADWAL')
    on conflict (insemination_id, reminder_type)
    do update set
      due_date = excluded.due_date,
      state = 'TERJADWAL',
      completed_record_id = null,
      completed_at = null,
      cancelled_reason = null,
      updated_at = now();

    select b.id, b.created_at
      into v_birth_id, v_birth_created_at
      from public.birth_records b
     where b.insemination_id = v_latest_ib_id
       and coalesce(b.is_superseded, false) = false
     order by b.birth_date desc, b.created_at desc, b.id desc
     limit 1;
    v_has_birth := found;

    if v_has_birth then
      update public.kibar_service_reminders
         set state = 'SELESAI',
             completed_record_id = v_birth_id,
             completed_at = coalesce(v_birth_created_at, now()),
             cancelled_reason = null,
             updated_at = now()
       where insemination_id = v_latest_ib_id
         and reminder_type = 'KELAHIRAN';
    end if;
  else
    -- Do not create a birth follow-up without a current positive PKB.
    -- If one existed from an earlier positive result, retain it as cancelled history.
    update public.kibar_service_reminders
       set state = 'DIBATALKAN',
           completed_record_id = null,
           completed_at = null,
           cancelled_reason = case
             when v_has_pkb then 'PKB_NEGATIF'
             else 'PKB_TIDAK_POSITIF'
           end,
           updated_at = now()
     where insemination_id = v_latest_ib_id
       and reminder_type = 'KELAHIRAN'
       and state <> 'DIGANTIKAN';
  end if;
end;
$$;

create or replace function private.kibar_service_reminders_after_ib_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'DELETE' then
    perform private.kibar_refresh_service_reminder_group(
      old.animal_id,
      lower(trim(coalesce(old.animal_name, ''))),
      lower(trim(coalesce(old.farmer_name, ''))),
      lower(trim(coalesce(old.district, ''))),
      lower(trim(coalesce(old.village, ''))),
      lower(trim(coalesce(old.dam_type, '')))
    );
    return old;
  end if;

  if tg_op = 'UPDATE' and row(
    old.animal_id,
    lower(trim(coalesce(old.animal_name, ''))),
    lower(trim(coalesce(old.farmer_name, ''))),
    lower(trim(coalesce(old.district, ''))),
    lower(trim(coalesce(old.village, ''))),
    lower(trim(coalesce(old.dam_type, '')))
  ) is distinct from row(
    new.animal_id,
    lower(trim(coalesce(new.animal_name, ''))),
    lower(trim(coalesce(new.farmer_name, ''))),
    lower(trim(coalesce(new.district, ''))),
    lower(trim(coalesce(new.village, ''))),
    lower(trim(coalesce(new.dam_type, '')))
  ) then
    perform private.kibar_refresh_service_reminder_group(
      old.animal_id,
      lower(trim(coalesce(old.animal_name, ''))),
      lower(trim(coalesce(old.farmer_name, ''))),
      lower(trim(coalesce(old.district, ''))),
      lower(trim(coalesce(old.village, ''))),
      lower(trim(coalesce(old.dam_type, '')))
    );
  end if;

  perform private.kibar_refresh_service_reminder_group(
    new.animal_id,
    lower(trim(coalesce(new.animal_name, ''))),
    lower(trim(coalesce(new.farmer_name, ''))),
    lower(trim(coalesce(new.district, ''))),
    lower(trim(coalesce(new.village, ''))),
    lower(trim(coalesce(new.dam_type, '')))
  );
  return new;
end;
$$;

create or replace function private.kibar_service_reminders_after_child_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_old public.inseminations%rowtype;
  v_new public.inseminations%rowtype;
begin
  if tg_op = 'DELETE' or (tg_op = 'UPDATE' and old.insemination_id is distinct from new.insemination_id) then
    select * into v_old
      from public.inseminations
     where id = old.insemination_id;
    if found then
      perform private.kibar_refresh_service_reminder_group(
        v_old.animal_id,
        lower(trim(coalesce(v_old.animal_name, ''))),
        lower(trim(coalesce(v_old.farmer_name, ''))),
        lower(trim(coalesce(v_old.district, ''))),
        lower(trim(coalesce(v_old.village, ''))),
        lower(trim(coalesce(v_old.dam_type, '')))
      );
    end if;
  end if;

  if tg_op <> 'DELETE' then
    select * into v_new
      from public.inseminations
     where id = new.insemination_id;
    if found then
      perform private.kibar_refresh_service_reminder_group(
        v_new.animal_id,
        lower(trim(coalesce(v_new.animal_name, ''))),
        lower(trim(coalesce(v_new.farmer_name, ''))),
        lower(trim(coalesce(v_new.district, ''))),
        lower(trim(coalesce(v_new.village, ''))),
        lower(trim(coalesce(v_new.dam_type, '')))
      );
    end if;
    return new;
  end if;
  return old;
end;
$$;

drop trigger if exists kibar_service_reminders_after_ib_change on public.inseminations;
create trigger kibar_service_reminders_after_ib_change
after insert or update or delete on public.inseminations
for each row execute function private.kibar_service_reminders_after_ib_change();

drop trigger if exists kibar_service_reminders_after_pkb_change on public.pkb_records;
create trigger kibar_service_reminders_after_pkb_change
after insert or update or delete on public.pkb_records
for each row execute function private.kibar_service_reminders_after_child_change();

drop trigger if exists kibar_service_reminders_after_birth_change on public.birth_records;
create trigger kibar_service_reminders_after_birth_change
after insert or update or delete on public.birth_records
for each row execute function private.kibar_service_reminders_after_child_change();

revoke all on function private.kibar_refresh_service_reminder_group(uuid, text, text, text, text, text)
  from public, anon, authenticated;
revoke all on function private.kibar_service_reminders_after_ib_change()
  from public, anon, authenticated;
revoke all on function private.kibar_service_reminders_after_child_change()
  from public, anon, authenticated;

-- Backfill only the new reminder table. Existing operational records are read, never modified.
do $$
declare
  r record;
begin
  for r in
    select distinct
      i.animal_id,
      case when i.animal_id is null then lower(trim(coalesce(i.animal_name, ''))) end as animal_name_key,
      case when i.animal_id is null then lower(trim(coalesce(i.farmer_name, ''))) end as farmer_name_key,
      case when i.animal_id is null then lower(trim(coalesce(i.district, ''))) end as district_key,
      case when i.animal_id is null then lower(trim(coalesce(i.village, ''))) end as village_key,
      case when i.animal_id is null then lower(trim(coalesce(i.dam_type, ''))) end as dam_type_key
    from public.inseminations i
  loop
    perform private.kibar_refresh_service_reminder_group(
      r.animal_id,
      r.animal_name_key,
      r.farmer_name_key,
      r.district_key,
      r.village_key,
      r.dam_type_key
    );
  end loop;
end;
$$;

comment on table public.kibar_service_reminders is
  'Persisted KIBAR PKB/birth follow-up schedule. It is not a clinical PKB result or an actual birth record.';
