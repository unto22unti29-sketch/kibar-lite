-- Revoke anonymous access to privileged operational RPCs.
-- Authenticated staff retain guarded functions; scheduled purge stays postgres-only.
begin;

revoke all on function public.kibar_create_animal_ib(jsonb, uuid) from public, anon;
grant execute on function public.kibar_create_animal_ib(jsonb, uuid) to authenticated;

revoke all on function public.kibar_delete_spam_permanently(uuid) from public, anon;
grant execute on function public.kibar_delete_spam_permanently(uuid) to authenticated;

revoke all on function public.kibar_move_to_spam(text, uuid) from public, anon;
grant execute on function public.kibar_move_to_spam(text, uuid) to authenticated;

revoke all on function public.kibar_restore_from_spam(uuid) from public, anon;
grant execute on function public.kibar_restore_from_spam(uuid) to authenticated;

-- pg_cron job 1 runs as postgres, the function owner.
revoke all on function public.kibar_purge_expired_spam() from public, anon, authenticated;

commit;
