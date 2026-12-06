-- Emergency bookings, super admin control of prices and rates, provider
-- inbox and contact sharing.
--
-- Roles:  customer  < provider  < admin (verifies providers)  < super_admin
--         super_admin alone sets prices, rates, rules and roles.

alter type public.user_role add value if not exists 'super_admin';

-- plpgsql so the new enum value is only read at run time.
create or replace function public.is_admin() returns boolean
language plpgsql stable security definer set search_path = public as $$
begin
  return exists (select 1 from profiles where id = auth.uid() and role::text in ('admin', 'super_admin'));
end $$;

create or replace function public.is_super_admin() returns boolean
language plpgsql stable security definer set search_path = public as $$
begin
  return exists (select 1 from profiles where id = auth.uid() and role::text = 'super_admin');
end $$;

-- ---------------------------------------------------------------- rates
alter table public.app_rules
  add column emergency_surcharge_percent int not null default 30 check (emergency_surcharge_percent between 0 and 300),
  add column emergency_window interval not null default '48 hours',
  add column standard_commission_percent int not null default 0 check (standard_commission_percent between 0 and 100),
  add constraint rules_sane check (demand_threshold >= 2 and min_raise > 0 and max_multiple >= 2
                                   and hold_deposit_percent between 0 and 100);

create policy "super admin edits rules" on public.app_rules for update
  using (public.is_super_admin()) with check (public.is_super_admin());

-- ---------------------------------------------------------------- providers
alter table public.providers
  add column expected_fee int check (expected_fee > 0),     -- what the provider asked for
  add column emergency_available boolean not null default false;

-- Providers may edit their listing text and emergency availability.
-- Verification needs an admin; prices need the super admin.
create or replace function public.guard_provider() returns trigger
language plpgsql as $$
begin
  if not public.is_app_user() or public.is_super_admin() then return new; end if;
  if tg_op = 'INSERT' then
    new.verified := false; new.rating := null; new.completed_bookings := 0;
    new.expected_fee := coalesce(new.expected_fee, new.base_fee);
    new.base_fee := new.expected_fee;          -- until the super admin sets the price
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
  return new;
end $$;

-- Roles: only the super admin (or the server) can change them.
create or replace function public.guard_profile() returns trigger
language plpgsql as $$
begin
  if new.role is distinct from old.role and public.is_app_user() then
    if not public.is_super_admin() then raise exception 'Only the super admin can change roles.'; end if;
    if new.id = auth.uid() then raise exception 'You cannot change your own role.'; end if;
  end if;
  return new;
end $$;

-- ---------------------------------------------------------------- standard bookings
alter table public.booking_requests
  add column price int,
  add column platform_commission int,
  add column provider_payout int;

create or replace function public.price_request() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  select base_fee into new.price from providers where id = new.provider_id;
  return new;
end $$;
create trigger price_request before insert on public.booking_requests
  for each row execute function public.price_request();

create or replace function public.respond_to_request(p_request uuid, p_accept boolean)
returns void language plpgsql security definer set search_path = public as $$
declare pct int;
begin
  select standard_commission_percent into pct from app_rules;
  update booking_requests
     set status = case when p_accept then 'confirmed' else 'declined' end,
         platform_commission = case when p_accept then floor(price * pct / 100.0)::int end,
         provider_payout = case when p_accept then price - floor(price * pct / 100.0)::int end
   where id = p_request and provider_id = auth.uid() and status = 'pending';
  if not found then raise exception 'Request not found or already answered.'; end if;
end $$;

-- Auction winners pay the winning bid.
create or replace function public.close_due_auctions() returns int
language plpgsql security definer set search_path = public as $$
declare
  r app_rules;
  a auctions;
  s record;
  n int := 0;
