-- KIBAR Mandiri 8.1A — Petugas profile, private supporting documents, and account status.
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
drop policy if exists staff_documents_owner_read on public.staff_support_documents;
create policy staff_documents_owner_read on public.staff_support_documents
  for select to authenticated using (user_id = auth.uid());
drop policy if exists staff_documents_admin_read on public.staff_support_documents;
create policy staff_documents_admin_read on public.staff_support_documents
  for select to authenticated using (private.kibar_is_admin());
drop policy if exists staff_documents_owner_insert on public.staff_support_documents;
create policy staff_documents_owner_insert on public.staff_support_documents
  for insert to authenticated with check (user_id = auth.uid());

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('staff-private','staff-private',false,5242880,array['application/pdf','image/jpeg','image/png'])
on conflict (id) do update set public=false,file_size_limit=5242880,allowed_mime_types=excluded.allowed_mime_types;

drop policy if exists staff_private_read on storage.objects;
create policy staff_private_read on storage.objects for select to authenticated
using (bucket_id='staff-private' and ((storage.foldername(name))[2]=auth.uid()::text or private.kibar_is_admin()));
drop policy if exists staff_private_insert on storage.objects;
create policy staff_private_insert on storage.objects for insert to authenticated
with check (bucket_id='staff-private' and (storage.foldername(name))[2]=auth.uid()::text);
drop policy if exists staff_private_update on storage.objects;
create policy staff_private_update on storage.objects for update to authenticated
using (bucket_id='staff-private' and (storage.foldername(name))[2]=auth.uid()::text)
with check (bucket_id='staff-private' and (storage.foldername(name))[2]=auth.uid()::text);
drop policy if exists staff_private_delete on storage.objects;
create policy staff_private_delete on storage.objects for delete to authenticated
using (bucket_id='staff-private' and (storage.foldername(name))[2]=auth.uid()::text);

create or replace function public.kibar_update_staff_profile(
  p_full_name text, p_work_district text, p_staff_official_id text,
  p_home_lat double precision, p_home_lng double precision, p_profile_photo_path text default null
) returns void language plpgsql security definer set search_path=public,private,pg_temp as $$
begin
  if auth.uid() is null then raise exception 'Autentikasi diperlukan'; end if;
  if length(trim(coalesce(p_full_name,''))) < 2 then raise exception 'Nama minimal 2 karakter'; end if;
  if p_home_lat is not null and (p_home_lat < -90 or p_home_lat > 90) then raise exception 'Latitude tidak valid'; end if;
  if p_home_lng is not null and (p_home_lng < -180 or p_home_lng > 180) then raise exception 'Longitude tidak valid'; end if;
  if (p_home_lat is null) <> (p_home_lng is null) then raise exception 'Koordinat harus berpasangan'; end if;
  update public.profiles set full_name=trim(p_full_name), work_district=nullif(trim(p_work_district),''),
    staff_official_id=nullif(trim(coalesce(p_staff_official_id,'')),''),
    home_lat=p_home_lat, home_lng=p_home_lng,
    profile_photo_path=coalesce(p_profile_photo_path,profile_photo_path)
  where id=auth.uid() and role='PETUGAS';
  if not found then raise exception 'Profil petugas tidak ditemukan'; end if;
end $$;
revoke all on function public.kibar_update_staff_profile(text,text,text,double precision,double precision,text) from public,anon;
grant execute on function public.kibar_update_staff_profile(text,text,text,double precision,double precision,text) to authenticated;

create or replace function public.kibar_set_staff_account_status(p_user_id uuid,p_status text)
returns void language plpgsql security definer set search_path=public,private,pg_temp as $$
begin
 if auth.uid() is null or not private.kibar_is_admin() then raise exception 'Akses ditolak'; end if;
 if p_status not in ('AKTIF','MENUNGGU_PERSETUJUAN','NONAKTIF') then raise exception 'Status tidak valid'; end if;
 update public.profiles set staff_account_status=p_status where id=p_user_id and role='PETUGAS';
 if not found then raise exception 'Petugas tidak ditemukan'; end if;
end $$;
revoke all on function public.kibar_set_staff_account_status(uuid,text) from public,anon;
grant execute on function public.kibar_set_staff_account_status(uuid,text) to authenticated;
