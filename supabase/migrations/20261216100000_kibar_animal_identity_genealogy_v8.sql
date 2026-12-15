-- KIBAR Lite v8: permanent animal identity + genealogy chain.
-- Additive only. No legacy records are auto-matched by names.
-- Review and apply only after backup and approval.

alter table public.pkb_records
  add column if not exists animal_id uuid references public.animals(id) on delete restrict;

alter table public.birth_records
  add column if not exists mother_animal_id uuid references public.animals(id) on delete restrict,
  add column if not exists calf_animal_id uuid references public.animals(id) on delete restrict;

-- New genealogy edges. A calf can later become a mother in another edge.
create table if not exists public.animal_parentage (
  id uuid primary key default gen_random_uuid(),
  mother_animal_id uuid not null references public.animals(id) on delete restrict,
  calf_animal_id uuid not null references public.animals(id) on delete restrict,
  birth_record_id uuid not null unique references public.birth_records(id) on delete restrict,
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  constraint animal_parentage_not_self check (mother_animal_id <> calf_animal_id),
  constraint animal_parentage_unique_pair unique (mother_animal_id, calf_animal_id)
);

create index if not exists animal_parentage_mother_idx on public.animal_parentage(mother_animal_id);
create index if not exists animal_parentage_calf_idx on public.animal_parentage(calf_animal_id);
create index if not exists pkb_records_animal_id_idx on public.pkb_records(animal_id);
create index if not exists birth_records_mother_animal_id_idx on public.birth_records(mother_animal_id);

alter table public.animal_parentage enable row level security;
grant select, insert on public.animal_parentage to authenticated;

drop policy if exists animal_parentage_read on public.animal_parentage;
create policy animal_parentage_read on public.animal_parentage
for select to authenticated using (
  exists (
    select 1 from public.animals m
    where m.id = animal_parentage.mother_animal_id
  )
  and exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.approval_status = 'APPROVED'::public.kibar_approval_status
      and (
        p.role in ('SUPERADMIN'::public.kibar_role, 'ADMIN'::public.kibar_role)
        or exists (
          select 1 from public.animals m
          where m.id = animal_parentage.mother_animal_id
            and (
              (p.role = 'PETUGAS'::public.kibar_role and m.created_by = (select auth.uid()))
              or (p.role = 'PETERNAK'::public.kibar_role and m.farmer_profile_id = (select auth.uid()))
            )
        )
      )
  )
);

drop policy if exists animal_parentage_insert on public.animal_parentage;
create policy animal_parentage_insert on public.animal_parentage
for insert to authenticated with check (
  created_by = (select auth.uid())
  and exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.approval_status = 'APPROVED'::public.kibar_approval_status
      and p.role in ('SUPERADMIN'::public.kibar_role,'ADMIN'::public.kibar_role,'PETUGAS'::public.kibar_role)
  )
);

-- Keep PKB identity anchored to the animal from the selected IB.
create or replace function public.kibar_set_pkb_animal_identity()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  select i.animal_id into new.animal_id
  from public.inseminations i
  where i.id = new.insemination_id;
  return new;
end;
$$;

drop trigger if exists trg_kibar_pkb_animal_identity on public.pkb_records;
create trigger trg_kibar_pkb_animal_identity
before insert or update of insemination_id
on public.pkb_records
for each row execute function public.kibar_set_pkb_animal_identity();

-- Keep mother identity anchored to the animal from the selected IB.
create or replace function public.kibar_set_birth_animal_identity()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  select i.animal_id into new.mother_animal_id
  from public.inseminations i
  where i.id = new.insemination_id;
  return new;
end;
$$;

drop trigger if exists trg_kibar_birth_animal_identity on public.birth_records;
create trigger trg_kibar_birth_animal_identity
before insert or update of insemination_id
on public.birth_records
for each row execute function public.kibar_set_birth_animal_identity();

-- When the mother has a permanent identity and the calf has a name,
-- create a permanent calf identity and a genealogy edge. Legacy births
-- with mother_animal_id NULL are deliberately left untouched.
create or replace function public.kibar_create_calf_identity()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_mother public.animals%rowtype;
  v_calf_id uuid;
  v_actor uuid := coalesce(new.created_by, new.confirmed_by, auth.uid());
begin
  if new.mother_animal_id is null or nullif(trim(new.calf_name), '') is null then
    return new;
  end if;

  select * into v_mother
  from public.animals
  where id = new.mother_animal_id;

  if not found then
    raise exception 'Identitas induk tidak ditemukan.' using errcode = '23503';
  end if;

  if new.calf_animal_id is null then
    insert into public.animals (
      created_by, farmer_profile_id, farmer_name, animal_name, district, village, dam_type
    ) values (
      coalesce(v_actor, v_mother.created_by),
      v_mother.farmer_profile_id,
      v_mother.farmer_name,
      trim(new.calf_name),
      v_mother.district,
      v_mother.village,
      v_mother.dam_type
    )
    returning id into v_calf_id;
    new.calf_animal_id := v_calf_id;
  else
    v_calf_id := new.calf_animal_id;
  end if;

  return new;
end;
$$;

-- Parentage must be inserted AFTER the birth row exists to satisfy its FK.
create or replace function public.kibar_link_calf_parentage()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_created_by uuid;
begin
  if new.mother_animal_id is null or new.calf_animal_id is null then
    return new;
  end if;

  select coalesce(new.created_by, new.confirmed_by, m.created_by)
    into v_created_by
  from public.animals m
  where m.id = new.mother_animal_id;

  insert into public.animal_parentage (
    mother_animal_id, calf_animal_id, birth_record_id, created_by
  ) values (
    new.mother_animal_id, new.calf_animal_id, new.id, v_created_by
  )
  on conflict (birth_record_id) do update
    set mother_animal_id = excluded.mother_animal_id,
        calf_animal_id = excluded.calf_animal_id;

  return new;
end;
$$;

drop trigger if exists trg_kibar_create_calf_identity on public.birth_records;
create trigger trg_kibar_create_calf_identity
before insert or update of calf_name, insemination_id
on public.birth_records
for each row execute function public.kibar_create_calf_identity();

drop trigger if exists trg_kibar_link_calf_parentage on public.birth_records;
create trigger trg_kibar_link_calf_parentage
after insert or update of calf_name, insemination_id, calf_animal_id
on public.birth_records
for each row execute function public.kibar_link_calf_parentage();

-- Backfill only records whose parent identity is already explicit.
-- Since animals is currently empty, this updates no historical records.
update public.pkb_records p
set animal_id = i.animal_id
from public.inseminations i
where p.insemination_id = i.id
  and p.animal_id is null
  and i.animal_id is not null;

update public.birth_records b
set mother_animal_id = i.animal_id
from public.inseminations i
where b.insemination_id = i.id
  and b.mother_animal_id is null
  and i.animal_id is not null;

comment on table public.animal_parentage is
  'Permanent parentage edges. Animals may be calves in one edge and mothers in later edges.';
comment on column public.pkb_records.animal_id is
  'Permanent identity of the animal examined; derived from its insemination record.';
comment on column public.birth_records.mother_animal_id is
  'Permanent identity of the mother; derived from the selected insemination record.';
comment on column public.birth_records.calf_animal_id is
  'Permanent identity created for the calf when mother identity and calf name are known.';
