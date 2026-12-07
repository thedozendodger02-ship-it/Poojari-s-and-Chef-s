-- Runs after rules_test.sql in the same database (reuses its people and helpers).
-- a = super admin, b = verified poojari (base 5100), 1-5 = families
\set ON_ERROR_STOP 1
\o /dev/null
reset role;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-0000000000ad'),   -- admin (not super)
  ('00000000-0000-0000-0000-00000000000c'),   -- chef
  ('00000000-0000-0000-0000-00000000000d');   -- second poojari, not yet verified
update profiles set role = 'admin' where id = '00000000-0000-0000-0000-0000000000ad';
update profiles set phone = '+919848012345', full_name = 'Lakshmi' where id = '00000000-0000-0000-0000-000000000001';
update profiles set phone = '+919000000001' where id = '00000000-0000-0000-0000-00000000000b';
set role authenticated;

-- provider asks ₹20,000; it is stored as a request, not a price they control
select t.login('00000000-0000-0000-0000-00000000000c');
insert into providers (id, type, display_name, base_fee, expected_fee) values (auth.uid(), 'chef', 'Chef Lakshmi', 20000, 20000);
update providers set photo_path = 'c/photo.jpg', id_proof_path = 'c/id.png' where id = auth.uid();
select set_listing_location(auth.uid(), 14.47, 78.83, 20, false);
select t.expect_error($$update providers set base_fee = 30000 where id = auth.uid()$$, 'Only the super admin can set prices');
update providers set specialities = 'Satvik meals', emergency_available = true, emergency_plate_rate = 300, max_plates = 200
  where id = auth.uid();

-- an admin can verify but not set prices, rates or roles
select t.login('00000000-0000-0000-0000-0000000000ad');
update providers set verified = true where id = '00000000-0000-0000-0000-00000000000c';
select t.expect_error($$update providers set base_fee = 18000 where id = '00000000-0000-0000-0000-00000000000c'$$, 'Only the super admin');
update app_rules set min_raise = 1000;
do $$ begin assert (select min_raise from app_rules) = 250, 'admin cannot edit rules'; end $$;
select t.expect_error($$update profiles set role = 'super_admin' where id = auth.uid()$$, 'Only the super admin');

-- the super admin sets the price, the rates and roles
select t.login('00000000-0000-0000-0000-00000000000a');
update providers set base_fee = 18000 where id = '00000000-0000-0000-0000-00000000000c';
update app_rules set emergency_surcharge_percent = 30, standard_commission_percent = 10;
select t.expect_error($$update app_rules set demand_threshold = 1$$, 'rules_sane');
update profiles set role = 'admin' where id = '00000000-0000-0000-0000-000000000005';
update profiles set role = 'customer' where id = '00000000-0000-0000-0000-000000000005';
select t.expect_error($$update profiles set role = 'customer' where id = auth.uid()$$, 'your own role');
do $$ begin assert (select base_fee from providers where id = '00000000-0000-0000-0000-00000000000c') = 18000; end $$;

-- emergency: only within 48 hours
select t.login('00000000-0000-0000-0000-000000000001');
select t.expect_error($$select create_emergency('chef', 'Grihapravesam lunch', now() + interval '3 days', 'Ravindra Nagar', 60)$$, 'next 48 hours');
reset role;
create temp table em (id uuid);
grant all on em to authenticated;
set role authenticated;
select t.expect_error($$select create_emergency('chef', 'Lunch', now() + interval '20 hours', 'Ravindra Nagar')$$, 'number of guests');
insert into em select create_emergency('chef', 'Grihapravesam lunch', now() + interval '20 hours', 'Ravindra Nagar', 60, 15000);
do $$ begin assert (select ready = 1 and from_price = 300 from emergency_ready_counts() where type = 'chef'), 'ready count and rate per plate'; end $$;

-- the open request is visible to available chefs, not to poojaris
select t.login('00000000-0000-0000-0000-00000000000b');
do $$ begin assert (select count(*) from emergency_view) = 0, 'poojari does not see chef emergency'; end $$;
select t.expect_error($$select accept_emergency((select id from em))$$, 'emergency availability');

-- budget check: ₹300 a plate x 60 = 18000 > 15000
select t.login('00000000-0000-0000-0000-00000000000c');
do $$ begin assert (select my_price from emergency_view) = 18000 and (select customer_phone from emergency_view) is null, 'chef sees price, not phone'; end $$;
select t.expect_error($$select accept_emergency((select id from em))$$, 'above this family''s budget of ₹15,000');

