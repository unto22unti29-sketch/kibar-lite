-- KIBAR Lite: safe reproduction follow-up metadata and audit
-- This migration deliberately does NOT fabricate PKB results or actual birth records.
-- Due dates remain calculated from IB dates in the application until a staff member
-- records the real examination/result or confirms an actual birth.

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

-- Do not normalize existing is_automatic flags: their historical provenance
-- cannot be safely inferred from created_by alone.

-- PETUGAS may read and correct automatic records; existing ownership policies
-- remain in place for manually entered records.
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

revoke all on function private.kibar_audit_reproduction_changes() from public, anon, authenticated;

drop trigger if exists audit_pkb_reproduction_changes on public.pkb_records;
create trigger audit_pkb_reproduction_changes
  before update on public.pkb_records
  for each row execute function private.kibar_audit_reproduction_changes();

drop trigger if exists audit_birth_reproduction_changes on public.birth_records;
create trigger audit_birth_reproduction_changes
  before update on public.birth_records
  for each row execute function private.kibar_audit_reproduction_changes();

-- IB -> PKB follow-up is a due-date reminder, not an examination result.
-- IB -> expected birth date is IB date + 9 calendar months + 12 days.
-- The existing UI calculates these dates and waits for staff input/confirmation.
-- No cron job is installed and no data rows are fabricated by this migration.
