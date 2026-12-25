-- DRAFT ONLY: lightweight administrative reminder aggregation.
-- Requires tests/sql/reminders_persisted_forward.sql to be applied first.
-- Do not apply to the active Supabase project without migration provenance review and approval.
-- SECURITY INVOKER preserves caller JWT and all underlying RLS policies.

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
    limit 1
  ),
  visible_ib as (
    select
      i.id,
      i.created_by,
      i.animal_id,
      i.animal_name,
      i.farmer_name,
      i.district,
      i.village,
      i.dam_type,
      i.ib_date,
      i.created_at,
      row_number() over (
        partition by
          i.created_by,
          coalesce(
            'id:' || i.animal_id::text,
            'legacy:' || lower(trim(coalesce(i.animal_name, ''))) || '|' ||
              lower(trim(coalesce(i.farmer_name, ''))) || '|' ||
              lower(trim(coalesce(i.district, ''))) || '|' ||
              lower(trim(coalesce(i.village, ''))) || '|' ||
              lower(trim(coalesce(i.dam_type, '')))
          )
        order by i.ib_date desc, i.created_at desc, i.id desc
      ) as cycle_rank
    from public.inseminations i
    cross join caller c
    where c.role in ('ADMIN', 'SUPERADMIN')
  ),
  pending as (
    select
      i.created_by as staff_id,
      r.reminder_type
    from visible_ib i
    join public.kibar_service_reminders r
      on r.insemination_id = i.id
    where i.cycle_rank = 1
      and r.state not in ('SELESAI', 'DIBATALKAN', 'DIGANTIKAN')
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
  'Returns only pending PKB/birth reminder counts per approved Petugas for ADMIN/SUPERADMIN monitoring. No animal rows or operational actions.';
