-- Runs after referral_test.sql (reuses its people and helpers).
-- The chef flow: a family picks 8 Pure Satvik items for 300 plates and asks
-- 2 chefs. Only those 2 see it; each sees only their own quote; the family
-- picks one; the booking is confirmed and both chefs are told.
-- 1 = family, a = super admin, ad = admin, e1..e4 = chefs.
\set ON_ERROR_STOP 1
\o /dev/null
reset role;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-0000000000e1'), ('00000000-0000-0000-0000-0000000000e2'),
  ('00000000-0000-0000-0000-0000000000e3'), ('00000000-0000-0000-0000-0000000000e4');
create temp table ev as select date_trunc('hour', now()) + interval '12 days 11 hours' as at;
create temp table items8 as
  select i.id from menu_items i join menu_categories c on c.id = i.category_id
   where i.diet = 'satvik' order by c.sort, i.sort limit 8;
create temp table nv as select id from menu_items where diet = 'nonveg' limit 1;
create temp table req (id uuid);
create temp table q (chef text, id uuid);
grant all on ev, items8, nv, req, q to authenticated;
set role authenticated;

-- four chefs register: e3 takes at most 200 plates, e4 does not cook Pure Satvik
do $$
declare
  u text;
begin
  foreach u in array array['e1', 'e2', 'e3', 'e4'] loop
    perform t.login(('00000000-0000-0000-0000-0000000000' || u)::uuid);
    insert into providers (id, type, display_name, base_fee, max_plates, pure_satvik, experience_years)
    values (auth.uid(), 'chef', 'Chef ' || u, 300, case u when 'e3' then 200 else 500 end, u <> 'e4', 12);
    update providers set photo_path = u || '/p.jpg', id_proof_path = u || '/id.png' where id = auth.uid();
    perform set_listing_location(auth.uid(), 14.47, 78.82, 10, false);
    -- each ticks the items they cook
    insert into chef_menu select auth.uid(), id from items8;
  end loop;
end $$;
select t.expect_error($$insert into chef_menu select '00000000-0000-0000-0000-0000000000e1', id from nv$$, 'row-level security');
select t.login('00000000-0000-0000-0000-0000000000ad');
update providers set verified = true where id::text similar to '%00e[1-4]';

-- the menu catalogue: admins edit it, families cannot
select t.login('00000000-0000-0000-0000-000000000001');
select t.expect_error($$insert into menu_items (category_id, name_en, diet) select id, 'Fake', 'veg' from menu_categories limit 1$$,
                      'row-level security');
select t.login('00000000-0000-0000-0000-0000000000ad');
insert into menu_items (category_id, name_en, name_te, diet) select id, 'Pesarattu', 'పెసరట్టు', 'satvik' from menu_categories limit 1;
do $$ begin assert (select count(*) from menu_items where name_en = 'Pesarattu') = 1, 'admin adds an item'; end $$;
select t.login('00000000-0000-0000-0000-00000000000a');
update app_rules set min_plate_satvik = 150, standard_commission_percent = 5;

-- step 4: only chefs who cook Pure Satvik, take 300 plates and are free that day
select t.login('00000000-0000-0000-0000-000000000001');
do $$ begin
  assert (select array_agg(right(provider_id::text, 2) order by provider_id)
            from matching_chefs('satvik', 300, (select at from ev), (select array_agg(id) from items8))) = array['e1', 'e2'],
    'e3 is too small, e4 is not satvik';
  assert (select bool_and(matched = 8 and total = 8)
            from matching_chefs('satvik', 300, (select at from ev), (select array_agg(id) from items8))), 'all 8 items';
end $$;
select t.expect_error($$select create_chef_request('satvik', 300, 'Griha Pravesam', (select at from ev), 'Ravindra Nagar', '',
  true, true, 24, (select array_agg(id) from nv), '{}', array['00000000-0000-0000-0000-0000000000e1']::uuid[])$$, 'do not suit');
