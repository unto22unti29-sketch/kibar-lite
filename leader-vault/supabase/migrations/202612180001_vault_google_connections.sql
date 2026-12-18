-- KIBAR Leader Vault only. Additive metadata for encrypted Google OAuth refresh token.
-- Review and apply ONLY to the dedicated kibar-lite-demo-staging project.
create table if not exists public.vault_google_connections (
  id text primary key check (id = 'primary'),
  encrypted_token jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.vault_google_connections enable row level security;
revoke all on table public.vault_google_connections from anon, authenticated;
grant all on table public.vault_google_connections to service_role;
insert into public.vault_google_connections (id, encrypted_token)
values ('primary', '{"pending":true}'::jsonb)
on conflict (id) do nothing;