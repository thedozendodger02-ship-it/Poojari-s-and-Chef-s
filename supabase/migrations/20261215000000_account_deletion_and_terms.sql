-- Store requirements (Google Play and the App Store):
--   * users can delete their account from inside the app;
--   * the app records which version of the terms and privacy policy a
--     user agreed to.
-- Nothing else changes. Run after 20261209000000.

-- ---------------------------------------------------------------- terms
alter table public.profiles
  add column if not exists terms_version text,
  add column if not exists terms_accepted_at timestamptz,
  add column if not exists provider_terms_version text,
  add column if not exists provider_terms_accepted_at timestamptz;

-- p_provider: also the provider terms (commission, conduct), when
-- registering as a poojari or chef.
create or replace function public.accept_terms(p_version text, p_provider boolean default false)
returns void language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'Sign in first.'; end if;
  if coalesce(trim(p_version), '') = '' or length(p_version) > 20 then raise exception 'Unknown terms version.'; end if;
  if p_provider then
    update profiles set provider_terms_version = p_version, provider_terms_accepted_at = now() where id = auth.uid();
  else
    update profiles set terms_version = p_version, terms_accepted_at = now() where id = auth.uid();
  end if;
end $$;

-- ---------------------------------------------------------------- files
-- Users may remove their own uploads (the app removes a listing's photo,
-- ID proof and work photos before the account is deleted).
do $$ begin
  if exists (select 1 from pg_namespace where nspname = 'storage') then
    execute $p$drop policy if exists "delete own files" on storage.objects$p$;
    execute $p$create policy "delete own files" on storage.objects for delete to authenticated
      using (bucket_id in ('provider-photos', 'id-proofs') and (storage.foldername(name))[1] = auth.uid()::text)$p$;
  end if;
end $$;

-- ---------------------------------------------------------------- delete my account
-- Removes the signed-in user and everything that is theirs. People who had
-- a booking with them are told first. A provider listing they run is
-- removed with them (a listing someone else registered is hidden instead).
-- Money owed to them as referral rewards is forfeited (the app says so).
create or replace function public.delete_my_account()
returns void language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  my_role user_role;
  listing uuid;
  listing_name text;
  b record;
begin
  if me is null then raise exception 'Sign in first.'; end if;
  select role into my_role from profiles where id = me;
  if my_role = 'super_admin'
     and (select count(*) from profiles where role = 'super_admin') <= 1 then
    raise exception 'The only super admin cannot delete their account. Make someone else super admin first.';
  end if;

  -- As a family: tell providers about upcoming bookings that now go away.
  for b in
    select br.provider_id, br.slot_start, br.pooja_type, p.user_id
      from booking_requests br join providers p on p.id = br.provider_id
     where br.customer_id = me and br.status in ('pending', 'confirmed') and br.slot_start > now()
  loop
    if b.user_id is not null then
      perform notify(b.user_id, 'booking_cancelled',
        jsonb_build_object('slot', b.slot_start, 'pooja', b.pooja_type));
    end if;
  end loop;

  -- As a provider: tell families with upcoming bookings, then remove the listing.
  select id, display_name into listing, listing_name from providers where user_id = me or id = me limit 1;
  if listing is not null then
    for b in
      select customer_id, slot_start from booking_requests
       where provider_id = listing and status in ('pending', 'confirmed') and slot_start > now()
    loop
      perform notify(b.customer_id, 'provider_left', jsonb_build_object('provider', listing_name, 'slot', b.slot_start));
    end loop;
    for b in
      select customer_id, needed_at from emergency_requests
       where provider_id = listing and status = 'accepted' and needed_at > now()
    loop
      perform notify(b.customer_id, 'provider_left', jsonb_build_object('provider', listing_name, 'slot', b.needed_at));
    end loop;
    update emergency_requests set status = 'cancelled'
     where provider_id = listing and status = 'accepted' and needed_at > now();
    update emergency_requests set provider_id = null where provider_id = listing;
    -- A listing someone else registered (referral) is hidden, not deleted,
    -- so the referrer's record stays; it no longer belongs to anyone.
    update providers set verified = false, user_id = null where id = listing and id <> me;
    delete from providers where id = listing and id = me;
  end if;

  -- Links that would otherwise block the delete.
  update auctions set top_bidder_id = null where top_bidder_id = me;
  update provider_private set call_confirmed_by = null where call_confirmed_by = me;

  -- Everything else of theirs goes with the profile (on delete cascade).
  delete from auth.users where id = me;
end $$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
revoke all on function public.accept_terms(text, boolean) from public, anon;
grant execute on function public.accept_terms(text, boolean) to authenticated;
