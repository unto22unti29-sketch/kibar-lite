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
grant select on public.animal_parentage to authenticated;
revoke insert, update, delete on public.animal_parentage from authenticated;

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
  on conflict (birth_record_id) do nothing;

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


-- Replace the initial IB RPC: an explicitly selected permanent ID is authoritative.
-- Mutable farmer/location snapshots no longer cause a second animal identity.
create or replace function public.kibar_create_animal_ib(
  p_ib jsonb,
  p_animal_id uuid default null
)
returns table(animal_id uuid, insemination_id uuid)
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
declare
  v_uid uuid := auth.uid();
  v_profile public.profiles%rowtype;
  v_animal_id uuid;
  v_ib_id uuid;
  v_animal public.animals%rowtype;
begin
  if v_uid is null then
    raise exception 'Autentikasi diperlukan.' using errcode = '42501';
  end if;

  select * into v_profile
  from public.profiles
  where id = v_uid
    and approval_status = 'APPROVED'::public.kibar_approval_status
    and role = any(array['SUPERADMIN'::public.kibar_role,'ADMIN'::public.kibar_role,'PETUGAS'::public.kibar_role]);

  if not found then
    raise exception 'Akun tidak memiliki izin mencatat IB.' using errcode = '42501';
  end if;

  if jsonb_typeof(p_ib) <> 'object'
     or nullif(trim(p_ib->>'ib_date'), '') is null
     or nullif(trim(p_ib->>'district'), '') is null
     or nullif(trim(p_ib->>'village'), '') is null
     or nullif(trim(p_ib->>'farmer_name'), '') is null
     or nullif(trim(p_ib->>'animal_name'), '') is null
     or nullif(trim(p_ib->>'dam_type'), '') is null then
    raise exception 'Data IB wajib belum lengkap.' using errcode = '22023';
  end if;

  if p_animal_id is null then
    insert into public.animals (
      created_by, farmer_profile_id, farmer_name, animal_name, district, village, dam_type
    ) values (
      v_uid, null, trim(p_ib->>'farmer_name'), trim(p_ib->>'animal_name'),
      trim(p_ib->>'district'), trim(p_ib->>'village'), nullif(trim(p_ib->>'dam_type'), '')
    ) returning id into v_animal_id;
  else
    select * into v_animal
    from public.animals a
    where a.id = p_animal_id
      and (
        v_profile.role in ('ADMIN'::public.kibar_role,'SUPERADMIN'::public.kibar_role)
        or a.created_by = v_uid
      );

    if not found then
      raise exception 'Identitas ternak tidak ditemukan atau tidak dapat diakses.' using errcode = '42501';
    end if;
    v_animal_id := v_animal.id;
  end if;

  insert into public.inseminations (
    animal_id, created_by, farmer_profile_id, ib_date, district, village,
    farmer_name, animal_name, dam_type, dam_age_years, bull, batch
  ) values (
    v_animal_id, v_uid, v_animal.farmer_profile_id, (p_ib->>'ib_date')::date,
    trim(p_ib->>'district'), trim(p_ib->>'village'),
    trim(p_ib->>'farmer_name'), trim(p_ib->>'animal_name'),
    nullif(trim(p_ib->>'dam_type'), ''),
    nullif(p_ib->>'dam_age_years', '')::numeric,
    nullif(trim(p_ib->>'bull'), ''),
    nullif(trim(p_ib->>'batch'), '')
  ) returning id into v_ib_id;

  return query select v_animal_id, v_ib_id;
end;
$function$;

revoke all on function public.kibar_create_animal_ib(jsonb, uuid) from public;
grant execute on function public.kibar_create_animal_ib(jsonb, uuid) to authenticated;

-- A calf becomes a permanent animal only after a birth is confirmed.
create or replace function public.kibar_create_calf_identity()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
declare
  v_mother public.animals%rowtype;
  v_calf_id uuid;
  v_actor uuid := coalesce(new.created_by, new.confirmed_by, auth.uid());
begin
  if tg_op = 'UPDATE'
     and old.calf_animal_id is not null
     and (
       new.insemination_id is distinct from old.insemination_id
       or new.mother_animal_id is distinct from old.mother_animal_id
       or new.calf_animal_id is distinct from old.calf_animal_id
       or new.confirmation_status <> 'TERKONFIRMASI'
     ) then
    raise exception 'Kelahiran terkonfirmasi tidak dapat dipindah induk, mengganti identitas anak, atau dibatalkan melalui edit biasa.' using errcode = '23514';
  end if;

  if new.confirmation_status <> 'TERKONFIRMASI'
     or new.mother_animal_id is null
     or nullif(trim(new.calf_name), '') is null then
    return new;
  end if;

  select * into v_mother from public.animals where id = new.mother_animal_id;
  if not found then
    raise exception 'Identitas induk tidak ditemukan.' using errcode = '23503';
  end if;

  -- Never trust a client-supplied calf_animal_id on first confirmation.
  -- A new calf identity is minted by this trigger; an existing confirmed
  -- identity is immutable and handled by the guard above.
  if tg_op = 'INSERT' then
    new.calf_animal_id := null;
  elsif old.calf_animal_id is null then
    new.calf_animal_id := null;
  end if;

  if new.calf_animal_id is null then
    insert into public.animals (
      created_by, farmer_profile_id, farmer_name, animal_name, district, village, dam_type
    ) values (
      coalesce(v_actor, v_mother.created_by), v_mother.farmer_profile_id,
      v_mother.farmer_name, trim(new.calf_name), v_mother.district,
      v_mother.village, v_mother.dam_type
    ) returning id into v_calf_id;
    new.calf_animal_id := v_calf_id;
  else
    v_calf_id := new.calf_animal_id;
    update public.animals set animal_name = trim(new.calf_name), updated_at = now()
    where id = v_calf_id;
  end if;

  return new;
end;
$function$;

create or replace function public.kibar_link_calf_parentage()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
declare
  v_created_by uuid;
begin
  if new.confirmation_status <> 'TERKONFIRMASI'
     or new.mother_animal_id is null
     or new.calf_animal_id is null then
    return new;
  end if;

  select coalesce(new.created_by, new.confirmed_by, m.created_by)
    into v_created_by
  from public.animals m where m.id = new.mother_animal_id;

  insert into public.animal_parentage (
    mother_animal_id, calf_animal_id, birth_record_id, created_by
  ) values (
    new.mother_animal_id, new.calf_animal_id, new.id, v_created_by
  )
  on conflict (birth_record_id) do nothing;

  return new;
end;
$function$;

-- Trigger names enforce deterministic alphabetical execution:
-- first derive mother_animal_id from the IB, then create the confirmed calf.
drop trigger if exists trg_kibar_create_calf_identity on public.birth_records;
drop trigger if exists trg_kibar_birth_animal_identity on public.birth_records;
drop trigger if exists trg_kibar_00_birth_animal_identity on public.birth_records;
drop trigger if exists trg_kibar_10_create_calf_identity on public.birth_records;
create trigger trg_kibar_00_birth_animal_identity
before insert or update of insemination_id
on public.birth_records
for each row execute function public.kibar_set_birth_animal_identity();
create trigger trg_kibar_10_create_calf_identity
before insert or update of calf_name, insemination_id, confirmation_status
on public.birth_records
for each row execute function public.kibar_create_calf_identity();

drop trigger if exists trg_kibar_link_calf_parentage on public.birth_records;
create trigger trg_kibar_link_calf_parentage
after insert or update of calf_name, insemination_id, calf_animal_id, confirmation_status
on public.birth_records
for each row execute function public.kibar_link_calf_parentage();
