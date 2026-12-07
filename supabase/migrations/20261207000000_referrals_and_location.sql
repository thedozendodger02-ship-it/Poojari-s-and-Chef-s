-- Referrals and provider location.
--
-- * Anyone signed in can register a poojari or chef they know, with the
--   provider's phone, photo, ID proof and location taken on the spot.
--   The person who registered them earns a reward (amounts set by the super
--   admin) once that provider's first booking has taken place.
-- * Every listing needs a location (latitude/longitude) before approval.
--   Phone and location are private: admins, the provider and the person who
--   registered them can see them; families cannot.
-- * A listing no longer needs its own login. It becomes the provider's when
--   they sign in with the same phone number. Until then admins answer
--   booking requests for them by phone.

-- ---------------------------------------------------------------- rates
alter table public.app_rules
  add column referral_reward_poojari int not null default 100 check (referral_reward_poojari between 0 and 10000),
  add column referral_reward_chef int not null default 100 check (referral_reward_chef between 0 and 10000);

-- ---------------------------------------------------------------- listings without a login
alter table public.providers drop constraint providers_id_fkey;
alter table public.providers alter column id set default gen_random_uuid();
alter table public.providers
  add column user_id uuid unique references public.profiles(id) on delete set null,   -- who runs this listing
  add column added_by uuid references public.profiles(id) on delete set null;         -- who registered it (referral)
update public.providers set user_id = id;

alter table public.profiles add column upi_id text check (upi_id ~ '^[A-Za-z0-9._-]{2,64}@[A-Za-z0-9.-]{2,64}$');

-- Last 10 digits, so +91 98480 12345, 919848012345 and 9848012345 match.
create or replace function public.digits10(p text) returns text
language sql immutable as $$ select right(regexp_replace(coalesce(p, ''), '\D', '', 'g'), 10) $$;

create or replace function public.my_provider_id() returns uuid
language sql stable security definer set search_path = public as $$
  select id from providers where user_id = auth.uid()
$$;

create table public.provider_private (
  provider_id uuid primary key references public.providers(id) on delete cascade,
  phone text,
  latitude double precision check (latitude between -90 and 90),
  longitude double precision check (longitude between -180 and 180),
  location_accuracy_m int check (location_accuracy_m >= 0),
  location_mocked boolean not null default false,       -- the phone reported a fake GPS app
  location_at timestamptz,
  call_confirmed_by uuid references public.profiles(id),  -- admin called a referred provider
  call_confirmed_at timestamptz
);
create unique index provider_phone_unique on public.provider_private (public.digits10(phone))
  where phone is not null and phone <> '';

insert into public.provider_private (provider_id, phone)
select p.id, pr.phone from public.providers p join public.profiles pr on pr.id = p.user_id
on conflict do nothing;

alter table public.provider_private enable row level security;
revoke insert, update, delete on public.provider_private from anon, authenticated;
create policy "admins, the provider and who registered them" on public.provider_private for select using (
  public.is_admin() or exists (select 1 from providers p where p.id = provider_id
                                and (p.user_id = auth.uid() or p.added_by = auth.uid())));

-- ---------------------------------------------------------------- rewards
create table public.referral_rewards (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null unique references public.providers(id) on delete cascade,
  referrer_id uuid not null references public.profiles(id) on delete cascade,
  amount int not null check (amount > 0),        -- fixed when registered, as advertised then
  status text not null default 'pending' check (status in ('pending', 'earned', 'paid', 'cancelled')),
  created_at timestamptz not null default now(),
  earned_at timestamptz,
  paid_at timestamptz,
  note text not null default ''                  -- UPI reference, or why it was cancelled
);
create index on public.referral_rewards (referrer_id);
alter table public.referral_rewards enable row level security;
revoke insert, update, delete on public.referral_rewards from anon, authenticated;
create policy "own rewards; admins see all" on public.referral_rewards for select
  using (referrer_id = auth.uid() or public.is_admin());

-- ---------------------------------------------------------------- approval rule
-- Null when the listing may be approved, otherwise the reason.
create or replace function public.listing_problem(p public.providers) returns text
language plpgsql stable security definer set search_path = public as $$
declare v provider_private;
begin
  select * into v from provider_private where provider_id = p.id;
  if p.photo_path is null then return 'Approval needs a photo.'; end if;
  if p.id_proof_path is null then return 'Approval needs an ID proof.'; end if;
  if v.latitude is null or v.longitude is null then return 'Approval needs the location.'; end if;
  if p.added_by is not null and v.call_confirmed_at is null then
    return 'Call the provider to confirm before approving.';
  end if;
  return null;
end $$;