-- second request without a budget: 80 x 300 = 24000, 8% commission on chef emergencies
select t.login('00000000-0000-0000-0000-000000000001');
delete from em;
insert into em select create_emergency('chef', 'Annadanam', now() + interval '6 hours', 'Ravindra Nagar', 80);
select t.login('00000000-0000-0000-0000-00000000000c');
select accept_emergency((select id from em));
do $$ begin
  assert (select price = 24000 and platform_commission = 1920 and provider_payout = 22080
            and customer_phone is null from emergency_view where id = (select id from em)), 'accepted split; chef never sees the number';
end $$;
select t.login('00000000-0000-0000-0000-000000000001');
select t.expect_error($$select accept_emergency((select id from em))$$, 'verified providers');
select t.expect_error($$select cancel_emergency((select id from em))$$, 'Only open requests');
select t.expect_error($$update emergency_requests set price = 1$$, 'permission denied');

-- chefs are booked through cooking requests, not directly
select t.expect_error($$select request_booking('00000000-0000-0000-0000-00000000000c', now() + interval '30 days')$$, 'cooking request');

-- poojari booking: no commission even with a 10% chef rate; families never see the number in the app
create temp table sb (id uuid);
reset role; grant all on sb to authenticated; set role authenticated;
select request_booking('00000000-0000-0000-0000-00000000000b', now() + interval '30 days', 'griha_pravesam');
do $$ begin assert (select provider_phone is null and price = 5100 from booking_view where status = 'pending'
                     and provider_id::text like '%000b'), 'phone hidden while pending'; end $$;
select t.login('00000000-0000-0000-0000-00000000000b');
insert into sb select id from booking_view where status = 'pending' and provider_id = auth.uid() and customer_id::text like '%0001';
select respond_to_request((select id from sb), true);
select t.login('00000000-0000-0000-0000-000000000001');
do $$ begin
  assert (select status = 'confirmed' and platform_commission = 0 and provider_payout = 5100
            and provider_phone is null from booking_view where id = (select id from sb)), 'confirmed, number not shown';
  assert (select count(*) from notifications where kind = 'booking_confirmed') = 2, 'family told';
end $$;

-- earnings by source, for admins only
select t.login('00000000-0000-0000-0000-0000000000ad');
do $$ begin
  assert (select string_agg(source || ':' || c, ',' order by source)
            from (select source, sum(platform_commission) c from admin_earnings() group by source) x)
         = 'emergency:1920,standard:0', 'earnings by source';
  assert (select provider_phone = '+919000000001' from booking_view where id = (select id from sb)), 'admins see the number';
end $$;
select t.login('00000000-0000-0000-0000-00000000000b');
do $$ begin
  assert (select customer_phone = '+919848012345' from booking_view where id = (select id from sb)), 'poojari sees the family''s number';
end $$;
-- a poojari's emergency dakshina is his own
update providers set emergency_dakshina = 6100 where id = auth.uid();
select t.login('00000000-0000-0000-0000-00000000000a');
select t.expect_error($$update providers set emergency_dakshina = 9000 where id = '00000000-0000-0000-0000-00000000000b'$$, 'sets his own');

-- expiry
reset role;
update emergency_requests set needed_at = now() - interval '1 minute', status = 'open' where status = 'open';
select close_due_auctions();
do $$ begin
  assert (select count(*) from emergency_requests where status = 'open') = 0, 'past emergencies expire';
  assert (select count(*) from emergency_requests where status = 'expired') = 1, 'one expired';
end $$;

\echo ALL EMERGENCY AND ADMIN TESTS PASSED

-- photos: a new photo on an approved listing sends it back for review
\o /dev/null
set role authenticated;
select t.login('00000000-0000-0000-0000-00000000000c');
update providers set photo_path = 'x/first.jpg' where id = auth.uid();
do $$ begin assert (select not verified and not emergency_available from providers where id = auth.uid()), 'photo change needs review'; end $$;
select t.login('00000000-0000-0000-0000-0000000000ad');
update providers set verified = true where id = '00000000-0000-0000-0000-00000000000c';
do $$ begin assert (select verified from providers where id = '00000000-0000-0000-0000-00000000000c'), 'admin re-approves'; end $$;
select t.login('00000000-0000-0000-0000-00000000000c');
update providers set specialities = 'Tiffins too' where id = auth.uid();
select t.expect_error($$update providers set specialities = 'Call 98480 12345' where id = auth.uid()$$, 'not allowed here');
select t.expect_error($$update providers set specialities = 'WhatsApp me' where id = auth.uid()$$, 'not allowed here');
do $$ begin assert (select verified from providers where id = auth.uid()), 'text edits keep approval'; end $$;
update providers set pure_satvik = true where id = auth.uid();
do $$ begin assert (select not verified from providers where id = auth.uid()), 'turning on Pure Satvik needs review'; end $$;
-- language
update profiles set language = 'en' where id = auth.uid();
select t.expect_error($$update profiles set language = 'hi' where id = auth.uid()$$, 'check constraint');
reset role;
\echo PHOTO AND LANGUAGE TESTS PASSED
