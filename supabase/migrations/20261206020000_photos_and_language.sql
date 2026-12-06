-- Provider photos (so families can recognise people they know) and the
-- language chosen at first registration.

alter table public.providers add column photo_path text;
alter table public.profiles add column language text not null default 'te' check (language in ('te', 'en'));

-- A new photo on an approved listing sends it back for review, so nobody can
-- swap in someone else's face after approval. Same for a new ID proof.
create or replace function public.guard_provider() returns trigger
language plpgsql as $$
begin
  if not public.is_app_user() or public.is_super_admin() then return new; end if;
  if tg_op = 'INSERT' then
    new.verified := false; new.rating := null; new.completed_bookings := 0;
    new.expected_fee := coalesce(new.expected_fee, new.base_fee);
    new.base_fee := new.expected_fee;
    return new;
  end if;
  if new.base_fee is distinct from old.base_fee then
    raise exception 'Only the super admin can set prices.';
  end if;
  if (new.rating is distinct from old.rating or new.completed_bookings is distinct from old.completed_bookings)
     and not public.is_admin() then
    raise exception 'Only an admin can change ratings.';
  end if;
  if new.verified is distinct from old.verified and not public.is_admin() then
    raise exception 'Only an admin can verify providers.';
  end if;
  if not public.is_admin() and old.verified
     and (new.photo_path is distinct from old.photo_path or new.id_proof_path is distinct from old.id_proof_path) then
    new.verified := false;
    new.emergency_available := false;
  end if;
  return new;
end $$;

-- Photos are public (shown in the app); each provider writes only their own folder.
do $$
begin
  if exists (select 1 from information_schema.schemata where schema_name = 'storage') then
    insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
    values ('provider-photos', 'provider-photos', true, 2097152, array['image/jpeg', 'image/png', 'image/webp'])
    on conflict (id) do nothing;
    execute $p$create policy "upload own photo" on storage.objects for insert to authenticated
      with check (bucket_id = 'provider-photos' and (storage.foldername(name))[1] = auth.uid()::text)$p$;
    execute $p$create policy "replace own photo" on storage.objects for update to authenticated
      using (bucket_id = 'provider-photos' and (storage.foldername(name))[1] = auth.uid()::text)$p$;
    execute $p$create policy "delete own photo" on storage.objects for delete to authenticated
      using (bucket_id = 'provider-photos' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()))$p$;
  end if;
end $$;
