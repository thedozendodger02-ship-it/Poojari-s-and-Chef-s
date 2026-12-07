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

do $$ begin
  assert inr(1234567) = '₹12,34,567' and inr(250) = '₹250', 'inr format';
end $$;

-- people (ids end in a digit so they are easy to read)
insert into auth.users (id) values
  ('00000000-0000-0000-0000-00000000000a'),  -- super admin
  ('00000000-0000-0000-0000-00000000000b'),  -- poojari
  ('00000000-0000-0000-0000-000000000001'), ('00000000-0000-0000-0000-000000000002'),
  ('00000000-0000-0000-0000-000000000003'), ('00000000-0000-0000-0000-000000000004'),
  ('00000000-0000-0000-0000-000000000005');
update profiles set role = 'super_admin' where id = '00000000-0000-0000-0000-00000000000a';
update profiles set locality = 'Ravindra Nagar' where id::text like '%0002';
-- a time 10 days ahead, and a day the admin marks as muhurtham
create temp table slot as select date_trunc('hour', now()) + interval '10 days 7 hours' as s;
grant select on slot to authenticated;
set role authenticated;

-- provider registers; cannot verify themselves
select t.login('00000000-0000-0000-0000-00000000000b');
insert into providers (id, type, display_name, base_fee, verified, rating)
values (auth.uid(), 'poojari', 'Pt. Raghavendra Sharma', 5100, true, 5.0);
update providers set photo_path = 'b/photo.jpg', id_proof_path = 'b/id.png', experience_years = 25 where id = auth.uid();
select set_listing_location(auth.uid(), 14.4673, 78.8242, 12, false);
do $$ begin
  assert (select not verified and rating is null from providers), 'self-verification blocked';
end $$;
-- no pooja yet: cannot be approved
select t.expect_error($$update providers set verified = true$$, 'at least one pooja');
-- the poojari sets his own dakshina per pooja (muhurtham-day dakshina optional)
insert into pooja_dakshina (provider_id, pooja_type, dakshina, muhurtham_dakshina) values
  (auth.uid(), 'griha_pravesam', 5100, 7100),
  (auth.uid(), 'satyanarayana_vratham', 3100, null);
select t.expect_error($$insert into pooja_dakshina values (auth.uid(), 'vivaham', 9000, 8000)$$, 'check constraint');
-- ... and his own muhurtham days
insert into provider_muhurtham_days select auth.uid(), ist_day(s) from slot;
do $$ begin assert (select base_fee from providers) = 3100, 'list shows the lowest dakshina'; end $$;
select t.expect_error($$update providers set verified = true$$, 'Only an admin');
select t.expect_error($$update providers set review_count = 50$$, 'Only an admin');
select t.expect_error($$update profiles set role = 'admin' where id = auth.uid()$$, 'Only the super admin');


-- unverified provider cannot be booked
select t.login('00000000-0000-0000-0000-000000000001');
select t.expect_error($$select request_booking('00000000-0000-0000-0000-00000000000b', now() + interval '10 days', 'griha_pravesam')$$,
                      'not available');
do $$ begin assert (select count(*) from providers) = 0, 'customers do not see unverified providers'; end $$;
select t.expect_error($$insert into pooja_dakshina values ('00000000-0000-0000-0000-00000000000b', 'vivaham', 1, null)$$, 'row-level security');
select t.expect_error($$insert into muhurtham_days values (current_date)$$, 'row-level security');

-- admins approve, but never touch a poojari's dakshina or muhurtham days
select t.login('00000000-0000-0000-0000-00000000000a');
update providers set verified = true;
select t.expect_error($$update providers set base_fee = 9999$$, 'sets his own dakshina');
update pooja_dakshina set dakshina = 1;
delete from provider_muhurtham_days;
do $$ begin
  assert (select min(dakshina) from pooja_dakshina) = 3100, 'admin cannot change dakshina';
  assert (select count(*) from provider_muhurtham_days) = 1, 'admin cannot change muhurtham days';
end $$;

-- booking: one clear price; muhurtham dakshina on muhurtham days
select t.login('00000000-0000-0000-0000-000000000001');
select t.expect_error($$select request_booking('00000000-0000-0000-0000-00000000000b', (select s from slot))$$, 'Choose the pooja');
select t.expect_error($$select request_booking('00000000-0000-0000-0000-00000000000b', (select s from slot), 'vivaham')$$,
                      'does not perform');
do $$ begin
  assert (select (request_booking('00000000-0000-0000-0000-00000000000b', s, 'griha_pravesam') ->> 'price')::int from slot) = 7100,
    'muhurtham dakshina';
end $$;

-- first come, first booked: nobody else within 3 hours
select t.login('00000000-0000-0000-0000-000000000002');
select t.expect_error($$select request_booking('00000000-0000-0000-0000-00000000000b', (select s + interval '1 hour' from slot), 'griha_pravesam')$$,
                      'already booked');
