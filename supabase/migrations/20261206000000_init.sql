-- Shubhakaryam: poojari and chef bookings with auctions for high-demand slots.
--
-- Money rule: the provider always gets their base fee; anything bid above it
-- is split, platform_share (50%) to the platform, the rest to the provider.
-- All bidding rules are enforced here, not only in the app.

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------- types
create type public.provider_type as enum ('poojari', 'chef');
create type public.user_role as enum ('customer', 'provider', 'admin');

-- ---------------------------------------------------------------- rules
create table public.app_rules (
  id boolean primary key default true check (id),
  demand_threshold int not null default 3,           -- requests that open an auction
  min_raise int not null default 250,                -- rupees above current top bid
  max_multiple int not null default 3,               -- bids above this x current = typo
  anti_snipe_window interval not null default '5 minutes',
  anti_snipe_extension interval not null default '5 minutes',
  close_before_slot interval not null default '24 hours',
  hold_deposit_percent int not null default 20,
  platform_share numeric not null default 0.5 check (platform_share between 0 and 1)
);
insert into public.app_rules default values;

-- ---------------------------------------------------------------- tables
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text,
  locality text,               -- rivals see "Family in <locality>", never the name
  role public.user_role not null default 'customer',
  created_at timestamptz not null default now()
);

create table public.providers (
  id uuid primary key references public.profiles(id) on delete cascade,
  type public.provider_type not null,
  display_name text not null check (length(trim(display_name)) > 0),
  specialities text not null default '',
  languages text not null default '',
  city text not null default 'Kadapa',
  base_fee int not null check (base_fee > 0),
  available_days text[] not null default '{}',
  id_proof_path text,
  rating numeric(2,1),
  completed_bookings int not null default 0,
  verified boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.booking_requests (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references public.providers(id) on delete cascade,
  customer_id uuid not null references public.profiles(id) on delete cascade,
  slot_start timestamptz not null,
  status text not null default 'pending'
    check (status in ('pending', 'confirmed', 'declined', 'in_auction', 'won', 'lost', 'cancelled')),
  created_at timestamptz not null default now(),
  unique (provider_id, slot_start, customer_id)
);
create index on public.booking_requests (provider_id, slot_start, status);

create table public.auctions (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references public.providers(id) on delete cascade,
  slot_start timestamptz not null,
  base_fee int not null,                 -- copied when the auction opens
  closes_at timestamptz not null,
  status text not null default 'open' check (status in ('open', 'closed', 'no_bids')),
  top_bid int,
  top_bidder_id uuid references public.profiles(id),
  bid_count int not null default 0,
  platform_commission int,               -- set when closed
  provider_payout int,
  created_at timestamptz not null default now(),
  unique (provider_id, slot_start)
);

create table public.bids (
  id uuid primary key default gen_random_uuid(),
  auction_id uuid not null references public.auctions(id) on delete cascade,
  bidder_id uuid not null references public.profiles(id) on delete cascade,
  amount int not null check (amount > 0),
  created_at timestamptz not null default now()
);
create index on public.bids (auction_id, amount desc);

-- ---------------------------------------------------------------- helpers
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from profiles where id = auth.uid() and role = 'admin');
$$;

-- True for app users (signed in or not); false for the dashboard / service key.
create or replace function public.is_app_user() returns boolean
language sql stable as $$ select current_user in ('anon', 'authenticated') $$;

create or replace function public.inr(amount int) returns text
language sql immutable as $$ select '₹' || to_char(amount, 'FM99,99,99,99,999') $$;

-- Pure money split, also used by tests and the earnings view.
create or replace function public.commission_split(base_fee int, winning_bid int, share numeric default 0.5,
  out platform_commission int, out provider_payout int)
language sql immutable as $$
  select floor((winning_bid - base_fee) * share)::int,
         winning_bid - floor((winning_bid - base_fee) * share)::int
$$;

-- New sign-ups get a profile row.
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into profiles (id, phone) values (new.id, new.phone) on conflict do nothing;
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- Only admins may change role, verification, ratings or booking counts.
create or replace function public.guard_profile() returns trigger
language plpgsql as $$
begin
  if new.role is distinct from old.role and public.is_app_user() and not public.is_admin() then
    raise exception 'Only an admin can change roles.';
  end if;
  return new;
end $$;
create trigger guard_profile before update on public.profiles
  for each row execute function public.guard_profile();

create or replace function public.guard_provider() returns trigger
language plpgsql as $$
begin
  if public.is_admin() or not public.is_app_user() then return new; end if;
  if tg_op = 'INSERT' then
    new.verified := false; new.rating := null; new.completed_bookings := 0;
  elsif new.verified is distinct from old.verified
     or new.rating is distinct from old.rating
     or new.completed_bookings is distinct from old.completed_bookings then
    raise exception 'Only an admin can change verification or ratings.';
  end if;
  return new;
end $$;
create trigger guard_provider before insert or update on public.providers
  for each row execute function public.guard_provider();

