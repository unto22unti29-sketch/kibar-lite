-- KIBAR 8.1A: persist editable insemination sequence numbers.
-- Backfill only rows with a permanent animal identity. Legacy rows without animal_id
-- remain NULL and excluded from legacy reconstruction; do not infer sequence from names or farmer details.
-- New rows default to IB number 1; application logic supplies the next number for repeats.

alter table public.inseminations
  add column if not exists ib_number integer;

with ranked as (
  select
    id,
    row_number() over (
      partition by animal_id
      order by ib_date asc nulls last, created_at asc nulls last, id asc
    )::integer as assigned_number
  from public.inseminations
  where animal_id is not null
    and ib_number is null
)
update public.inseminations i
set ib_number = ranked.assigned_number
from ranked
where i.id = ranked.id
  and i.ib_number is null;

alter table public.inseminations
  alter column ib_number set default 1;

alter table public.inseminations
  drop constraint if exists inseminations_ib_number_positive;
alter table public.inseminations
  add constraint inseminations_ib_number_positive
  check (ib_number is null or ib_number >= 1);

create index if not exists inseminations_animal_created_ib_number_idx
  on public.inseminations (animal_id, created_at desc);
