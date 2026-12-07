-- Runs after emergency_admin_test.sql (reuses its people and helpers).
-- a = super admin, ad = admin, 1 = family (phone 9848012345), 2 = referrer,
-- 7 = the referred poojari once they install the app.
\set ON_ERROR_STOP 1
\o /dev/null
reset role;
insert into auth.users (id, phone) values ('00000000-0000-0000-0000-000000000007', '919700012345');
update profiles set phone = '+919811122233', full_name = 'Ramesh' where id = '00000000-0000-0000-0000-000000000002';
create temp table ref (id uuid);
grant all on ref to authenticated;
set role authenticated;

-- a referrer registers a poojari they know
select t.login('00000000-0000-0000-0000-000000000002');
select t.expect_error($$select refer_provider('poojari', 'Pt. Sastry', '98110 22233', '', '', 3000, '{Sat}',
  '00000000-0000-0000-0000-000000000002/p.jpg', '00000000-0000-0000-0000-000000000002/id.png', 14.47, 78.82)$$, 'valid 10-digit');
select t.expect_error($$select refer_provider('poojari', 'Me', '+91 98111 22233', '', '', 3000, '{Sat}',
  '00000000-0000-0000-0000-000000000002/p.jpg', '00000000-0000-0000-0000-000000000002/id.png', 14.47, 78.82)$$, 'your own number');
select t.expect_error($$select refer_provider('poojari', 'Pt. Sastry', '9700012345', '', '', 3000, '{Sat}',
  'someone-else/p.jpg', '00000000-0000-0000-0000-000000000002/id.png', 14.47, 78.82)$$, 'Add a photo');
select t.expect_error($$select refer_provider('poojari', 'Pt. Sastry', '9700012345', '', '', 3000, '{Sat}',
  '00000000-0000-0000-0000-000000000002/p.jpg', '00000000-0000-0000-0000-000000000002/id.png', 51.5, -0.12)$$, 'in India');
select t.expect_error($$select refer_provider('poojari', 'Pt. Sastry', '9000000001', '', '', 3000, '{Sat}',
  '00000000-0000-0000-0000-000000000002/p.jpg', '00000000-0000-0000-0000-000000000002/id.png', 14.47, 78.82)$$, 'already registered');
insert into ref select refer_provider('poojari', 'Pt. Sastry', '97000 12345', 'Vratams', 'Telugu', 3000, '{Sat,Sun}',
  '00000000-0000-0000-0000-000000000002/p.jpg', '00000000-0000-0000-0000-000000000002/id.png', 14.4801, 78.8102, 15, false);
do $$ begin
  assert (select amount = 100 and status = 'pending' from referral_rewards where provider_id = (select id from ref)), 'reward pending';
  assert (select phone = '+919700012345' and latitude = 14.4801 from provider_private where provider_id = (select id from ref)), 'referrer sees what they entered';
  assert (select not verified and user_id is null and added_by = auth.uid() from providers where id = (select id from ref)), 'unverified, no app yet';
end $$;
-- the poojari tells the referrer his dakshina; they enter it at registration
insert into pooja_dakshina (provider_id, pooja_type, dakshina) select id, 'satyanarayana_vratham', 3000 from ref;
-- the referrer cannot edit or approve it
update providers set display_name = 'Changed' where id = (select id from ref);
do $$ begin assert (select display_name from providers where id = (select id from ref)) = 'Pt. Sastry', 'referrer cannot edit'; end $$;
select t.expect_error($$insert into providers (type, display_name, base_fee) values ('chef', 'Fake', 100)$$, 'Register others');

-- families see neither the listing nor the phone and location
select t.login('00000000-0000-0000-0000-000000000003');
do $$ begin
  assert (select count(*) from providers where id = (select id from ref)) = 0, 'hidden until approved';
  assert (select count(*) from provider_private) = 0, 'families never see phone or location';
end $$;

-- the admin must call before approving
select t.login('00000000-0000-0000-0000-0000000000ad');
select t.expect_error($$update providers set verified = true where id = (select id from ref)$$, 'Call the provider');
select confirm_provider_call((select id from ref));
update providers set verified = true where id = (select id from ref);
-- admins never set a poojari's dakshina
select t.expect_error($$insert into pooja_dakshina (provider_id, pooja_type, dakshina) select id, 'vivaham', 1 from ref$$, 'row-level security');
select t.expect_error($$update providers set emergency_available = true where id = (select id from ref)$$, 'use the app');