-- ---------------------------------------------------------------- booking
-- A family asks for a provider at a time. When enough families ask for the
-- same slot (and there is time), the slot becomes an auction.
create or replace function public.request_booking(p_provider uuid, p_slot timestamptz)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  r app_rules;
  uid uuid := auth.uid();
  a auctions;
  n int;
begin
  if uid is null then raise exception 'Sign in to book.'; end if;
  select * into r from app_rules;
  if not exists (select 1 from providers where id = p_provider and verified) then
    raise exception 'This provider is not available.';
  end if;
  if p_slot <= now() then raise exception 'Pick a future date and time.'; end if;

  -- Serialise requests for one provider so two families cannot both open an auction.
  perform pg_advisory_xact_lock(hashtext(p_provider::text));

  insert into booking_requests (provider_id, customer_id, slot_start)
  values (p_provider, uid, p_slot)
  on conflict (provider_id, slot_start, customer_id) do nothing;

  select * into a from auctions
   where provider_id = p_provider and slot_start = p_slot and status = 'open';
  if found then
    update booking_requests set status = 'in_auction'
     where provider_id = p_provider and slot_start = p_slot and customer_id = uid
       and status = 'pending';
    return jsonb_build_object('status', 'in_auction', 'auction_id', a.id);
  end if;

  select count(*) into n from booking_requests
   where provider_id = p_provider and slot_start = p_slot and status = 'pending';

  if n >= r.demand_threshold and p_slot - r.close_before_slot > now() then
    insert into auctions (provider_id, slot_start, base_fee, closes_at)
    select p_provider, p_slot, base_fee, p_slot - r.close_before_slot
      from providers where id = p_provider
    returning * into a;
    update booking_requests set status = 'in_auction'
     where provider_id = p_provider and slot_start = p_slot and status = 'pending';
    return jsonb_build_object('status', 'in_auction', 'auction_id', a.id);
  end if;

  return jsonb_build_object('status', 'pending', 'requests', n);
end $$;

-- Provider accepts or declines a normal (non-auction) request.
create or replace function public.respond_to_request(p_request uuid, p_accept boolean)
returns void language plpgsql security definer set search_path = public as $$
begin
  update booking_requests set status = case when p_accept then 'confirmed' else 'declined' end
   where id = p_request and provider_id = auth.uid() and status = 'pending';
  if not found then raise exception 'Request not found or already answered.'; end if;
end $$;

