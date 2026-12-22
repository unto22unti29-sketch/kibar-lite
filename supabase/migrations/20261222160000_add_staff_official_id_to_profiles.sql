-- KIBAR Lite: persist optional official staff identifier on the Petugas profile.
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS staff_official_id text;