begin
  select * into r from app_rules;
  for a in select * from auctions where status = 'open' and closes_at <= now()
           for update skip locked loop
    if a.top_bid is null then
      update auctions set status = 'no_bids' where id = a.id;
      update booking_requests set status = 'pending'
       where provider_id = a.provider_id and slot_start = a.slot_start and status = 'in_auction';
    else
      select * into s from commission_split(a.base_fee, a.top_bid, r.platform_share);
      update auctions set status = 'closed', platform_commission = s.platform_commission,
             provider_payout = s.provider_payout where id = a.id;
      update booking_requests
         set status = case when customer_id = a.top_bidder_id then 'won' else 'lost' end,
             price = case when customer_id = a.top_bidder_id then a.top_bid else price end,
             platform_commission = case when customer_id = a.top_bidder_id then s.platform_commission end,
             provider_payout = case when customer_id = a.top_bidder_id then s.provider_payout end
       where provider_id = a.provider_id and slot_start = a.slot_start and status = 'in_auction';
    end if;
    n := n + 1;
  end loop;
  update emergency_requests set status = 'expired' where status = 'open' and needed_at <= now();
  return n;
end $$;

-- ---------------------------------------------------------------- emergency
-- A family needs a poojari or chef within the emergency window. Every
-- available provider of that type sees it; the first to accept gets it at
-- base fee + emergency surcharge. The platform takes platform_share of the
-- surcharge, the same as with bidding.
create table public.emergency_requests (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id) on delete cascade,
  type public.provider_type not null,
  occasion text not null check (length(trim(occasion)) > 0),
  needed_at timestamptz not null,
  locality text not null default '',
  guests int check (guests > 0),
  max_budget int check (max_budget > 0),
  notes text not null default '',
  status text not null default 'open' check (status in ('open', 'accepted', 'cancelled', 'expired')),
  provider_id uuid references public.providers(id),
  price int,
  platform_commission int,
  provider_payout int,
  created_at timestamptz not null default now(),
  accepted_at timestamptz
);
create index on public.emergency_requests (status, type, needed_at);
alter table public.emergency_requests enable row level security;
revoke insert, update, delete on public.emergency_requests from anon, authenticated;
create policy "see own or relevant emergencies" on public.emergency_requests for select using (
  customer_id = auth.uid() or provider_id = auth.uid() or public.is_admin()
  or (status = 'open' and exists (select 1 from providers p where p.id = auth.uid() and p.verified
                                    and p.emergency_available and p.type = emergency_requests.type)));

create or replace function public.emergency_price(p_base int) returns int
language sql stable security definer set search_path = public as $$
  select p_base + ceil(p_base * emergency_surcharge_percent / 100.0)::int from app_rules
$$;

create or replace function public.create_emergency(p_type public.provider_type, p_occasion text,
  p_needed_at timestamptz, p_locality text, p_guests int default null, p_max_budget int default null,
  p_notes text default '')
returns uuid language plpgsql security definer set search_path = public as $$
declare
  r app_rules;
  new_id uuid;
begin
  if auth.uid() is null then raise exception 'Sign in first.'; end if;
  select * into r from app_rules;
  if p_needed_at <= now() then raise exception 'Pick a time in the future.'; end if;
  if p_needed_at > now() + r.emergency_window then
    raise exception 'Emergency requests are for the next % hours. For later dates, book normally.',
      extract(epoch from r.emergency_window)::int / 3600;
  end if;
  if (select count(*) from emergency_requests where customer_id = auth.uid() and status = 'open') >= 3 then
    raise exception 'You already have 3 open emergency requests.';
  end if;
  insert into emergency_requests (customer_id, type, occasion, needed_at, locality, guests, max_budget, notes)
  values (auth.uid(), p_type, trim(p_occasion), p_needed_at, coalesce(p_locality, ''), p_guests, p_max_budget,
          coalesce(p_notes, ''))
  returning id into new_id;
  return new_id;
end $$;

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
  select * into p from providers where id = auth.uid();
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

