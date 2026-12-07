-- Run with: supabase/tests/run_local.sh
\set ON_ERROR_STOP 1
\o /dev/null
create schema t;
grant usage on schema t to authenticated, anon;
-- act as a signed-in user, or as the server (null)
create function t.login(u uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', coalesce(u::text, ''), false);
end $$;
create function t.expect_error(stmt text, expected text) returns void language plpgsql as $$
begin
  execute stmt;
  raise exception 'expected error "%" but statement succeeded: %', expected, stmt;
exception when others then
  if sqlerrm not like '%' || expected || '%' then
    raise exception 'expected "%" got "%"', expected, sqlerrm;
  end if;
end $$;
grant execute on all functions in schema t to authenticated, anon;

-- money
do $$ declare s record; begin
  select * into s from commission_split(5100, 8100);
  assert s.platform_commission = 1500 and s.provider_payout = 6600, 'split 5100/8100';
  select * into s from commission_split(1000, 1251);
  assert s.platform_commission = 125 and s.provider_payout = 1126, 'odd rupee to provider';
  select * into s from commission_split(5100, 5100);
  assert s.platform_commission = 0, 'no extra, no commission';
  assert inr(1234567) = '₹12,34,567' and inr(250) = '₹250', 'inr format';
end $$;

-- people (ids end in a digit so they are easy to read)
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000000a'),  -- admin
  ('00000000-0000-0000-0000-00000000000b'),  -- poojari
  ('00000000-0000-0000-0000-000000000001'), ('00000000-0000-0000-0000-000000000002'),
  ('00000000-0000-0000-0000-000000000003'), ('00000000-0000-0000-0000-000000000004'),
  ('00000000-0000-0000-0000-000000000005');
update profiles set role = 'super_admin' where id = '00000000-0000-0000-0000-00000000000a';
update profiles set locality = 'Ravindra Nagar' where id::text like '%0002';

set role authenticated;

-- provider registers; cannot verify themselves
select t.login('00000000-0000-0000-0000-00000000000b');
insert into providers (id, type, display_name, base_fee, verified, rating)
values (auth.uid(), 'poojari', 'Pt. Raghavendra Sharma', 5100, true, 5.0);
update providers set photo_path = 'b/photo.jpg', id_proof_path = 'b/id.png' where id = auth.uid();
select set_listing_location(auth.uid(), 14.4673, 78.8242, 12, false);
do $$ begin
  assert (select not verified and rating is null from providers), 'self-verification blocked';
end $$;
select t.expect_error($$update providers set verified = true$$, 'Only an admin');
select t.expect_error($$update profiles set role = 'admin' where id = auth.uid()$$, 'Only the super admin');

-- unverified provider cannot be booked
select t.login('00000000-0000-0000-0000-000000000001');
select t.expect_error($$select request_booking('00000000-0000-0000-0000-00000000000b', now() + interval '10 days')$$,
                      'not available');
do $$ begin assert (select count(*) from providers) = 0, 'customers do not see unverified providers'; end $$;

-- admin verifies
select t.login('00000000-0000-0000-0000-00000000000a');
update providers set verified = true;

-- three families ask for the same slot: an auction opens on the third
create temp table slot as select date_trunc('hour', now()) + interval '10 days 7 hours' as s;
grant select on slot to authenticated;
select t.login('00000000-0000-0000-0000-000000000001');
do $$ begin assert (select request_booking('00000000-0000-0000-0000-00000000000b', s) ->> 'status' from slot) = 'pending'; end $$;
select t.login('00000000-0000-0000-0000-000000000002');
do $$ begin assert (select request_booking('00000000-0000-0000-0000-00000000000b', s) ->> 'status' from slot) = 'pending'; end $$;
select t.login('00000000-0000-0000-0000-000000000003');
do $$ begin assert (select request_booking('00000000-0000-0000-0000-00000000000b', s) ->> 'status' from slot) = 'in_auction', 'third request opens auction'; end $$;
select t.login('00000000-0000-0000-0000-000000000004');
do $$ begin assert (select request_booking('00000000-0000-0000-0000-00000000000b', s) ->> 'status' from slot) = 'in_auction', 'late request joins'; end $$;
do $$ begin
  assert (select closes_at = (select s from slot) - interval '24 hours' and base_fee = 5100 from auctions), 'closes 24h before slot';
end $$;

-- bidding rules
create temp table au as select id from auctions;
grant select on au to authenticated;
select t.login('00000000-0000-0000-0000-000000000005');
select t.expect_error($$select place_bid((select id from au), 6000)$$, 'Only families who requested');
select t.login('00000000-0000-0000-0000-000000000001');
select t.expect_error($$select place_bid((select id from au), 5000)$$, 'Bid at least ₹5,100');
select place_bid((select id from au), 5100);
select t.expect_error($$select place_bid((select id from au), 6000)$$, 'already the top bidder');
select t.login('00000000-0000-0000-0000-000000000002');
select t.expect_error($$select place_bid((select id from au), 5200)$$, 'Bid at least ₹5,350');
select place_bid((select id from au), 5350);
select t.login('00000000-0000-0000-0000-000000000003');
select t.expect_error($$select place_bid((select id from au), 20000)$$, 'over 3x');

-- nobody can write bids or auctions directly, or read raw bids
select t.expect_error($$select * from bids$$, 'permission denied');
select t.expect_error($$insert into bids (auction_id, bidder_id, amount) select id, auth.uid(), 99999 from au$$, 'permission denied');
select t.expect_error($$update auctions set top_bid = 1$$, 'permission denied');
select t.expect_error($$update booking_requests set status = 'won'$$, 'permission denied');

-- anti-sniping: a bid in the last 5 minutes adds 5 minutes
reset role;
update auctions set closes_at = now() + interval '2 minutes';
set role authenticated;
select t.login('00000000-0000-0000-0000-000000000001');
select place_bid((select id from au), 5600);
do $$ begin assert (select closes_at between now() + interval '6 minutes 50 seconds' and now() + interval '7 minutes' from auctions), 'anti-snipe extension'; end $$;

-- history hides other bidders' identities
do $$ begin
  assert (select array_agg(bidder_label order by amount) from auction_bids)
       = array['You', 'Family in Ravindra Nagar', 'You'], 'bid labels';
end $$;

-- the app's overview of the auction
do $$ begin
  assert (select i_am_top and i_have_bid and i_can_bid and request_count = 4 and top_bid = 5600
            from auction_overview), 'overview for top bidder';
end $$;
select t.login('00000000-0000-0000-0000-000000000005');
do $$ begin
  assert (select not i_am_top and not i_have_bid and not i_can_bid from auction_overview), 'overview for outsider';
end $$;
reset role;
set role anon;
select t.expect_error($$select * from auction_overview$$, 'permission denied');
set role authenticated;

-- closing settles the money: (5600 - 5100) / 2 = 250 each
select t.expect_error($$select close_due_auctions()$$, 'permission denied');
reset role;
update auctions set closes_at = now() - interval '1 second';
do $$ begin assert close_due_auctions() = 1; end $$;
do $$ begin
  assert (select status = 'closed' and platform_commission = 250 and provider_payout = 5350 from auctions), 'settled';
  assert (select count(*) from booking_requests where status = 'won' and customer_id::text like '%0001') = 1, 'winner';
  assert (select count(*) from booking_requests where status = 'lost') = 3, 'losers';
end $$;
set role authenticated;
select t.expect_error($$select place_bid((select id from au), 9000)$$, 'closed');

-- earnings are admin-only
select t.login('00000000-0000-0000-0000-000000000001');
select t.expect_error($$select * from admin_earnings()$$, 'Admins only');
select t.login('00000000-0000-0000-0000-00000000000a');
do $$ begin assert (select platform_commission from admin_earnings() where source = 'auction') = 250; end $$;

-- normal booking: provider confirms, customer cancels; nobody else can
select t.login('00000000-0000-0000-0000-000000000005');
create temp table r2 as select (request_booking('00000000-0000-0000-0000-00000000000b', now() + interval '20 days')) as res;
select t.login('00000000-0000-0000-0000-000000000001');
select t.expect_error($$select respond_to_request((select id from booking_requests limit 1), true)$$, 'not found');
reset role;
create temp table rq as select id from booking_requests where customer_id::text like '%0005';
grant select on rq to authenticated;
set role authenticated;
select t.login('00000000-0000-0000-0000-00000000000b');
select respond_to_request((select id from rq), true);
select t.login('00000000-0000-0000-0000-000000000005');
select cancel_request((select id from rq));
reset role;
do $$ begin assert (select status from booking_requests where id = (select id from rq)) = 'cancelled'; end $$;

\echo ALL DATABASE TESTS PASSED
