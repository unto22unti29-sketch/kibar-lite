-- KIBAR 8.1A: persist editable insemination sequence numbers.
-- Historical rows are initialized chronologically per permanent animal identity.
-- This migration is committed to the feature branch only; it is NOT applied to any database.

alter table public.inseminations
  add column if not exists ib_number integer;

with ranked as (
  select
    id,
    row_number() over (
      partition by coalesce(
        animal_id::text,
        lower(trim(coalesce(district,''))) || '|' ||
        lower(trim(coalesce(village,''))) || '|' ||
        lower(trim(coalesce(farmer_name,''))) || '|' ||
        lower(trim(coalesce(animal_name,''))) || '|' ||
        lower(trim(coalesce(dam_type,'')))
      )
      order by ib_date asc nulls last, created_at asc nulls last, id asc
    )::integer as assigned_number
  from public.inseminations
  where ib_number is null
)
update public.inseminations i
set ib_number = ranked.assigned_number
from ranked
where i.id = ranked.id
  and i.ib_number is null;

alter table public.inseminations
  alter column ib_number set default 1,
  alter column ib_number set not null;

alter table public.inseminations
  drop constraint if exists inseminations_ib_number_positive;
alter table public.inseminations
  add constraint inseminations_ib_number_positive check (ib_number >= 1);

create index if not exists inseminations_animal_created_ib_number_idx
  on public.inseminations (animal_id, created_at desc);