create or replace function public.cancel_emergency(p_request uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  update emergency_requests set status = 'cancelled'
   where id = p_request and status = 'open' and (customer_id = auth.uid() or public.is_admin());
  if not found then raise exception 'Only open requests can be cancelled here. Call support for accepted ones.'; end if;
end $$;

-- ---------------------------------------------------------------- views with contact details
-- Phone numbers are shared only once a booking is confirmed.
create view public.booking_view as
  select r.id, r.provider_id, r.customer_id, r.slot_start, r.status, r.price,
         r.platform_commission, r.provider_payout, r.created_at,
         pr.display_name as provider_name, pr.type as provider_type,
         c.full_name as customer_name, c.locality as customer_locality,
         case when r.status in ('confirmed', 'won') or public.is_admin() then pp.phone end as provider_phone,
         case when r.status in ('confirmed', 'won') or public.is_admin() then c.phone end as customer_phone,
         r.customer_id = auth.uid() as i_am_customer
    from booking_requests r
    join providers pr on pr.id = r.provider_id
    join profiles pp on pp.id = r.provider_id
    join profiles c on c.id = r.customer_id
   where r.customer_id = auth.uid() or r.provider_id = auth.uid() or public.is_admin();

create view public.emergency_view as
  select e.*, pr.display_name as provider_name,
         case when e.status = 'accepted' and (e.customer_id = auth.uid() or public.is_admin()) then pp.phone end as provider_phone,
         c.full_name as customer_name,
         case when e.status = 'accepted' and (e.provider_id = auth.uid() or public.is_admin()) then c.phone end as customer_phone,
         e.customer_id = auth.uid() as i_am_customer,
         case when me.id is not null then public.emergency_price(me.base_fee) end as my_price
    from emergency_requests e
    join profiles c on c.id = e.customer_id
    left join providers pr on pr.id = e.provider_id
    left join profiles pp on pp.id = e.provider_id
    left join providers me on me.id = auth.uid() and me.verified and me.type = e.type
   where e.customer_id = auth.uid() or e.provider_id = auth.uid() or public.is_admin()
      or (e.status = 'open' and me.emergency_available);

revoke all on public.booking_view, public.emergency_view from anon;
grant select on public.booking_view, public.emergency_view to authenticated;

-- Everyone may see how many providers are ready for emergencies right now.
create or replace function public.emergency_ready_counts()
returns table (type public.provider_type, ready int, from_price int)
language sql stable security definer set search_path = public as $$
  select type, count(*)::int, min(public.emergency_price(base_fee))
    from providers where verified and emergency_available group by type
$$;

-- ---------------------------------------------------------------- earnings
drop function public.admin_earnings();
create function public.admin_earnings()
returns table (source text, ref_id uuid, provider_name text, happened_at timestamptz, base_fee int,
               total int, platform_commission int, provider_payout int)
language plpgsql stable security definer set search_path = public as $$
begin
  if not is_admin() then raise exception 'Admins only.'; end if;
  return query
    select 'auction', a.id, pr.display_name, a.closes_at, a.base_fee, a.top_bid,
           a.platform_commission, a.provider_payout
      from auctions a join providers pr on pr.id = a.provider_id where a.status = 'closed'
    union all
    select 'emergency', e.id, pr.display_name, e.accepted_at, pr.base_fee, e.price,
           e.platform_commission, e.provider_payout
      from emergency_requests e join providers pr on pr.id = e.provider_id where e.status = 'accepted'
    union all
    select 'standard', r.id, pr.display_name, r.slot_start, r.price, r.price,
           r.platform_commission, r.provider_payout
      from booking_requests r join providers pr on pr.id = r.provider_id where r.status = 'confirmed'
    order by 4 desc;
end $$;

grant execute on function public.create_emergency(public.provider_type, text, timestamptz, text, int, int, text),
  public.accept_emergency(uuid), public.cancel_emergency(uuid), public.emergency_ready_counts(),
  public.emergency_price(int), public.admin_earnings() to authenticated;
revoke all on function public.close_due_auctions() from public, anon, authenticated;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.emergency_requests, public.booking_requests;
  end if;
end $$;