select t.expect_error($$select create_chef_request('satvik', 300, 'Griha Pravesam', (select at from ev), 'Ravindra Nagar', '',
  true, true, 24, (select array_agg(id) from items8), '{}', array['00000000-0000-0000-0000-0000000000e4']::uuid[])$$, 'not available');
select t.expect_error($$select create_chef_request('satvik', 300, 'Griha Pravesam', now() + interval '20 hours', 'Ravindra Nagar', '',
  true, true, 24, (select array_agg(id) from items8), '{}', array['00000000-0000-0000-0000-0000000000e1']::uuid[])$$, 'before the function');
insert into req select create_chef_request('satvik', 300, 'Griha Pravesam', (select at from ev), 'Ravindra Nagar',
  'Lunch after the pooja', true, true, 24, (select array_agg(id) from items8), array['Pesarattu Upma'],
  array['00000000-0000-0000-0000-0000000000e1', '00000000-0000-0000-0000-0000000000e2']::uuid[]);

-- only the two chosen chefs get it
reset role;
do $$ begin
  assert (select array_agg(right(user_id::text, 2) order by user_id) from notifications where kind = 'chef_request_new')
         = array['e1', 'e2'], 'only the 2 chefs are told';
  assert (select count(*) from chef_request_items where request_id = (select id from req)) = 9, '8 items + 1 custom';
  assert (select madi and naivedyam_first from chef_requests), 'satvik extras kept';
end $$;
set role authenticated;
select t.login('00000000-0000-0000-0000-0000000000e3');
do $$ begin
  assert (select count(*) from chef_request_view) = 0 and (select count(*) from chef_requests) = 0
         and (select count(*) from chef_request_items) = 0, 'a chef who was not asked sees nothing';
end $$;
select t.expect_error($$select submit_quote((select id from req), 200, true, true, true, true, true)$$, 'not asked');

-- step 5: both quote; the minimum per plate is enforced
select t.login('00000000-0000-0000-0000-0000000000e1');
do $$ begin
  assert (select plates = 300 and my_invite_status = 'invited' and invited_count is null and customer_name is not null
            from chef_request_view), 'the chef sees the request, not how many others were asked';
  assert (select count(*) from chef_request_items) = 9, 'full menu';
end $$;
select t.expect_error($$select submit_quote((select id from req), 120, true, true, true, true, true)$$, 'minimum is ₹150 per plate');
-- no phone numbers between chefs and families
select t.expect_error($$select submit_quote((select id from req), 180, true, true, true, true, true, 'Call me on 98480 12345')$$, 'not allowed here');
insert into q select 'e1', submit_quote((select id from req), 180, true, true, false, true, true, 'Brahmin cooks, madi');
select t.login('00000000-0000-0000-0000-0000000000e2');
insert into q select 'e2', submit_quote((select id from req), 200, true, true, true, true, true);

-- sealed: each chef sees only their own quote
do $$ begin
  assert (select count(*) from chef_quotes) = 1 and (select per_plate from chef_quotes) = 200, 'e2 sees only own quote';
  assert (select count(*) from chef_request_invites) = 1, 'e2 does not see who else was asked';
end $$;
select t.login('00000000-0000-0000-0000-0000000000e1');
do $$ begin
  assert (select count(*) from chef_quotes) = 1 and (select per_plate = 180 and total = 54000 from chef_quotes), 'e1 sees only own quote';
end $$;

-- the family sees both, and was told of each
select t.login('00000000-0000-0000-0000-000000000001');
do $$ begin
  assert (select string_agg(per_plate || '=' || total, ',' order by per_plate) from chef_quotes) = '180=54000,200=60000', 'family sees all';
  assert (select count(*) from notifications where kind = 'quote_received') = 2, 'family told of 2 quotes';
  assert (select invited_count from chef_request_view) = 2, 'family sees how many were asked';
end $$;

