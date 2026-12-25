-- DRAFT ONLY: KIBAR persisted service reminders.
-- Kept under tests/sql until active migration provenance is reconciled.
-- Do not apply through Supabase CLI or to any connected database.
-- This migration only writes a new reminder table; it never creates PKB/birth clinical records.
--
-- Important scope rule: persist schedules per IB cycle. Do NOT globally supersede another
-- petugas' IB here. The legacy API selects the latest IB only within the caller's RLS-visible
-- dataset; API read logic applies that same latest-IB selection after fetching stored rows.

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

create or replace function private.kibar_refresh_service_reminders_for_ib(p_ib_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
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
  select *
    into v_ib
    from public.inseminations
   where id = p_ib_id;

  if not found then
    return;
  end if;

  v_pkb_due := (v_ib.ib_date + interval '4 months')::date;
  v_birth_due := (v_ib.ib_date + interval '9 months 12 days')::date;

  insert into public.kibar_service_reminders
    (insemination_id, reminder_type, due_date, state)
  values
    (v_ib.id, 'PKB', v_pkb_due, 'TERJADWAL')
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
   where p.insemination_id = v_ib.id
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
     where insemination_id = v_ib.id
       and reminder_type = 'PKB';
  end if;

  if v_has_pkb and v_pkb_status = 'POSITIF'::public.kibar_pkb_status then
    insert into public.kibar_service_reminders
      (insemination_id, reminder_type, due_date, state)
    values
      (v_ib.id, 'KELAHIRAN', v_birth_due, 'TERJADWAL')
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
     where b.insemination_id = v_ib.id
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
       where insemination_id = v_ib.id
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
     where insemination_id = v_ib.id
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
    return old;
  end if;

  perform private.kibar_refresh_service_reminders_for_ib(new.id);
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
  v_old_ib_id uuid;
  v_new_ib_id uuid;
begin
  if tg_op = 'DELETE' then
    v_old_ib_id := old.insemination_id;
  elsif tg_op = 'UPDATE' then
    v_old_ib_id := old.insemination_id;
    v_new_ib_id := new.insemination_id;
  else
    v_new_ib_id := new.insemination_id;
  end if;

  if v_old_ib_id is not null and (tg_op = 'DELETE' or v_old_ib_id is distinct from v_new_ib_id) then
    perform private.kibar_refresh_service_reminders_for_ib(v_old_ib_id);
  end if;

  if v_new_ib_id is not null then
    perform private.kibar_refresh_service_reminders_for_ib(v_new_ib_id);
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

revoke all on function private.kibar_refresh_service_reminders_for_ib(uuid)
  from public, anon, authenticated;
revoke all on function private.kibar_service_reminders_after_ib_change()
  from public, anon, authenticated;
revoke all on function private.kibar_service_reminders_after_child_change()
  from public, anon, authenticated;

-- Backfill every IB cycle independently. Role-visible latest-IB selection stays in the API.
do $$
declare
  r record;
begin
  for r in
    select i.id
    from public.inseminations i
  loop
    perform private.kibar_refresh_service_reminders_for_ib(r.id);
  end loop;
end;
$$;

comment on table public.kibar_service_reminders is
  'Persisted KIBAR PKB/birth follow-up schedule per IB cycle. It is not a clinical PKB result or an actual birth record.';
