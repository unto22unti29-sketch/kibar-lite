-- KIBAR Mandiri 8.1A: optional staff profile completion and private supporting documents.
alter table public.profiles
  add column if not exists staff_official_id text,
  add column if not exists home_lat double precision,
  add column if not exists home_lng double precision,
  add column if not exists profile_photo_path text,
  add column if not exists staff_account_status text not null default 'AKTIF'
    check (staff_account_status in ('AKTIF','MENUNGGU_PERSETUJUAN','NONAKTIF'));

create table if not exists public.staff_support_documents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  file_name text not null,
  mime_type text not null check (mime_type in ('application/pdf','image/jpeg')),
  file_size bigint not null check (file_size > 0 and file_size <= 5242880),
  storage_path text not null unique,
  created_at timestamptz not null default now()
);
create index if not exists staff_support_documents_user_created_idx
  on public.staff_support_documents(user_id, created_at desc);
alter table public.staff_support_documents enable row level security;
revoke all on public.staff_support_documents from anon;
grant select, insert, delete on public.staff_support_documents to authenticated;
drop policy if exists staff_docs_select_owner_admin on public.staff_support_documents;
create policy staff_docs_select_owner_admin on public.staff_support_documents
for select to authenticated using (
  user_id = auth.uid() or exists (
    select 1 from public.profiles p where p.id=auth.uid() and p.role in ('ADMIN','SUPERADMIN')
  )
);
drop policy if exists staff_docs_insert_owner on public.staff_support_documents;
create policy staff_docs_insert_owner on public.staff_support_documents
for insert to authenticated with check (user_id=auth.uid());
drop policy if exists staff_docs_delete_owner_admin on public.staff_support_documents;
create policy staff_docs_delete_owner_admin on public.staff_support_documents
for delete to authenticated using (
  user_id=auth.uid() or exists (
    select 1 from public.profiles p where p.id=auth.uid() and p.role in ('ADMIN','SUPERADMIN')
  )
);

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('staff-private','staff-private',false,5242880,array['application/pdf','image/jpeg','image/png'])
on conflict (id) do update set public=false,file_size_limit=5242880,allowed_mime_types=array['application/pdf','image/jpeg','image/png'];

drop policy if exists staff_private_read on storage.objects;
create policy staff_private_read on storage.objects for select to authenticated using (
 bucket_id='staff-private' and (
  (storage.foldername(name))[2]=auth.uid()::text or
  exists(select 1 from public.profiles p where p.id=auth.uid() and p.role in ('ADMIN','SUPERADMIN'))
 )
);
drop policy if exists staff_private_upload on storage.objects;
create policy staff_private_upload on storage.objects for insert to authenticated with check (
 bucket_id='staff-private' and (storage.foldername(name))[2]=auth.uid()::text
);
drop policy if exists staff_private_update on storage.objects;
create policy staff_private_update on storage.objects for update to authenticated using (
 bucket_id='staff-private' and (storage.foldername(name))[2]=auth.uid()::text
) with check (
 bucket_id='staff-private' and (storage.foldername(name))[2]=auth.uid()::text
);
drop policy if exists staff_private_delete on storage.objects;
create policy staff_private_delete on storage.objects for delete to authenticated using (
 bucket_id='staff-private' and (
  (storage.foldername(name))[2]=auth.uid()::text or
  exists(select 1 from public.profiles p where p.id=auth.uid() and p.role in ('ADMIN','SUPERADMIN'))
 )
);

create or replace function public.kibar_set_staff_account_status(p_user_id uuid,p_status text)
returns void language plpgsql security definer set search_path=pg_catalog,public as $$
begin
 if not exists(select 1 from public.profiles where id=auth.uid() and role in ('ADMIN','SUPERADMIN')) then
  raise exception 'Hanya ADMIN atau SUPERADMIN yang dapat mengubah status akun petugas.';
 end if;
 if p_status not in ('AKTIF','MENUNGGU_PERSETUJUAN','NONAKTIF') then raise exception 'Status tidak valid.'; end if;
 update public.profiles set staff_account_status=p_status where id=p_user_id and role='PETUGAS';
 if not found then raise exception 'Akun Petugas tidak ditemukan.'; end if;
end; $$;
revoke all on function public.kibar_set_staff_account_status(uuid,text) from public,anon;
grant execute on function public.kibar_set_staff_account_status(uuid,text) to authenticated;

-- Keep existing registration and authentication flow unchanged.

-- Petugas may update only their own profile row. Role and approval fields remain unchanged
-- by the profile form; registration and login rules are not modified.
drop policy if exists profiles_staff_update_self on public.profiles;
create policy profiles_staff_update_self
on public.profiles
for update
to authenticated
using (id = auth.uid() and role = 'PETUGAS'::kibar_role)
with check (id = auth.uid() and role = 'PETUGAS'::kibar_role);

-- Defense in depth: a profile self-update policy must never let PETUGAS
-- change their own administrative account status. Only ADMIN/SUPERADMIN may.
create or replace function public.kibar_guard_staff_account_status()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  if new.staff_account_status is distinct from old.staff_account_status
     and not exists (
       select 1
       from public.profiles actor
       where actor.id = auth.uid()
         and actor.role in ('ADMIN', 'SUPERADMIN')
     )
  then
    raise exception 'Hanya ADMIN atau SUPERADMIN yang dapat mengubah status akun petugas.'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

revoke all on function public.kibar_guard_staff_account_status() from public, anon, authenticated;
drop trigger if exists trg_guard_staff_account_status on public.profiles;
create trigger trg_guard_staff_account_status
before update of staff_account_status on public.profiles
for each row
execute function public.kibar_guard_staff_account_status();
