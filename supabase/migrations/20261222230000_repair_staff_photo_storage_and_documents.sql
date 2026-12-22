-- Repair Petugas photo persistence and supporting-document storage.
alter table public.profiles add column if not exists profile_photo_path text;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('staff-private','staff-private',false,5242880,array['application/pdf','image/jpeg','image/png'])
on conflict (id) do update set public=false,file_size_limit=5242880,allowed_mime_types=array['application/pdf','image/jpeg','image/png'];

drop policy if exists staff_private_read on storage.objects;
create policy staff_private_read on storage.objects for select to authenticated using (
 bucket_id='staff-private' and (
   (storage.foldername(name))[2]=auth.uid()::text or
   exists(select 1 from public.profiles p where p.id=auth.uid() and p.role in ('ADMIN','SUPERADMIN') and p.approval_status='APPROVED')
 )
);
drop policy if exists staff_private_upload on storage.objects;
create policy staff_private_upload on storage.objects for insert to authenticated with check (
 bucket_id='staff-private' and (storage.foldername(name))[2]=auth.uid()::text
);
drop policy if exists staff_private_update on storage.objects;
create policy staff_private_update on storage.objects for update to authenticated using (
 bucket_id='staff-private' and (storage.foldername(name))[2]=auth.uid()::text
) with check (bucket_id='staff-private' and (storage.foldername(name))[2]=auth.uid()::text);
drop policy if exists staff_private_delete on storage.objects;
create policy staff_private_delete on storage.objects for delete to authenticated using (
 bucket_id='staff-private' and (
   (storage.foldername(name))[2]=auth.uid()::text or
   exists(select 1 from public.profiles p where p.id=auth.uid() and p.role in ('ADMIN','SUPERADMIN') and p.approval_status='APPROVED')
 )
);

create table if not exists public.staff_support_documents (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references public.profiles(id) on delete cascade,
 file_name text not null,
 mime_type text not null check (mime_type in ('application/pdf','image/jpeg')),
 file_size bigint not null check (file_size>0 and file_size<=5242880),
 storage_path text not null unique,
 created_at timestamptz not null default now(),
 constraint staff_support_documents_owner_path_check check(storage_path like ('documents/'||user_id::text||'/%'))
);
create index if not exists staff_support_documents_user_created_idx on public.staff_support_documents(user_id,created_at desc);
alter table public.staff_support_documents enable row level security;
revoke all on public.staff_support_documents from anon;
grant select,insert,delete on public.staff_support_documents to authenticated;
drop policy if exists staff_docs_select_owner_admin on public.staff_support_documents;
create policy staff_docs_select_owner_admin on public.staff_support_documents for select to authenticated using (
 user_id=auth.uid() or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role in ('ADMIN','SUPERADMIN') and p.approval_status='APPROVED')
);
drop policy if exists staff_docs_insert_owner on public.staff_support_documents;
create policy staff_docs_insert_owner on public.staff_support_documents for insert to authenticated with check (
 user_id=auth.uid() and storage_path like ('documents/'||auth.uid()::text||'/%')
);
drop policy if exists staff_docs_delete_owner_admin on public.staff_support_documents;
create policy staff_docs_delete_owner_admin on public.staff_support_documents for delete to authenticated using (
 user_id=auth.uid() or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role in ('ADMIN','SUPERADMIN') and p.approval_status='APPROVED')
);

create or replace function public.kibar_guard_petugas_self_profile_update()
returns trigger language plpgsql set search_path=pg_catalog,public as $$
begin
 if auth.uid()=old.id and old.role='PETUGAS'::public.kibar_role then
  if (to_jsonb(new)-array['full_name','work_district','staff_official_id','profile_photo_path'])
     is distinct from (to_jsonb(old)-array['full_name','work_district','staff_official_id','profile_photo_path']) then
   raise exception 'Petugas hanya dapat mengubah nama, wilayah kerja, ID resmi, dan foto profil.'
    using errcode='42501';
  end if;
 end if;
 return new;
end; $$;
notify pgrst,'reload schema';