-- a family books; the admin answers for the provider, who has no app
select t.login('00000000-0000-0000-0000-000000000003');
select request_booking((select id from ref), now() + interval '5 days', 'satyanarayana_vratham');
select t.login('00000000-0000-0000-0000-0000000000ad');
do $$ begin assert (select not provider_has_app and provider_phone = '+919700012345' from booking_view
                    where provider_id = (select id from ref)), 'admin sees the provider has no app, and the phone'; end $$;
select respond_to_request((select id from booking_requests where provider_id = (select id from ref)), true);

-- not earned while the booking is still ahead
reset role;
select award_referrals();
do $$ begin assert (select status from referral_rewards where provider_id = (select id from ref)) = 'pending', 'not before the booking'; end $$;
update booking_requests set slot_start = now() - interval '1 hour' where provider_id = (select id from ref);
select award_referrals();
do $$ begin assert (select status from referral_rewards where provider_id = (select id from ref)) = 'pending', 'not until marked done'; end $$;
-- the family marks the function done: the reward is earned
set role authenticated;
select t.login('00000000-0000-0000-0000-000000000002');
select t.expect_error($$select mark_function_done((select id from booking_requests where provider_id = (select id from ref)))$$, 'after the function');
select t.login('00000000-0000-0000-0000-000000000003');
select mark_function_done((select id from booking_requests where provider_id = (select id from ref)));
select t.expect_error($$select mark_function_done((select id from booking_requests where provider_id = (select id from ref)))$$, 'after the function');
reset role;
do $$ begin assert (select status from referral_rewards where provider_id = (select id from ref)) = 'earned', 'earned once done'; end $$;

-- only the super admin marks it paid
set role authenticated;
select t.login('00000000-0000-0000-0000-0000000000ad');
select t.expect_error($$select mark_referral_paid((select id from referral_rewards limit 1), 'UPI 123')$$, 'Only the super admin');
select t.login('00000000-0000-0000-0000-00000000000a');
select mark_referral_paid((select id from referral_rewards where provider_id = (select id from ref)), 'UPI 4512');
do $$ begin assert (select status = 'paid' and note = 'UPI 4512' from referral_rewards where provider_id = (select id from ref)), 'paid'; end $$;

-- the poojari installs the app and signs in with that number: the listing becomes theirs
select t.login('00000000-0000-0000-0000-000000000007');
do $$ begin
  assert claim_my_listing() = (select id from ref), 'claimed';
  assert my_provider_id() = (select id from ref), 'now mine';
  assert (select role::text from profiles where id = auth.uid()) = 'provider', 'role provider';
end $$;
update providers set emergency_available = true where id = (select id from ref);
-- a new location on an approved listing goes back for review
select set_listing_location((select id from ref), 14.49, 78.80, 10, false);
do $$ begin assert (select not verified from providers where id = (select id from ref)), 'new location needs review'; end $$;

-- self-referral: register your own (other) number, then claim it -> no reward
select t.login('00000000-0000-0000-0000-000000000004');
reset role;
update profiles set phone = null where id = '00000000-0000-0000-0000-000000000004';
set role authenticated;
insert into ref select refer_provider('chef', 'Chef Me', '9500011111', '', '', 9000, '{}',
  '00000000-0000-0000-0000-000000000004/p.jpg', '00000000-0000-0000-0000-000000000004/id.png', 14.47, 78.82);
reset role;
update auth.users set phone = '919500011111' where id = '00000000-0000-0000-0000-000000000004';
set role authenticated;
select claim_my_listing();
do $$ begin assert (select status from referral_rewards r join providers p on p.id = r.provider_id
                    where p.display_name = 'Chef Me') = 'cancelled', 'no reward for yourself'; end $$;

-- reward amounts: only the super admin; 0 turns it off
select t.login('00000000-0000-0000-0000-00000000000a');
update app_rules set referral_reward_chef = 0, referral_reward_poojari = 150;
do $$ begin assert (select referral_reward_poojari from app_rules) = 150, 'amount set'; end $$;
reset role;
\echo REFERRAL AND LOCATION TESTS PASSED
