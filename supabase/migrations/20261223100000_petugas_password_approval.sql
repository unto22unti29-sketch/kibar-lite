-- Temporary encrypted password requests; only trusted Edge Functions can read ciphertext.
create table if not exists public.petugas_password_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  password_ciphertext text not null,
  password_iv text not null,
  status text not null default 'PENDING' check (status in ('PENDING','PROCESSING','APPROVED','EXPIRED','FAILED','SUPERSEDED')),
  requested_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '24 hours'),
  decided_at timestamptz,
  decided_by uuid references public.profiles(id),
  failure_code text,
  notification_shown_at timestamptz
);
-- Safe for an existing staging table created by an earlier draft of this migration.
alter table public.petugas_password_requests add column if not exists notification_shown_at timestamptz;
create index if not exists petugas_password_requests_status_created_idx on public.petugas_password_requests(status, requested_at desc);
create index if not exists petugas_password_requests_user_status_idx on public.petugas_password_requests(user_id, status, requested_at desc);
create unique index if not exists petugas_password_requests_one_pending_per_user on public.petugas_password_requests(user_id) where status in ('PENDING','PROCESSING');
alter table public.petugas_password_requests enable row level security;
revoke all on public.petugas_password_requests from anon, authenticated;
grant all on public.petugas_password_requests to service_role;

do $$
begin
  if not exists (select 1 from vault.secrets where name = 'kibar_petugas_password_aes256') then
    perform vault.create_secret((replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '')), 'kibar_petugas_password_aes256', 'AES-256 key for encrypted, short-lived Petugas password approval requests');
  end if;
end $$;

create or replace function public.kibar_get_password_request_key()
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare v_key text;
begin
  if coalesce(auth.role(), '') <> 'service_role' then
    raise exception 'forbidden';
  end if;
  select decrypted_secret into v_key
  from vault.decrypted_secrets
  where name = 'kibar_petugas_password_aes256'
  limit 1;
  if v_key is null or length(v_key) <> 64 then
    raise exception 'password encryption key unavailable';
  end if;
  return v_key;
end;
$$;
revoke all on function public.kibar_get_password_request_key() from public, anon, authenticated;
grant execute on function public.kibar_get_password_request_key() to service_role;
