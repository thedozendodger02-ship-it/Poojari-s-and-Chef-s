-- Runs after chef_quotes_test.sql (reuses its people and helpers).
-- "Ask all poojaris": a family posts a pooja, date and place. Every free
-- poojari who does that pooja (and uses the app) gets it and replies with
-- his own dakshina. The family sees all replies; a poojari only his own.
-- 1 = family, ad = admin, f1..f4 = poojaris.
\set ON_ERROR_STOP 1
\o /dev/null
reset role;
insert into auth.users (id) values
  ('00000000-0000-0000-0000-0000000000f1'), ('00000000-0000-0000-0000-0000000000f2'),
  ('00000000-0000-0000-0000-0000000000f3'), ('00000000-0000-0000-0000-0000000000f4');
create temp table pev as select date_trunc('hour', now()) + interval '20 days 9 hours' as at;
create temp table preq (id uuid);
create temp table rep (who text, id uuid);
grant all on pev, preq, rep to authenticated;
set role authenticated;

-- f1, f2, f3 do Satyanarayana Vratham; f3 is away that day; f4 does only Vivaham
do $$
declare u text;
begin
  foreach u in array array['f1', 'f2', 'f3', 'f4'] loop
    perform t.login(('00000000-0000-0000-0000-0000000000' || u)::uuid);
    insert into providers (id, type, display_name, base_fee) values (auth.uid(), 'poojari', 'Pt. ' || u, 1000);
    update providers set photo_path = u || '/p.jpg', id_proof_path = u || '/id.png' where id = auth.uid();
    perform set_listing_location(auth.uid(), 14.47, 78.82, 10, false);
    insert into pooja_dakshina (provider_id, pooja_type, dakshina)
    values (auth.uid(), case u when 'f4' then 'vivaham' else 'satyanarayana_vratham' end, 2000 + right(u, 1)::int * 100);
  end loop;
end $$;
select t.login('00000000-0000-0000-0000-0000000000f3');
insert into provider_unavailable select auth.uid(), ist_day(at) from pev;
select t.login('00000000-0000-0000-0000-0000000000ad');
update providers set verified = true where id::text similar to '%00f[1-4]';

-- the family posts the request (Pt. b from the first test also does this pooja)
select t.login('00000000-0000-0000-0000-000000000001');
select t.expect_error($$select create_poojari_request('satyanarayana_vratham', now() + interval '5 hours', 'Ravindra Nagar')$$, 'use Emergency');
select t.expect_error($$select create_poojari_request('upanayanam', (select at from pev), 'Ravindra Nagar')$$, 'No poojari is free');
select t.expect_error($$select create_poojari_request('satyanarayana_vratham', (select at from pev), 'Ravindra Nagar', 'Call 98480 12345')$$, 'not allowed');
insert into preq select create_poojari_request('satyanarayana_vratham', (select at from pev), 'Ravindra Nagar', 'Evening vratham');
reset role;
do $$ begin
  assert (select array_agg(right(user_id::text, 2) order by user_id) from notifications where kind = 'poojari_request_new' and user_id::text like '%00f_')
         = array['f1', 'f2'], 'only free poojaris who do this pooja are told';
  assert (select reply_deadline between now() + interval '11 hours 59 minutes' and now() + interval '12 hours 1 minute'
            from poojari_requests), '12 hours to reply';
end $$;
set role authenticated;

-- f3 and f4 cannot see or reply
select t.login('00000000-0000-0000-0000-0000000000f3');
do $$ begin assert (select count(*) from poojari_request_view) = 0, 'f3 sees nothing'; end $$;
select t.expect_error($$select reply_poojari_request((select id from preq), 2500)$$, 'not sent to you');

-- f1 and f2 reply with their own dakshina
select t.login('00000000-0000-0000-0000-0000000000f1');
do $$ begin
  assert (select my_invite_status = 'invited' and invited_count is null from poojari_request_view), 'f1 sees it, not how many';
  assert (select dakshina from matching_poojaris('satyanarayana_vratham', (select at from pev))
           where provider_id = auth.uid()) = 2100, 'his listed dakshina';
end $$;
select t.expect_error($$select reply_poojari_request((select id from preq), 2116, 'whatsapp 9848012345')$$, 'not allowed');
insert into rep select 'f1', reply_poojari_request((select id from preq), 2116, 'With homam');
select t.login('00000000-0000-0000-0000-0000000000f2');
insert into rep select 'f2', reply_poojari_request((select id from preq), 1800);
do $$ begin
  assert (select count(*) from poojari_replies) = 1 and (select dakshina from poojari_replies) = 1800, 'sealed: f2 sees only his own';
  assert (select count(*) from poojari_request_invites) = 1, 'f2 does not see who else was asked';
end $$;

-- the family sees both
select t.login('00000000-0000-0000-0000-000000000001');
do $$ begin
  assert (select string_agg(dakshina::text, ',' order by dakshina) from poojari_replies) = '1800,2116', 'family sees all';
  assert (select invited_count from poojari_request_view) = 3, 'family sees how many were asked (f1, f2 and b)';
  assert (select count(*) from notifications where kind = 'poojari_reply') = 2, 'family told of each reply';
end $$;
select t.expect_error($$update poojari_replies set dakshina = 1$$, 'permission denied');

-- the family picks f1: a confirmed booking at his dakshina, no commission
select select_poojari_reply((select id from rep where who = 'f1'));
do $$ begin
  assert (select status = 'booked' from poojari_request_view), 'request closed';
  assert (select status = 'confirmed' and price = 2116 and platform_commission = 0 and provider_payout = 2116
            and pooja_type = 'satyanarayana_vratham' and provider_phone is null
            from booking_view where poojari_request_id = (select id from preq)), 'booked at his dakshina';
end $$;
select t.expect_error($$select select_poojari_reply((select id from rep where who = 'f2'))$$, 'closed');
reset role;
do $$ begin
  assert (select right(user_id::text, 2) from notifications where kind = 'poojari_selected') = 'f1', 'f1: booked';
  assert (select string_agg(right(user_id::text, 2), ',' order by user_id) from notifications where kind = 'poojari_not_selected')
         = '0b,f2', 'the others: not selected';
end $$;
set role authenticated;

-- f1 is now taken at that time; a new request reaches only f2
select t.login('00000000-0000-0000-0000-000000000003');
do $$ begin
  assert (select array_agg(right(provider_id::text, 2)) from matching_poojaris('satyanarayana_vratham', (select at from pev))
           where provider_id::text like '%00f_') = array['f2'], 'f1 is booked then';
end $$;
insert into preq select create_poojari_request('satyanarayana_vratham', (select at from pev), 'Maruthi Nagar');
select t.login('00000000-0000-0000-0000-0000000000f2');
select decline_poojari_request((select id from poojari_request_view where locality = 'Maruthi Nagar'));
select t.login('00000000-0000-0000-0000-000000000003');
select cancel_poojari_request((select id from poojari_request_view where locality = 'Maruthi Nagar'));
select t.expect_error($$select cancel_poojari_request((select id from poojari_request_view where locality = 'Maruthi Nagar'))$$, 'closed');
reset role;
\echo POOJARI OPEN REQUEST TESTS PASSED
