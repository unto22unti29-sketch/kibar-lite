-- KIBAR Lite: allow Petugas to save only their own editable profile fields.
-- This is intentionally narrower than the pending staff-documents migration.

drop policy if exists profiles_staff_update_self on public.profiles;
create policy profiles_staff_update_self
on public.profiles
for update
to authenticated
using (
  id = (select auth.uid())
  and role = 'PETUGAS'::public.kibar_role
)
with check (
  id = (select auth.uid())
  and role = 'PETUGAS'::public.kibar_role
);

create or replace function public.kibar_guard_petugas_self_profile_update()
returns trigger
language plpgsql
set search_path = pg_catalog, public
as $$
begin
  if auth.uid() = old.id and old.role = 'PETUGAS'::public.kibar_role then
    if (to_jsonb(new) - array['full_name','work_district'])
       is distinct from
       (to_jsonb(old) - array['full_name','work_district']) then
      raise exception 'Petugas hanya dapat mengubah nama dan wilayah kerja pada profilnya sendiri.'
        using errcode = '42501';
    end if;
  end if;
  return new;
end;
$$;

revoke all on function public.kibar_guard_petugas_self_profile_update() from public, anon, authenticated;

drop trigger if exists trg_guard_petugas_self_profile_update on public.profiles;
create trigger trg_guard_petugas_self_profile_update
before update on public.profiles
for each row
execute function public.kibar_guard_petugas_self_profile_update();