create or replace function public.guard_provider() returns trigger
language plpgsql as $$
declare problem text;
begin
  if not public.is_app_user() then return new; end if;

  -- Who owns a listing is never set by the app directly.
  if tg_op = 'INSERT' then
    if new.id is distinct from auth.uid() then
      raise exception 'Register others with "Register a poojari or chef".';
    end if;
    new.user_id := auth.uid();
    new.added_by := null;
  elsif new.user_id is distinct from old.user_id or new.added_by is distinct from old.added_by then
    raise exception 'Not allowed.';
  end if;

  if new.emergency_available and new.user_id is null then
    raise exception 'Emergency availability needs the provider to use the app.';
  end if;
  if tg_op = 'UPDATE' and new.verified and not old.verified then
    problem := public.listing_problem(new);
    if problem is not null then raise exception '%', problem; end if;
  end if;

  if public.is_super_admin() then return new; end if;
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

drop policy "verified providers are public" on public.providers;
drop policy "edit own listing" on public.providers;
create policy "verified providers are public" on public.providers for select
  using (verified or user_id = auth.uid() or added_by = auth.uid() or public.is_admin());
create policy "edit own listing" on public.providers for update
  using (user_id = auth.uid() or public.is_admin());

-- ---------------------------------------------------------------- location
create or replace function public.check_location(p_lat double precision, p_lng double precision) returns void
language plpgsql immutable as $$
begin
  if p_lat is null or p_lng is null or p_lat not between 6 and 37.5 or p_lng not between 68 and 97.5 then
    raise exception 'Location must be in India. Turn on location and try again.';
  end if;
end $$;

-- The provider (or an admin) records where the provider is. A new location
-- on an approved listing sends it back for review.
create or replace function public.set_listing_location(p_provider uuid, p_lat double precision,
  p_lng double precision, p_accuracy int default null, p_mocked boolean default false)
returns void language plpgsql security definer set search_path = public as $$
declare p providers;
begin
  select * into p from providers where id = p_provider;
  if not found or not (p.user_id = auth.uid() or is_admin()) then raise exception 'Not allowed.'; end if;
  perform check_location(p_lat, p_lng);
  insert into provider_private (provider_id, phone, latitude, longitude, location_accuracy_m, location_mocked, location_at)
  values (p.id, (select phone from profiles where id = p.user_id), p_lat, p_lng, p_accuracy, coalesce(p_mocked, false), now())
  on conflict (provider_id) do update
    set latitude = excluded.latitude, longitude = excluded.longitude,
        location_accuracy_m = excluded.location_accuracy_m, location_mocked = excluded.location_mocked,
        location_at = now(), phone = coalesce(provider_private.phone, excluded.phone);
  if p.verified and not is_admin() then
    update providers set verified = false, emergency_available = false where id = p.id;
  end if;
end $$;

-- ---------------------------------------------------------------- referral
create or replace function public.refer_provider(p_type public.provider_type, p_name text, p_phone text,
  p_specialities text, p_languages text, p_expected_fee int, p_days text[], p_photo_path text,
  p_id_proof_path text, p_lat double precision, p_lng double precision, p_accuracy int default null,
  p_mocked boolean default false)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  uid uuid := auth.uid();
  ph text := digits10(p_phone);
  r app_rules;
  new_id uuid;
  reward int;
begin
  if uid is null then raise exception 'Sign in first.'; end if;
  if ph !~ '^[6-9][0-9]{9}$' then raise exception 'Enter a valid 10-digit mobile number.'; end if;
  if ph = digits10((select phone from profiles where id = uid)) then
    raise exception 'This is your own number. To list yourself, use "Register as a poojari or chef".';
  end if;
  if exists (select 1 from provider_private where digits10(phone) = ph) then
    raise exception 'This number is already registered.';
  end if;
  if length(trim(coalesce(p_name, ''))) = 0 then raise exception 'Enter the name.'; end if;
  if coalesce(p_expected_fee, 0) <= 0 then raise exception 'Enter the expected fee.'; end if;
  -- files must be ones this person uploaded
  if p_photo_path is null or split_part(p_photo_path, '/', 1) <> uid::text then raise exception 'Add a photo.'; end if;
  if p_id_proof_path is null or split_part(p_id_proof_path, '/', 1) <> uid::text then raise exception 'Upload the ID proof.'; end if;
  perform check_location(p_lat, p_lng);
  if (select count(*) from providers where added_by = uid and created_at > now() - interval '1 day') >= 10 then
    raise exception 'You can register up to 10 people a day.';
  end if;

  insert into providers (type, display_name, specialities, languages, base_fee, expected_fee, available_days,
                         photo_path, id_proof_path, added_by)
  values (p_type, trim(p_name), coalesce(p_specialities, ''), coalesce(p_languages, ''), p_expected_fee,
          p_expected_fee, coalesce(p_days, '{}'), p_photo_path, p_id_proof_path, uid)
  returning id into new_id;
  insert into provider_private (provider_id, phone, latitude, longitude, location_accuracy_m, location_mocked, location_at)
  values (new_id, '+91' || ph, p_lat, p_lng, p_accuracy, coalesce(p_mocked, false), now());

  select * into r from app_rules;
  reward := case p_type when 'poojari' then r.referral_reward_poojari else r.referral_reward_chef end;
  if reward > 0 then
    insert into referral_rewards (provider_id, referrer_id, amount) values (new_id, uid, reward);
  end if;
  return new_id;
