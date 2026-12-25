const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { Client } = require('pg');

const databaseUrl = process.env.KIBAR_TEST_DATABASE_URL;

test('AUD-01/02/03/04: isolated PostgreSQL migration and RLS security regression', {
  skip: !databaseUrl && 'KIBAR_TEST_DATABASE_URL is not configured; CI supplies an isolated PostgreSQL service.',
}, async () => {
  const client = new Client({ connectionString: databaseUrl });
  await client.connect();
  const adminId = '10000000-0000-4000-8000-000000000001';
  const superadminId = '10000000-0000-4000-8000-000000000002';
  const staffId = '10000000-0000-4000-8000-000000000003';
  const otherStaffId = '10000000-0000-4000-8000-000000000004';

  const asUser = async (role, userId, action) => {
    await client.query('BEGIN');
    try {
      await client.query('SET LOCAL ROLE ' + role);
      await client.query(
        "select set_config('request.jwt.claim.sub',$1,true), set_config('request.jwt.claim.role',$2,true)",
        [userId || '', role],
      );
      const result = await action();
      await client.query('COMMIT');
      return result;
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    }
  };

  try {
    await client.query(String.raw`
      create extension if not exists pgcrypto;
      do $ begin
        if not exists (select 1 from pg_roles where rolname = 'anon') then
          create role anon nologin;
        end if;
        if not exists (select 1 from pg_roles where rolname = 'authenticated') then
          create role authenticated nologin;
        end if;
        if not exists (select 1 from pg_roles where rolname = 'service_role') then
          create role service_role nologin bypassrls;
        end if;
      end $;
      create schema if not exists auth;
      create schema if not exists private;
      create schema if not exists storage;
      create or replace function auth.uid() returns uuid
      language sql stable as $$
        select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
      $$;
      create or replace function storage.foldername(object_name text) returns text[]
      language sql immutable as $$
        select (string_to_array(object_name, '/'))[1:array_length(string_to_array(object_name, '/'), 1)-1]
      $$;
      create type public.kibar_role as enum ('ADMIN','PETUGAS','PETERNAK','SUPERADMIN');
      create type public.kibar_approval_status as enum ('PENDING','APPROVED','REJECTED');
      create table public.profiles (
        id uuid primary key, phone text, full_name text, role public.kibar_role,
        requested_role public.kibar_role default 'PETERNAK',
        approval_status public.kibar_approval_status default 'PENDING',
        approved_at timestamptz, approved_by uuid, work_district text
      );
      create table public.inseminations (
        id uuid primary key default gen_random_uuid(), animal_id uuid, ib_date date,
        created_at timestamptz default now(), batch text, bull text, created_by uuid
      );
      create table storage.buckets (
        id text primary key, name text not null, public boolean not null default false,
        file_size_limit bigint, allowed_mime_types text[]
      );
      create table storage.objects (
        id uuid primary key default gen_random_uuid(), bucket_id text, name text
      );
      alter table public.profiles enable row level security;
      alter table storage.objects enable row level security;
      create function private.kibar_is_admin() returns boolean
      language sql stable security definer set search_path = ''
      as $$
        select exists (
          select 1 from public.profiles p
          where p.id = (select auth.uid())
            and p.role in ('ADMIN'::public.kibar_role,'SUPERADMIN'::public.kibar_role)
            and p.approval_status = 'APPROVED'::public.kibar_approval_status
        )
      $$;
      create policy profiles_admin_update on public.profiles
        for update to authenticated using (private.kibar_is_admin())
        with check (private.kibar_is_admin());
      create policy profiles_read_self_or_admin on public.profiles
        for select to authenticated using (id = auth.uid() or private.kibar_is_admin());
      grant usage on schema public, auth, private, storage to anon, authenticated, service_role;
      grant execute on function auth.uid() to anon, authenticated, service_role;
      grant execute on function storage.foldername(text) to authenticated, service_role;
      grant execute on function private.kibar_is_admin() to authenticated;
      grant select, update on public.profiles to authenticated, service_role;
      grant select, insert, update, delete on storage.objects to authenticated, service_role;
      insert into public.inseminations (id, batch, bull)
      values ('20000000-0000-4000-8000-000000000001','Demo Batch','Legacy Demo Bull');
    `);
    await client.query(
      "insert into public.profiles (id,phone,full_name,role,requested_role,approval_status) values ($1,'628111111111','Admin Test','ADMIN','ADMIN','APPROVED'),($2,'628222222222','Superadmin Test','SUPERADMIN','SUPERADMIN','APPROVED'),($3,'628333333333','Petugas Test','PETUGAS','PETUGAS','APPROVED'),($4,'628444444444','Petugas Lain','PETUGAS','PETUGAS','APPROVED')",
      [adminId, superadminId, staffId, otherStaffId],
    );

    const batchMigration = fs.readFileSync(
      path.join(process.cwd(), 'supabase/migrations/20261221203000_kibar_81a_immutable_batch_owner.sql'), 'utf8');
    const staffMigration = fs.readFileSync(
      path.join(process.cwd(), 'supabase/migrations/20261222210000_kibar_staff_profile_documents.sql'), 'utf8');
    await client.query(batchMigration);
    await client.query(staffMigration);

    // AUD-01: historical/demo rows do not become canonical Batch owners.
    const oldOwner = await client.query(
      "select count(*)::int as count from public.ib_batch_ownership where batch_key='demo batch'");
    assert.equal(oldOwner.rows[0].count, 0);
    await client.query("insert into public.inseminations (batch,bull) values ('Demo Batch','New Operational Bull')");
    await assert.rejects(
      () => client.query("insert into public.inseminations (batch,bull) values ('Demo Batch','Different Bull')"),
      /sudah menjadi milik Bull/,
    );
    await client.query(
      "update public.inseminations set batch='Legacy Reassigned Batch' where id='20000000-0000-4000-8000-000000000001'");
    const legacyOwner = await client.query(
      "select count(*)::int as count from public.ib_batch_ownership where batch_key='legacy reassigned batch'");
    assert.equal(legacyOwner.rows[0].count, 0);
    await client.query("insert into public.inseminations (batch,bull) values ('Legacy Reassigned Batch','First Operational Bull')");

    // AUD-03: only SUPERADMIN can change role; ADMIN cannot edit SUPERADMIN protected fields.
    await assert.rejects(
      () => asUser('authenticated', adminId, () => client.query(
        "update public.profiles set role='SUPERADMIN' where id=$1", [staffId])),
      /Hanya SUPERADMIN yang boleh mengubah role akun/,
    );
    await asUser('authenticated', superadminId, () => client.query(
      "update public.profiles set role='ADMIN' where id=$1", [staffId]));
    await assert.rejects(
      () => asUser('authenticated', adminId, () => client.query(
        "update public.profiles set phone='628999999999' where id=$1", [superadminId])),
      /ADMIN tidak memiliki kewenangan mengubah akun SUPERADMIN/,
    );
    await asUser('service_role', null, () => client.query(
      "update public.profiles set phone='628333333334' where id=$1", [otherStaffId]));

    // AUD-02: metadata path, user_id, and Storage folder owner must match. The INSERT policy rejects a mismatched path before the table CHECK constraint is evaluated.
    await asUser('authenticated', otherStaffId, () => client.query(
      "insert into public.staff_support_documents (user_id,file_name,mime_type,file_size,storage_path) values ($1,'owned.pdf','application/pdf',100,$2)",
      [otherStaffId, 'documents/' + otherStaffId + '/owned.pdf']));
    await assert.rejects(
      () => asUser('authenticated', otherStaffId, () => client.query(
        "insert into public.staff_support_documents (user_id,file_name,mime_type,file_size,storage_path) values ($1,'wrong-folder.pdf','application/pdf',100,$2)",
        [otherStaffId, 'documents/' + staffId + '/wrong-folder.pdf'])),
      /row-level security policy.*staff_support_documents/,
    );
    await assert.rejects(
      () => asUser('authenticated', staffId, () => client.query(
        "insert into public.staff_support_documents (user_id,file_name,mime_type,file_size,storage_path) values ($1,'foreign.pdf','application/pdf',100,$2)",
        [otherStaffId, 'documents/' + otherStaffId + '/foreign.pdf'])),
      /row-level security policy/,
    );
    await asUser('authenticated', otherStaffId, () => client.query(
      "insert into storage.objects (bucket_id,name) values ('staff-private',$1)",
      ['documents/' + otherStaffId + '/storage-ok.pdf']));
    await assert.rejects(
      () => asUser('authenticated', staffId, () => client.query(
        "insert into storage.objects (bucket_id,name) values ('staff-private',$1)",
        ['documents/' + otherStaffId + '/storage-denied.pdf'])),
      /row-level security policy/,
    );
  } finally {
    await client.end();
  }
});
