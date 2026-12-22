-- KIBAR Mandiri 8.1A: staff profile metadata and private supporting documents.
-- Canonical profile migration. Keep this migration self-contained; the earlier
-- overlapping draft migration was removed before this branch is released.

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
  created_at timestamptz not null default now(),
  constraint staff_support_documents_owner_path_check
    check (storage_path like ('documents/' || user_id::text || '/%'))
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
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role in ('ADMIN','SUPERADMIN') and p.approval_status = 'APPROVED'
  )
);
drop policy if exists staff_docs_insert_owner on public.staff_support_documents;
create policy staff_docs_insert_owner on public.staff_support_documents
for insert to authenticated with check (
  user_id = auth.uid()
  and storage_path like ('documents/' || auth.uid()::text || '/%')
);
drop policy if exists staff_docs_delete_owner_admin on public.staff_support_documents;
create policy staff_docs_delete_owner_admin on public.staff_support_documents
for delete to authenticated using (
  user_id = auth.uid() or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role in ('ADMIN','SUPERADMIN') and p.approval_status = 'APPROVED'
  )
);

-- One private bucket is shared by profile photos and support documents.
-- PNG is allowed at bucket level for profile photos; document metadata remains PDF/JPEG only.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('staff-private','staff-private',false,5242880,array['application/pdf','image/jpeg','image/png'])
on conflict (id) do update
set public = false,
    file_size_limit = 5242880,
    allowed_mime_types = array['application/pdf','image/jpeg','image/png'];

drop policy if exists staff_private_read on storage.objects;
create policy staff_private_read on storage.objects
for select to authenticated using (
  bucket_id = 'staff-private' and (
    (storage.foldername(name))[2] = auth.uid()::text or
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role in ('ADMIN','SUPERADMIN') and p.approval_status = 'APPROVED'
    )
  )
);
drop policy if exists staff_private_upload on storage.objects;
create policy staff_private_upload on storage.objects
for insert to authenticated with check (
  bucket_id = 'staff-private' and (storage.foldername(name))[2] = auth.uid()::text
);
drop policy if exists staff_private_update on storage.objects;
create policy staff_private_update on storage.objects
for update to authenticated
using (bucket_id = 'staff-private' and (storage.foldername(name))[2] = auth.uid()::text)
with check (bucket_id = 'staff-private' and (storage.foldername(name))[2] = auth.uid()::text);
drop policy if exists staff_private_delete on storage.objects;
create policy staff_private_delete on storage.objects
for delete to authenticated using (
  bucket_id = 'staff-private' and (
    (storage.foldername(name))[2] = auth.uid()::text or
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role in ('ADMIN','SUPERADMIN') and p.approval_status = 'APPROVED'
    )
  )
);

-- Petugas can edit their own profile row. Sensitive authorization and login
-- identity fields are additionally protected by the trigger below.
drop policy if exists profiles_staff_update_self on public.profiles;
create policy profiles_staff_update_self
on public.profiles
for update to authenticated
using (id = auth.uid() and role = 'PETUGAS'::kibar_role)
with check (id = auth.uid() and role = 'PETUGAS'::kibar_role);

-- Oncreate or replace function public.kibar_guard_staff_admin_fields()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_actor_role public.kibar_role;
  v_actor_approval public.kibar_approval_status;
  v_jwt_role text;
begin
  -- Trusted service-role operations (for example the existing account-update
  -- Edge Function) retain their existing server-side capability.
  v_jwt_role := coalesce(
    nullif(current_setting('request.jwt.claim.role', true), ''),
    nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role'
  );
  if v_jwt_role = 'service_role' then
    return new;
  end if;

  if auth.uid() is null then
    raise exception 'Sesi pengguna diperlukan untuk mengubah data administratif.'
      using errcode = '42501';
  end if;

  select p.role, p.approval_status
    into v_actor_role, v_actor_approval
  from public.profiles p
  where p.id = auth.uid();

  if v_actor_approval is distinct from 'APPROVED'::public.kibar_approval_status
     or v_actor_role is null
     or v_actor_role not in ('ADMIN'::public.kibar_role, 'SUPERADMIN'::public.kibar_role) then
    raise exception 'Hanya ADMIN/SUPERADMIN yang disetujui dapat mengubah data administratif.'
      using errcode = '42501';
  end if;

  -- Role assignment is a SUPERADMIN-only privilege. ADMIN may manage
  -- ordinary account fields but cannot promote/demote any account.
  if new.role is distinct from old.role
     or new.requested_role is distinct from old.requested_role then
    if v_actor_role <> 'SUPERADMIN'::public.kibar_role then
      raise exception 'Hanya SUPERADMIN yang boleh mengubah role akun.'
        using errcode = '42501';
    end if;
  end if;

  -- ADMIN cannot alter protected fields on a SUPERADMIN account.
  if old.role = 'SUPERADMIN'::public.kibar_role
     and v_actor_role <> 'SUPERADMIN'::public.kibar_role then
    raise exception 'ADMIN tidak memiliki kewenangan mengubah akun SUPERADMIN.'
      using errcode = '42501';
  end if;

  return new;
end;
$$;)
  then
    raise exception 'Perubahan role, persetujuan, nomor login, dan status Petugas hanya boleh dilakukan ADMIN/SUPERADMIN.'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

revoke all on function public.kibar_guard_staff_admin_fields() from public, anon, authenticated;
drop trigger if exists trg_guard_staff_account_status on public.profiles;
drop trigger if exists trg_guard_staff_admin_fields on public.profiles;
create trigger trg_guard_staff_admin_fields
before update of role, requested_role, approval_status, approved_at, approved_by, phone, staff_account_status
on public.profiles
for each row execute function public.kibar_guard_staff_admin_fields();

-- Admin-only RPC used by the existing Petugas administration UI.
create or replace function public.kibar_set_staff_account_status(p_user_id uuid, p_status text)
returns void
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  if auth.uid() is null or not exists (
    select 1 from public.profiles actor
    where actor.id = auth.uid()
      and actor.role in ('ADMIN','SUPERADMIN')
      and actor.approval_status = 'APPROVED'
  ) then
    raise exception 'Hanya ADMIN atau SUPERADMIN yang dapat mengubah status akun petugas.'
      using errcode = '42501';
  end if;

  if p_status is null or p_status not in ('AKTIF','MENUNGGU_PERSETUJUAN','NONAKTIF') then
    raise exception 'Status akun Petugas tidak valid.';
  end if;

  update public.profiles
  set staff_account_status = p_status
  where id = p_user_id and role = 'PETUGAS';

  if not found then
    raise exception 'Akun Petugas tidak ditemukan.';
  end if;
end;
$$;
revoke all on function public.kibar_set_staff_account_status(uuid,text) from public, anon;
grant execute on function public.kibar_set_staff_account_status(uuid,text) to authenticated;

-- Registration and authentication flows are intentionally unchanged.
