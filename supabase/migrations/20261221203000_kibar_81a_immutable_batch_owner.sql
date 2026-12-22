-- Enforce immutable Bull ownership for each Batch on new operational data.
-- Legacy/demo history is intentionally excluded from ownership seeding; the table
-- starts empty and the first new record establishes the permanent owner.

create table if not exists public.ib_batch_ownership (
  batch_key text primary key,
  batch_value text not null,
  bull_key text not null,
  bull_value text not null,
  first_insemination_id uuid not null,
  ownership_basis text not null default 'FIRST_NEW_OPERATIONAL_IB'
    check (ownership_basis = 'FIRST_NEW_OPERATIONAL_IB'),
  created_at timestamptz not null default now(),
  constraint ib_batch_ownership_batch_key_nonempty check (length(batch_key) > 0),
  constraint ib_batch_ownership_bull_key_nonempty check (length(bull_key) > 0)
);

comment on table public.ib_batch_ownership is
  'Canonical immutable owner for each normalized Batch, established by the first new operational IB record after migration.';

-- Intentionally do not seed from legacy/demo IB history.
-- The ownership table starts empty; new operational records establish ownership.
-- Historical Bull/Batch conflicts are not imported as permanent restrictions.

alter table public.ib_batch_ownership enable row level security;
revoke all on table public.ib_batch_ownership from anon, authenticated;
grant all on table public.ib_batch_ownership to service_role;

create or replace function public.enforce_ib_batch_owner()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_batch_key text;
  v_bull_key text;
  v_batch_value text;
  v_bull_value text;
  v_owner public.ib_batch_ownership%rowtype;
begin
  v_batch_value := nullif(trim(new.batch), '');
  v_bull_value := nullif(trim(new.bull), '');

  -- Batch without a Bull is outside this ownership rule.
  if v_batch_value is null or v_bull_value is null then
    return new;
  end if;

  v_batch_key := lower(regexp_replace(v_batch_value, '[[:space:]]+', ' ', 'g'));
  v_bull_key := lower(regexp_replace(v_bull_value, '[[:space:]]+', ' ', 'g'));

  -- Serialize concurrent first-time assignments for the same normalized Batch.
  perform pg_advisory_xact_lock(hashtextextended(v_batch_key, 81081));

  select *
    into v_owner
  from public.ib_batch_ownership
  where batch_key = v_batch_key
  for update;

  if not found then
    -- An UPDATE to a legacy row must never claim ownership retroactively.
    -- Ownership is established only by a new INSERT after this migration.
    if tg_op = 'UPDATE' then
      return new;
    end if;

    insert into public.ib_batch_ownership
      (batch_key, batch_value, bull_key, bull_value, first_insemination_id)
    values
      (v_batch_key, v_batch_value, v_bull_key, v_bull_value, new.id);
    return new;
  end if;

  if v_owner.bull_key <> v_bull_key then
    raise exception using
      errcode = '23514',
      message = format(
        'Batch "%s" sudah menjadi milik Bull "%s" dan tidak dapat dipasangkan dengan Bull "%s".',
        v_owner.batch_value,
        v_owner.bull_value,
        v_bull_value
      );
  end if;

  return new;
end;
$$;

revoke all on function public.enforce_ib_batch_owner() from public, anon, authenticated;

drop trigger if exists trg_enforce_ib_batch_owner on public.inseminations;
create trigger trg_enforce_ib_batch_owner
before insert or update of bull, batch
on public.inseminations
for each row
execute function public.enforce_ib_batch_owner();