end $$;

-- An admin records that they called a referred provider and they agreed to be listed.
create or replace function public.confirm_provider_call(p_provider uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not is_admin() then raise exception 'Admins only.'; end if;
  update provider_private set call_confirmed_by = auth.uid(), call_confirmed_at = now()
   where provider_id = p_provider;
  if not found then raise exception 'Not found.'; end if;
end $$;

-- After sign-in: a listing registered with my phone number becomes mine.
create or replace function public.claim_my_listing() returns uuid
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := auth.uid();
  ph text;
  pid uuid;
begin
  if uid is null or exists (select 1 from providers where user_id = uid) then return null; end if;
  select digits10(coalesce(u.phone, pr.phone)) into ph
    from auth.users u left join profiles pr on pr.id = u.id where u.id = uid;
  if coalesce(length(ph), 0) < 10 then return null; end if;
  update providers p set user_id = uid
    from provider_private v
   where v.provider_id = p.id and p.user_id is null and digits10(v.phone) = ph
  returning p.id into pid;
  if pid is null then return null; end if;
  -- nobody earns a reward for registering themselves
  update referral_rewards set status = 'cancelled', note = 'Registered their own number.'
   where provider_id = pid and referrer_id = uid and status in ('pending', 'earned');
  update profiles set role = 'provider' where id = uid and role = 'customer';
  return pid;
end $$;

-- Rewards are earned once the provider's first booking has taken place.
create or replace function public.award_referrals() returns int
language plpgsql security definer set search_path = public as $$
declare n int;
begin
  update referral_rewards rr set status = 'earned', earned_at = now()
    from providers p
   where rr.status = 'pending' and p.id = rr.provider_id and p.verified
     and (exists (select 1 from booking_requests b where b.provider_id = p.id
                   and b.status in ('confirmed', 'won') and b.slot_start < now())
          or exists (select 1 from emergency_requests e where e.provider_id = p.id
                      and e.status = 'accepted' and e.needed_at < now()));
  get diagnostics n = row_count;
  return n;
end $$;

-- Super admin, after sending the money by UPI.
create or replace function public.mark_referral_paid(p_reward uuid, p_note text default '')
returns void language plpgsql security definer set search_path = public as $$
begin
  if not is_super_admin() then raise exception 'Only the super admin can do this.'; end if;
  update referral_rewards set status = 'paid', paid_at = now(), note = coalesce(p_note, '')
   where id = p_reward and status = 'earned';
  if not found then raise exception 'Only earned rewards can be marked paid.'; end if;
end $$;

create or replace function public.cancel_referral(p_reward uuid, p_note text default '')
returns void language plpgsql security definer set search_path = public as $$
begin
  if not is_super_admin() then raise exception 'Only the super admin can do this.'; end if;
  update referral_rewards set status = 'cancelled', note = coalesce(p_note, '')
   where id = p_reward and status in ('pending', 'earned');
  if not found then raise exception 'This reward cannot be cancelled.'; end if;
end $$;

-- ---------------------------------------------------------------- bookings by listing id
create or replace function public.respond_to_request(p_request uuid, p_accept boolean)
returns void language plpgsql security definer set search_path = public as $$
declare pct int;
begin
  select standard_commission_percent into pct from app_rules;
  update booking_requests r
     set status = case when p_accept then 'confirmed' else 'declined' end,
         platform_commission = case when p_accept then floor(price * pct / 100.0)::int end,
         provider_payout = case when p_accept then price - floor(price * pct / 100.0)::int end
   where r.id = p_request and r.status = 'pending'
     and (r.provider_id = my_provider_id()
          -- admins answer for providers who do not use the app yet
          or (is_admin() and exists (select 1 from providers p where p.id = r.provider_id and p.user_id is null)));
  if not found then raise exception 'Request not found or already answered.'; end if;
end $$;

drop policy "see own requests" on public.booking_requests;
create policy "see own requests" on public.booking_requests for select
  using (customer_id = auth.uid() or provider_id = public.my_provider_id() or public.is_admin());

drop policy "see own or relevant emergencies" on public.emergency_requests;
create policy "see own or relevant emergencies" on public.emergency_requests for select using (
  customer_id = auth.uid() or provider_id = public.my_provider_id() or public.is_admin()
  or (status = 'open' and exists (select 1 from providers p where p.user_id = auth.uid() and p.verified
                                    and p.emergency_available and p.type = emergency_requests.type)));

create or replace function public.accept_emergency(p_request uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  r app_rules;
  e emergency_requests;
  p providers;
  total int;
  commission int;
begin
  select * into r from app_rules;
  select * into p from providers where user_id = auth.uid();
  if not found or not p.verified then raise exception 'Only verified providers can accept.'; end if;
  if not p.emergency_available then raise exception 'Turn on emergency availability first.'; end if;
  select * into e from emergency_requests where id = p_request for update;
  if not found or e.status <> 'open' or e.needed_at <= now() then
    raise exception 'This request has already been taken or has expired.';
  end if;
  if e.type <> p.type then raise exception 'This request is for a %.', e.type; end if;
  total := emergency_price(p.base_fee);
  if e.max_budget is not null and total > e.max_budget then
    raise exception 'Your emergency price % is above this family''s budget of %.', inr(total), inr(e.max_budget);
  end if;
  commission := floor((total - p.base_fee) * r.platform_share)::int;
  update emergency_requests set status = 'accepted', provider_id = p.id, price = total,
         platform_commission = commission, provider_payout = total - commission, accepted_at = now()
   where id = e.id;
  return jsonb_build_object('price', total, 'payout', total - commission);
end $$;

drop view public.booking_view;
create view public.booking_view as
  select r.id, r.provider_id, r.customer_id, r.slot_start, r.status, r.price,
         r.platform_commission, r.provider_payout, r.created_at,
         pr.display_name as provider_name, pr.type as provider_type,
         c.full_name as customer_name, c.locality as customer_locality,
         case when r.status in ('confirmed', 'won') or public.is_admin() then coalesce(v.phone, pp.phone) end as provider_phone,
         case when r.status in ('confirmed', 'won') or public.is_admin() then c.phone end as customer_phone,
         r.customer_id = auth.uid() as i_am_customer,
         pr.user_id is not null as provider_has_app
    from booking_requests r
    join providers pr on pr.id = r.provider_id
    left join profiles pp on pp.id = pr.user_id
    left join provider_private v on v.provider_id = pr.id
    join profiles c on c.id = r.customer_id
   where r.customer_id = auth.uid() or r.provider_id = public.my_provider_id() or public.is_admin();

drop view public.emergency_view;
create view public.emergency_view as
  select e.*, pr.display_name as provider_name,
         case when e.status = 'accepted' and (e.customer_id = auth.uid() or public.is_admin())
              then coalesce(v.phone, pp.phone) end as provider_phone,
         c.full_name as customer_name,
         case when e.status = 'accepted' and (e.provider_id = public.my_provider_id() or public.is_admin())
              then c.phone end as customer_phone,
         e.customer_id = auth.uid() as i_am_customer,
         case when me.id is not null then public.emergency_price(me.base_fee) end as my_price
    from emergency_requests e
    join profiles c on c.id = e.customer_id
    left join providers pr on pr.id = e.provider_id
    left join profiles pp on pp.id = pr.user_id
    left join provider_private v on v.provider_id = pr.id
    left join providers me on me.user_id = auth.uid() and me.verified and me.type = e.type
   where e.customer_id = auth.uid() or e.provider_id = public.my_provider_id() or public.is_admin()
      or (e.status = 'open' and me.emergency_available);

revoke all on public.booking_view, public.emergency_view from anon;
grant select on public.booking_view, public.emergency_view to authenticated;

-- ---------------------------------------------------------------- grants and schedule
revoke all on function public.award_referrals() from public, anon, authenticated;
revoke all on function public.listing_problem(public.providers) from public, anon;
grant execute on function public.set_listing_location(uuid, double precision, double precision, int, boolean),
  public.refer_provider(public.provider_type, text, text, text, text, int, text[], text, text,
                        double precision, double precision, int, boolean),
  public.confirm_provider_call(uuid), public.claim_my_listing(), public.mark_referral_paid(uuid, text),
  public.cancel_referral(uuid, text), public.my_provider_id() to authenticated;

do $$
begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    perform cron.schedule('award-referrals', '*/15 * * * *', 'select public.award_referrals()');
  end if;
end $$;
