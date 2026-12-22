create or replace function public.kibar_guard_petugas_self_profile_update()
returns trigger
language plpgsql
set search_path = pg_catalog, public
as $function$
begin
  if auth.uid() = old.id and old.role = 'PETUGAS'::public.kibar_role then
    if (to_jsonb(new) - array['full_name','work_district','staff_official_id'])
       is distinct from
       (to_jsonb(old) - array['full_name','work_district','staff_official_id']) then
      raise exception 'Petugas hanya dapat mengubah nama, wilayah kerja, dan ID resmi pada profilnya sendiri.'
        using errcode = '42501';
    end if;
  end if;
  return new;
end;
$function$;

notify pgrst, 'reload schema';