-- Customer cancels their own request (not once they have bid in an auction).
create or replace function public.cancel_request(p_request uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  update booking_requests set status = 'cancelled'
   where id = p_request and customer_id = auth.uid() and status in ('pending', 'confirmed');
  if not found then raise exception 'This booking cannot be cancelled here.'; end if;
end $$;

-- ---------------------------------------------------------------- bidding
create or replace function public.place_bid(p_auction uuid, p_amount int)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  r app_rules;
  uid uuid := auth.uid();
  a auctions;
  min_bid int;
  new_close timestamptz;
begin
  if uid is null then raise exception 'Sign in to bid.'; end if;
  select * into r from app_rules;
  select * into a from auctions where id = p_auction for update;   -- one bid at a time
  if not found then raise exception 'Auction not found.'; end if;
  if a.status <> 'open' or now() >= a.closes_at then
    raise exception 'Bidding for this slot has closed.';
  end if;
  if not exists (select 1 from booking_requests
                  where provider_id = a.provider_id and slot_start = a.slot_start
                    and customer_id = uid and status = 'in_auction') then
    raise exception 'Only families who requested this slot can bid.';
  end if;
  if a.top_bidder_id = uid then raise exception 'You are already the top bidder.'; end if;

  min_bid := coalesce(a.top_bid + r.min_raise, a.base_fee);
  if p_amount is null or p_amount < min_bid then
    raise exception 'Bid at least %.', inr(min_bid);
  end if;
  if p_amount > coalesce(a.top_bid, a.base_fee) * r.max_multiple then
    raise exception 'That is over %x the current bid. Check the amount.', r.max_multiple;
  end if;

  insert into bids (auction_id, bidder_id, amount) values (a.id, uid, p_amount);

  -- Late bid: extend, but never past 1 hour before the slot.
  new_close := case when a.closes_at - now() < r.anti_snipe_window
                    then least(a.closes_at + r.anti_snipe_extension, a.slot_start - interval '1 hour')
                    else a.closes_at end;
  update auctions set top_bid = p_amount, top_bidder_id = uid,
         bid_count = bid_count + 1, closes_at = greatest(new_close, a.closes_at)
   where id = a.id;

  return jsonb_build_object('auction_id', a.id, 'top_bid', p_amount, 'closes_at', greatest(new_close, a.closes_at));
end $$;

-- Run every minute (pg_cron below). Settles finished auctions.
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
      -- Nobody bid: the provider confirms one of the requests normally.
      update booking_requests set status = 'pending'
       where provider_id = a.provider_id and slot_start = a.slot_start and status = 'in_auction';
    else
      select * into s from commission_split(a.base_fee, a.top_bid, r.platform_share);
      update auctions set status = 'closed', platform_commission = s.platform_commission,
             provider_payout = s.provider_payout where id = a.id;
      update booking_requests
         set status = case when customer_id = a.top_bidder_id then 'won' else 'lost' end
       where provider_id = a.provider_id and slot_start = a.slot_start and status = 'in_auction';
    end if;
    n := n + 1;
  end loop;
  return n;
end $$;

-- ---------------------------------------------------------------- views
-- Bid history without revealing who the other bidders are.
create view public.auction_bids as
  select b.id, b.auction_id, b.amount, b.created_at,
         b.bidder_id = auth.uid() as is_mine,
         case when b.bidder_id = auth.uid() then 'You'
              else 'Family in ' || coalesce(nullif(p.locality, ''), 'Kadapa') end as bidder_label
    from bids b join profiles p on p.id = b.bidder_id;

-- Open auctions as the app shows them.
create view public.auction_overview as
  select a.id, a.provider_id, a.slot_start, a.base_fee, a.closes_at, a.status, a.top_bid, a.bid_count,
         a.top_bidder_id = auth.uid() as i_am_top,
         exists (select 1 from bids b where b.auction_id = a.id and b.bidder_id = auth.uid()) as i_have_bid,
         exists (select 1 from booking_requests r where r.provider_id = a.provider_id
                   and r.slot_start = a.slot_start and r.customer_id = auth.uid()
                   and r.status = 'in_auction') as i_can_bid,
         (select count(*) from booking_requests r where r.provider_id = a.provider_id
            and r.slot_start = a.slot_start and r.status in ('in_auction', 'won', 'lost'))::int as request_count
    from auctions a;

create or replace function public.admin_earnings()
returns table (auction_id uuid, provider_name text, slot_start timestamptz, base_fee int,
               winning_bid int, extra int, platform_commission int, provider_payout int)
language plpgsql stable security definer set search_path = public as $$
begin
  if not is_admin() then raise exception 'Admins only.'; end if;
  return query
    select a.id, pr.display_name, a.slot_start, a.base_fee, a.top_bid,
           a.top_bid - a.base_fee, a.platform_commission, a.provider_payout
      from auctions a join providers pr on pr.id = a.provider_id
     where a.status = 'closed' order by a.closes_at desc;
end $$;

-- ---------------------------------------------------------------- security
alter table public.app_rules enable row level security;
alter table public.profiles enable row level security;
alter table public.providers enable row level security;
alter table public.booking_requests enable row level security;
alter table public.auctions enable row level security;
alter table public.bids enable row level security;   -- no policies: read via auction_bids

create policy "rules readable" on public.app_rules for select using (true);

create policy "own profile" on public.profiles for select using (id = auth.uid() or public.is_admin());
create policy "edit own profile" on public.profiles for update using (id = auth.uid() or public.is_admin());

create policy "verified providers are public" on public.providers for select
  using (verified or id = auth.uid() or public.is_admin());
create policy "register self" on public.providers for insert with check (id = auth.uid());
create policy "edit own listing" on public.providers for update using (id = auth.uid() or public.is_admin());

create policy "see own requests" on public.booking_requests for select
  using (customer_id = auth.uid() or provider_id = auth.uid() or public.is_admin());
create policy "auctions are public" on public.auctions for select to authenticated using (true);

revoke all on public.bids from anon, authenticated;
revoke insert, update, delete on public.auctions from anon, authenticated;
revoke insert, update, delete on public.booking_requests from anon, authenticated;
revoke all on function public.close_due_auctions() from public, anon, authenticated;
revoke all on public.auction_bids, public.auction_overview from anon;
grant select on public.auction_bids, public.auction_overview to authenticated;
grant execute on function public.request_booking(uuid, timestamptz), public.place_bid(uuid, int),
  public.respond_to_request(uuid, boolean), public.cancel_request(uuid),
  public.admin_earnings() to authenticated;

-- ---------------------------------------------------------------- platform
-- Live updates for the bidding screen, scheduler and ID-proof storage.
-- Guarded so the file also runs on plain Postgres for tests.
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.auctions;
  end if;
  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    create extension if not exists pg_cron;
    perform cron.schedule('close-due-auctions', '* * * * *', 'select public.close_due_auctions()');
  end if;
  if exists (select 1 from information_schema.schemata where schema_name = 'storage') then
    insert into storage.buckets (id, name, public) values ('id-proofs', 'id-proofs', false)
      on conflict do nothing;
    execute $p$create policy "upload own id proof" on storage.objects for insert to authenticated
      with check (bucket_id = 'id-proofs' and (storage.foldername(name))[1] = auth.uid()::text)$p$;
    execute $p$create policy "read own id proof" on storage.objects for select to authenticated
      using (bucket_id = 'id-proofs' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()))$p$;
  end if;
end $$;
