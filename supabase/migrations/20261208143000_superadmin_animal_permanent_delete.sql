-- Allow only approved SUPERADMIN accounts to permanently delete animal records.
-- The existing inseminations -> PKB and birth foreign keys use ON DELETE CASCADE,
-- so deleting the parent IB/animal row removes its dependent reproduction history
-- in the same PostgreSQL transaction.
drop policy if exists superadmin_delete_inseminations on public.inseminations;

create policy superadmin_delete_inseminations
on public.inseminations
for delete
to authenticated
using (
  exists (
    select 1
    from public.profiles p
    where p.id = (select auth.uid())
      and p.role = 'SUPERADMIN'::public.kibar_role
      and p.approval_status = 'APPROVED'::public.kibar_approval_status
  )
);

comment on policy superadmin_delete_inseminations on public.inseminations
is 'Only approved SUPERADMIN users may permanently delete animal/IB parent records; dependent PKB and birth records cascade.';