do $$ begin
  assert (select (request_booking('00000000-0000-0000-0000-00000000000b', s + interval '4 hours', 'satyanarayana_vratham') ->> 'price')::int
            from slot) = 3100, 'no muhurtham dakshina set: normal dakshina';
end $$;

-- the poojari marks a day unavailable
select t.login('00000000-0000-0000-0000-00000000000b');
insert into provider_unavailable select auth.uid(), ist_day(s + interval '2 days') from slot;
select t.login('00000000-0000-0000-0000-000000000003');
select t.expect_error($$select request_booking('00000000-0000-0000-0000-00000000000b', (select s + interval '2 days' from slot), 'griha_pravesam')$$,
                      'not available on this date');
do $$ begin
  assert (select (request_booking('00000000-0000-0000-0000-00000000000b', s + interval '5 days', 'griha_pravesam') ->> 'price')::int
            from slot) = 5100, 'ordinary day';
  assert (select count(*) from taken_times('00000000-0000-0000-0000-00000000000b')) = 2, 'others'' times are shown as taken';
end $$;

-- nobody writes bookings, quotes or bids directly; bidding is switched off
select t.expect_error($$update booking_requests set status = 'confirmed'$$, 'permission denied');
select t.expect_error($$insert into chef_quotes (request_id, provider_id, per_plate, total) values (gen_random_uuid(), gen_random_uuid(), 1, 1)$$,
                      'permission denied');
select t.expect_error($$select place_bid(gen_random_uuid(), 5000)$$, 'permission denied');

-- the poojari confirms; no commission on dakshina
reset role;
create temp table rq as select id, customer_id from booking_requests;
grant select on rq to authenticated;
set role authenticated;
select t.login('00000000-0000-0000-0000-00000000000b');
select respond_to_request((select id from rq where customer_id::text like '%0001'), true);
do $$ begin
  assert (select status = 'confirmed' and price = 7100 and platform_commission = 0 and provider_payout = 7100
            from booking_view where customer_id::text like '%0001'), 'confirmed at full dakshina';
end $$;

-- extra dakshina: only on a confirmed booking, private to that booking
select t.login('00000000-0000-0000-0000-000000000002');
select t.expect_error($$select give_extra_dakshina((select id from rq where customer_id::text like '%0002'), 500)$$, 'confirmed poojari booking');
select t.login('00000000-0000-0000-0000-000000000001');
select give_extra_dakshina((select id from rq where customer_id::text like '%0001'), 1116);
select t.login('00000000-0000-0000-0000-000000000003');
do $$ begin assert (select count(*) from booking_view where extra_dakshina > 0) = 0, 'other families never see it'; end $$;
select t.login('00000000-0000-0000-0000-00000000000b');
do $$ begin
  assert (select extra_dakshina from booking_view where customer_id::text like '%0001') = 1116, 'the poojari sees it';
  assert (select count(*) from notifications where kind = 'extra_dakshina') = 1, 'poojari told';
  assert (select count(*) from notifications where kind = 'booking_new') = 3, 'poojari told of each request';
end $$;

-- reviews: own confirmed booking, after the function
select t.login('00000000-0000-0000-0000-000000000001');
select t.expect_error($$select add_review((select id from rq where customer_id::text like '%0001'), 5, 'Very good')$$, 'after the function');
reset role;
update booking_requests set slot_start = now() - interval '1 day' where customer_id::text like '%0001';
set role authenticated;
select add_review((select id from rq where customer_id::text like '%0001'), 5, 'Explained every step');
select t.login('00000000-0000-0000-0000-000000000003');
select t.expect_error($$select add_review((select id from rq where customer_id::text like '%0001'), 1)$$, 'only your own');
do $$ begin
  assert (select rating = 5.0 and review_count = 1 from providers), 'rating updated';
  assert (select stars from reviews) = 5, 'reviews are public';
end $$;
select t.expect_error($$select customer_id from reviews$$, 'permission denied');

-- finished bookings count towards "functions done"
reset role;
select close_due_auctions();
do $$ begin assert (select completed_bookings from providers) = 1, 'completed count'; end $$;
set role authenticated;

-- earnings are admin-only
select t.login('00000000-0000-0000-0000-000000000001');
select t.expect_error($$select * from admin_earnings()$$, 'Admins only');
select t.expect_error($$select respond_to_request((select id from rq where customer_id::text like '%0002'), true)$$, 'not found');

-- a family cancels their own request; the time is free again
select t.login('00000000-0000-0000-0000-000000000003');
select cancel_request((select id from rq where customer_id::text like '%0003'));
reset role;
do $$ begin assert (select status from booking_requests where customer_id::text like '%0003') = 'cancelled'; end $$;

\echo ALL DATABASE TESTS PASSED
