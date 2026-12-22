alter table public.profiles
  add column if not exists home_lat double precision,
  add column if not exists home_lng double precision;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'profiles_home_coordinates_pair_check'
      and conrelid = 'public.profiles'::regclass
  ) then
    alter table public.profiles
      add constraint profiles_home_coordinates_pair_check
      check (
        (home_lat is null and home_lng is null)
        or (home_lat between -90 and 90 and home_lng between -180 and 180)
      );
  end if;
end $$;