-- deadline: extend once; afterwards no new quotes
select extend_quote_deadline((select id from req));
select t.expect_error($$select extend_quote_deadline((select id from req))$$, 'only once');
reset role;
update chef_requests set quote_deadline = now() - interval '1 minute';
set role authenticated;
select t.login('00000000-0000-0000-0000-0000000000e1');
select t.expect_error($$select submit_quote((select id from req), 170, true, true, true, true, true)$$, 'deadline has passed');

-- step 6: the family picks e2; the booking is confirmed
select t.login('00000000-0000-0000-0000-000000000003');
select t.expect_error($$select select_quote((select id from q where chef = 'e2'))$$, 'Quote not found');
select t.login('00000000-0000-0000-0000-000000000001');
select select_quote((select id from q where chef = 'e2'));
do $$ begin
  assert (select status = 'booked' from chef_request_view), 'request closed';
  -- 5%: the price of 15 plates out of 300
  assert (select status = 'confirmed' and price = 60000 and platform_commission = 3000 and provider_payout = 57000
            and provider_phone is null from booking_view where chef_request_id = (select id from req)),
    'booking confirmed (5% commission), no chef number';
end $$;
select t.expect_error($$select select_quote((select id from q where chef = 'e1'))$$, 'closed');

-- both chefs get the right message
reset role;
do $$ begin
  assert (select right(user_id::text, 2) from notifications where kind = 'chef_selected') = 'e2', 'e2: you are booked';
  assert (select right(user_id::text, 2) from notifications where kind = 'chef_not_selected') = 'e1', 'e1: not selected';
  assert (select string_agg(right(provider_id::text, 2) || ':' || status, ',' order by provider_id) from chef_request_invites)
         = 'e1:not_selected,e2:selected', 'invite status';
end $$;
set role authenticated;
select t.login('00000000-0000-0000-0000-0000000000e2');
do $$ begin
  assert (select customer_phone is null from booking_view where chef_request_id = (select id from req)), 'chef never gets the family''s number';
end $$;

-- e2 is now busy that day
select t.login('00000000-0000-0000-0000-000000000001');
do $$ begin
  assert (select array_agg(right(provider_id::text, 2))
            from matching_chefs('satvik', 300, (select at from ev), (select array_agg(id) from items8))) = array['e1'], 'e2 is booked that day';
end $$;

select t.expect_error($$select create_chef_request('veg', 100, 'Birthday', (select at + interval '3 days' from ev), 'Ravindra Nagar',
  'my number is 9848012345', false, false, 48, (select array_agg(id) from items8), '{}',
  array['00000000-0000-0000-0000-0000000000e4']::uuid[])$$, 'not allowed here');
select t.expect_error($$select create_chef_request('veg', 100, 'Birthday', (select at + interval '3 days' from ev), 'Ravindra Nagar',
  '', false, false, 48, (select array_agg(id) from items8), array['mail me at a@b.com'],
  array['00000000-0000-0000-0000-0000000000e4']::uuid[])$$, 'not allowed here');
-- cancelling an open request tells the chefs
insert into req select create_chef_request('veg', 100, 'Birthday', (select at + interval '3 days' from ev), 'Ravindra Nagar', '',
  true, false, 48, (select array_agg(id) from items8), '{}', array['00000000-0000-0000-0000-0000000000e4']::uuid[]);
do $$ begin assert (select not madi from chef_requests where function_type = 'Birthday'), 'madi only for satvik'; end $$;
select t.login('00000000-0000-0000-0000-0000000000e4');
select decline_chef_request((select id from chef_request_view where function_type = 'Birthday'));
select t.login('00000000-0000-0000-0000-000000000001');
select cancel_chef_request((select id from chef_request_view where function_type = 'Birthday'));
select t.expect_error($$select cancel_chef_request((select id from chef_request_view where function_type = 'Birthday'))$$, 'closed');

-- chef bookings appear in earnings
select t.login('00000000-0000-0000-0000-0000000000ad');
do $$ begin assert (select sum(platform_commission) from admin_earnings() where source = 'chef') = 3000, 'chef earnings'; end $$;
reset role;
\echo CHEF REQUEST AND QUOTE TESTS PASSED
