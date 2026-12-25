-- DRAFT ONLY: lightweight administrative reminder aggregation.
-- Reads operational IB/PKB/birth rows in one SQL statement; no persisted reminder table dependency.
-- Do not apply to the active Supabase project without migration provenance review and approval.
-- SECURITY INVOKER preserves caller JWT and underlying RLS policies.
--
-- Business-rule parity with api/reminders.js:
-- * latest IB per (Petugas, permanent animal identity); legacy fallback uses animal/farmer/location/type.
-- * PKB due at IB + 4 calendar months; pending until a non-superseded PKB exists.
-- * Birth due at IB + 9 calendar months + 12 days; only after latest non-superseded PKB is POSITIF.
-- * birth pending until a non-superseded birth record exists.
-- This function returns counts only, never animal rows or action payloads.

create or replace function public.kibar_admin_reminder_summary()
returns table (
  staff_id uuid,
  staff_name text,
  reminder_type text,
  pending_count bigint
)
language sql
stable
security invoker
set search_path = ''
as $$
  with caller as (
    select p.role
    from public.profiles p
    where p.id = auth.uid()
      and p.approval_status = 'APPROVED'
      and p.role in ('ADMIN', 'SUPERADMIN')
    limit 1
  ),
  latest_ib as (
    select distinct on (
      i.created_by,
      coalesce(
        'id:' || i.animal_id::text,
        'legacy:' || lower(trim(coalesce(i.animal_name, ''))) || '|' ||
          lower(trim(coalesce(i.farmer_name, ''))) || '|' ||
          lower(trim(coalesce(i.district, ''))) || '|' ||
          lower(trim(coalesce(i.village, ''))) || '|' ||
          lower(trim(coalesce(i.dam_type, '')))
      )
    )
      i.id, i.created_by, i.ib_date
    from public.inseminations i
    cross join caller c
    where i.created_by is not null
    order by
      i.created_by,
      coalesce(
        'id:' || i.animal_id::text,
        'legacy:' || lower(trim(coalesce(i.animal_name, ''))) || '|' ||
          lower(trim(coalesce(i.farmer_name, ''))) || '|' ||
          lower(trim(coalesce(i.district, ''))) || '|' ||
          lower(trim(coalesce(i.village, ''))) || '|' ||
          lower(trim(coalesce(i.dam_type, '')))
      ),
      i.ib_date desc, i.created_at desc, i.id desc
  ),
  effective as (
    select
      i.created_by as staff_id,
      pkb.status as effective_pkb_status,
      (pkb.id is not null) as pkb_done,
      (birth.id is not null) as birth_done
    from latest_ib i
    left join lateral (
      select p.id, p.status
      from public.pkb_records p
      where p.insemination_id = i.id
        and coalesce(p.is_superseded, false) = false
      order by p.exam_date desc, p.created_at desc, p.id desc
      limit 1
    ) pkb on true
    left join lateral (
      select b.id
      from public.birth_records b
      where b.insemination_id = i.id
        and coalesce(b.is_superseded, false) = false
      order by b.birth_date desc, b.created_at desc, b.id desc
      limit 1
    ) birth on true
  ),
  pending as (
    select e.staff_id, 'PKB'::text as reminder_type
    from effective e
    where not e.pkb_done

    union all

    select e.staff_id, 'KELAHIRAN'::text as reminder_type
    from effective e
    where e.effective_pkb_status = 'POSITIF'::public.kibar_pkb_status
      and not e.birth_done
  )
  select
    p.staff_id,
    coalesce(pr.full_name, 'Petugas tanpa nama') as staff_name,
    p.reminder_type,
    count(*)::bigint as pending_count
  from pending p
  join public.profiles pr on pr.id = p.staff_id
  where pr.role = 'PETUGAS'
    and pr.approval_status = 'APPROVED'
  group by p.staff_id, pr.full_name, p.reminder_type
  order by pr.full_name, p.reminder_type;
$$;

revoke all on function public.kibar_admin_reminder_summary() from public, anon;
grant execute on function public.kibar_admin_reminder_summary() to authenticated;

comment on function public.kibar_admin_reminder_summary() is
  'Counts pending PKB/birth reminders per approved Petugas for ADMIN/SUPERADMIN monitoring using operational records; no animal rows or operational actions.';
