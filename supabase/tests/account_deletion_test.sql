-- Runs after poojari_requests_test.sql (reuses its people and helpers).
-- Store rule: a user can delete their account in the app. People who had a
-- booking with them are told; nothing of theirs is left behind.
-- d1 = a poojari, d2 = a family, f1 = a poojari from the previous test.
\set ON_ERROR_STOP 1
\o /dev/null
reset role;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-0000000000d1'), ('00000000-0000-0000-0000-0000000000d2');
create temp table dev as select date_trunc('hour', now()) + interval '25 days 8 hours' as at;
grant all on dev to authenticated;
set role authenticated;

-- terms: the version each person agreed to is kept
select t.login('00000000-0000-0000-0000-0000000000d2');
select accept_terms('2026-12-15');
select t.login('00000000-0000-0000-0000-0000000000d1');
select accept_terms('2026-12-15');
select accept_terms('2026-12-15', true);
reset role;
do $$ begin
  assert (select terms_version = '2026-12-15' and terms_accepted_at is not null and provider_terms_version is null
            from profiles where id::text like '%00d2'), 'family agreed to the terms';
  assert (select provider_terms_version = '2026-12-15' from profiles where id::text like '%00d1'), 'provider terms';
end $$;
set role authenticated;

-- d1 lists himself as a poojari; the admin approves; d2 books him
select t.login('00000000-0000-0000-0000-0000000000d1');
insert into providers (id, type, display_name, base_fee) values (auth.uid(), 'poojari', 'Pt. d1', 2000);
update providers set photo_path = 'd1/p.jpg', id_proof_path = 'd1/id.png' where id = auth.uid();
select set_listing_location(auth.uid(), 14.47, 78.82, 10, false);
insert into pooja_dakshina (provider_id, pooja_type, dakshina) values (auth.uid(), 'satyanarayana_vratham', 2000);
select t.login('00000000-0000-0000-0000-0000000000ad');
update providers set verified = true where id::text like '%00d1';
select t.login('00000000-0000-0000-0000-0000000000d2');
select request_booking('00000000-0000-0000-0000-0000000000d1', (select at from dev), 'satyanarayana_vratham');
select request_booking('00000000-0000-0000-0000-0000000000f1', (select at from dev), 'satyanarayana_vratham');
select t.login('00000000-0000-0000-0000-0000000000d1');
select respond_to_request((select id from booking_view where provider_id::text like '%00d1'), true);

-- the poojari deletes his account: the family is told, his listing is gone
select delete_my_account();
reset role;
do $$ begin
  assert not exists (select 1 from auth.users where id::text like '%00d1'), 'login removed';
  assert not exists (select 1 from profiles where id::text like '%00d1'), 'profile removed';
  assert not exists (select 1 from providers where id::text like '%00d1'), 'listing removed';
  assert not exists (select 1 from pooja_dakshina where provider_id::text like '%00d1'), 'his dakshina removed';
  assert not exists (select 1 from booking_requests where provider_id::text like '%00d1'), 'his bookings removed';
  assert (select count(*) from notifications where user_id::text like '%00d2' and kind = 'provider_left'
            and params ->> 'provider' = 'Pt. d1') = 1, 'family told he left';
end $$;
set role authenticated;

-- the family deletes theirs: the other poojari is told
select t.login('00000000-0000-0000-0000-0000000000d2');
select delete_my_account();
reset role;
do $$ begin
  assert not exists (select 1 from profiles where id::text like '%00d2'), 'family profile removed';
  assert not exists (select 1 from booking_requests where customer_id::text like '%00d2'), 'their bookings removed';
  assert (select count(*) from notifications n join providers p on p.user_id = n.user_id
           where p.id::text like '%00f1' and n.kind = 'booking_cancelled') = 1, 'poojari told the booking is off';
end $$;
set role authenticated;

-- the only super admin cannot leave; signed-out callers are refused
select t.login('00000000-0000-0000-0000-00000000000a');
select t.expect_error($$select delete_my_account()$$, 'only super admin');
select t.login(null);
select t.expect_error($$select delete_my_account()$$, 'Sign in first');
reset role;

\echo ACCOUNT DELETION TESTS PASSED
