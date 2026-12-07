-- Owner's decisions of 7 Dec 2026.
--
-- * Poojaris set their own dakshina (per pooja, at registration and later
--   from their Work tab), their own muhurtham days and their own emergency
--   dakshina. Nobody else, admins included, can change them. No commission.
-- * Phone numbers: families never see a poojari's or chef's number in the
--   app (they call Shubhakaryam, who gives a poojari's number if he does not
--   answer). A poojari sees the family's number once booked; a chef never.
--   Chefs and families cannot put phone numbers, emails or links in what
--   the other side reads.
-- * Chef commission: 5% (the price of 5 plates in every 100); chef
--   emergencies 8%.
-- * Referral rewards are earned when the booking is marked done: by the
--   family after the function, or by an admin after calling them.
-- * "Ask all poojaris": a family posts a pooja, date and place; every free
--   poojari who does that pooja gets it and replies with his own dakshina.
--   The family sees all replies; a poojari sees only his own.

-- ---------------------------------------------------------------- rates
alter table public.app_rules
  add column emergency_chef_commission_percent int not null default 8
    check (emergency_chef_commission_percent between 0 and 100);
update public.app_rules set standard_commission_percent = 5 where standard_commission_percent = 0;
alter table public.app_rules alter column standard_commission_percent set default 5;
update public.app_rules set poojari_commission_percent = 0;
alter table public.app_rules add constraint no_poojari_commission check (poojari_commission_percent = 0);
comment on column public.app_rules.standard_commission_percent is 'Commission on chef bookings: 5 = the price of 5 plates per 100.';
comment on column public.app_rules.emergency_surcharge_percent is 'No longer used: poojaris set their own emergency dakshina.';

-- ---------------------------------------------------------------- no contact details between chefs and families
create or replace function public.has_contact_info(t text) returns boolean
language sql immutable as $$
  select coalesce(t, '') <> '' and (
       regexp_replace(t, '[\s().+-]', '', 'g') ~ '[0-9]{8,}'                    -- phone numbers, however written
    or t ~* '[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}'                              -- email
    or t ~* '(https?://|www\.|wa\.me|\.com\M|\.in\M)'                           -- links
    or t ~* '(whats ?app|telegram|instagram|facebook)')
$$;

create or replace function public.no_contact_info(variadic texts text[]) returns void
language plpgsql immutable as $$
begin
  if exists (select 1 from unnest(texts) x where public.has_contact_info(x)) then
    raise exception 'Phone numbers, emails and links are not allowed here. Shubhakaryam connects you.';
  end if;
end $$;

create or replace function public.guard_chef_request_text() returns trigger
language plpgsql as $$
begin
  perform no_contact_info(new.function_type, new.locality, new.notes);
  return new;
end $$;
create trigger guard_text before insert or update on public.chef_requests
  for each row execute function public.guard_chef_request_text();

create or replace function public.guard_custom_item_text() returns trigger
language plpgsql as $$
begin
  perform no_contact_info(new.custom_name);
  return new;
end $$;
create trigger guard_text before insert or update on public.chef_request_items
  for each row execute function public.guard_custom_item_text();

create or replace function public.guard_quote_text() returns trigger
language plpgsql as $$
begin
  perform no_contact_info(new.note);
  return new;
end $$;
create trigger guard_text before insert or update on public.chef_quotes
  for each row execute function public.guard_quote_text();

-- ---------------------------------------------------------------- poojaris: their own dakshina
alter table public.providers
  add column emergency_dakshina int check (emergency_dakshina between 1 and 1000000);   -- poojaris

-- Who may set a poojari's dakshina and muhurtham days: the poojari, or the
-- person who registered him while he has no app yet. Never an admin.
create or replace function public.may_set_dakshina(p_provider uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from providers p where p.id = p_provider and p.type = 'poojari'
                   and (p.user_id = auth.uid() or (p.user_id is null and p.added_by = auth.uid())))
$$;

drop policy "own dakshina" on public.pooja_dakshina;
create policy "the poojari sets his own" on public.pooja_dakshina for all
  using (public.may_set_dakshina(provider_id)) with check (public.may_set_dakshina(provider_id));

-- The list shows "dakshina from": the lowest of his poojas.
create or replace function public.sync_lowest_dakshina() returns trigger
language plpgsql security definer set search_path = public as $$
declare pid uuid := coalesce(new.provider_id, old.provider_id);
begin
  update providers set base_fee = coalesce((select min(dakshina) from pooja_dakshina where provider_id = pid), base_fee),
                       expected_fee = coalesce((select min(dakshina) from pooja_dakshina where provider_id = pid), expected_fee)
   where id = pid;
  return null;
end $$;
create trigger sync_lowest_dakshina after insert or update or delete on public.pooja_dakshina
  for each row execute function public.sync_lowest_dakshina();

-- His own busy auspicious days; his muhurtham dakshina applies on these.
create table public.provider_muhurtham_days (
  provider_id uuid not null references public.providers(id) on delete cascade,
  day date not null,
  primary key (provider_id, day)
);
alter table public.provider_muhurtham_days enable row level security;
create policy "readable" on public.provider_muhurtham_days for select using (true);
create policy "the poojari sets his own" on public.provider_muhurtham_days for all
  using (public.may_set_dakshina(provider_id)) with check (public.may_set_dakshina(provider_id));
revoke all on public.provider_muhurtham_days from anon;
grant select on public.provider_muhurtham_days to anon;

-- The admins' muhurtham list is no longer used; kept as it is, read-only.
drop policy "admins set muhurtham days" on public.muhurtham_days;

create or replace function public.dakshina_for(p_provider uuid, p_pooja text, p_slot timestamptz) returns int
language sql stable security definer set search_path = public as $$
  select case when exists (select 1 from provider_muhurtham_days m where m.provider_id = p_provider and m.day = ist_day(p_slot))
              then coalesce(d.muhurtham_dakshina, d.dakshina) else d.dakshina end
    from pooja_dakshina d where d.provider_id = p_provider and d.pooja_type = p_pooja
$$;

-- A poojari needs at least one pooja with his dakshina to be approved.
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
  if p.type = 'poojari' and not exists (select 1 from pooja_dakshina where provider_id = p.id) then
    return 'Approval needs at least one pooja with its dakshina.';
  end if;
  return null;
end $$;

-- Same as before, plus: a poojari's dakshina and emergency dakshina are his
-- alone (not even the super admin changes them), and a chef's name and
-- description may not carry contact details.
create or replace function public.guard_provider() returns trigger
language plpgsql as $$
declare problem text;
begin
  if not public.is_app_user() then return new; end if;

  if tg_op = 'INSERT' then
    if new.id is distinct from auth.uid() then
      raise exception 'Register others with "Register a poojari or chef".';
    end if;
    new.user_id := auth.uid();
    new.added_by := null;
  elsif new.user_id is distinct from old.user_id or new.added_by is distinct from old.added_by then
    raise exception 'Not allowed.';
  end if;

  if new.type = 'chef' then
    perform no_contact_info(new.display_name, new.specialities);
  end if;
  if new.emergency_available and new.user_id is null then
    raise exception 'Emergency availability needs the provider to use the app.';
  end if;
  if tg_op = 'UPDATE' and new.verified and not old.verified then
    problem := public.listing_problem(new);
    if problem is not null then raise exception '%', problem; end if;
  end if;
  if tg_op = 'UPDATE' and new.type = 'poojari' then
    if new.base_fee is distinct from old.base_fee or new.expected_fee is distinct from old.expected_fee then
      raise exception 'The poojari sets his own dakshina.';
    end if;
    if new.emergency_dakshina is distinct from old.emergency_dakshina and new.user_id is distinct from auth.uid() then
      raise exception 'The poojari sets his own dakshina.';
    end if;
  end if;

  if public.is_super_admin() then return new; end if;
  if tg_op = 'INSERT' then
    new.verified := false; new.rating := null; new.completed_bookings := 0; new.review_count := 0;
    new.expected_fee := coalesce(new.expected_fee, new.base_fee);
    new.base_fee := new.expected_fee;
    return new;
  end if;
  if new.base_fee is distinct from old.base_fee then
    raise exception 'Only the super admin can set prices.';
  end if;
  if (new.rating is distinct from old.rating or new.completed_bookings is distinct from old.completed_bookings
      or new.review_count is distinct from old.review_count) and not public.is_admin() then
    raise exception 'Only an admin can change ratings.';
  end if;
  if new.verified is distinct from old.verified and not public.is_admin() then
    raise exception 'Only an admin can verify providers.';
  end if;
  if not public.is_admin() and old.verified
     and (new.photo_path is distinct from old.photo_path or new.id_proof_path is distinct from old.id_proof_path
          or (new.pure_satvik and not old.pure_satvik)) then
    new.verified := false;
    new.emergency_available := false;
  end if;
  return new;
end $$;

-- ---------------------------------------------------------------- emergencies: own emergency dakshina, 8% on chefs
create or replace function public.provider_emergency_price(p public.providers, p_guests int) returns int
language sql stable security definer set search_path = public as $$
  select case when p.type = 'chef' then p.emergency_plate_rate * p_guests else p.emergency_dakshina end
$$;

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
  if p.type = 'chef' and p.emergency_plate_rate is null then
    raise exception 'Set your emergency rate per plate first.';
  end if;
  if p.type = 'poojari' and p.emergency_dakshina is null then
    raise exception 'Set your emergency dakshina first.';
  end if;
  if p.type = 'chef' and p.max_plates is not null and e.guests > p.max_plates then
    raise exception 'This is more plates than your maximum.';
  end if;
  total := provider_emergency_price(p, e.guests);
  if e.max_budget is not null and total > e.max_budget then
    raise exception 'Your emergency price % is above this family''s budget of %.', inr(total), inr(e.max_budget);
  end if;
  commission := case when p.type = 'chef' then floor(total * r.emergency_chef_commission_percent / 100.0)::int else 0 end;
  update emergency_requests set status = 'accepted', provider_id = p.id, price = total,
         platform_commission = commission, provider_payout = total - commission, accepted_at = now()
   where id = e.id;
  perform notify(e.customer_id, 'emergency_accepted', jsonb_build_object('provider', p.display_name, 'price', total), e.id);
  return jsonb_build_object('price', total, 'payout', total - commission);
end $$;

create or replace function public.emergency_ready_counts()
returns table (type public.provider_type, ready int, from_price int)
language sql stable security definer set search_path = public as $$
  select type, count(*)::int, min(case when type = 'chef' then emergency_plate_rate else emergency_dakshina end)
    from providers
   where verified and emergency_available
     and (case when type = 'chef' then emergency_plate_rate else emergency_dakshina end) is not null
   group by type
$$;

-- ---------------------------------------------------------------- the function took place
alter table public.booking_requests
  add column done_at timestamptz,
  add column done_by uuid references public.profiles(id) on delete set null,
  add column poojari_request_id uuid;
alter table public.emergency_requests
  add column done_at timestamptz,
  add column done_by uuid references public.profiles(id) on delete set null;

-- Rewards are earned once a booking of the provider is marked done.
create or replace function public.award_referrals() returns int
language plpgsql security definer set search_path = public as $$
declare n int;
begin
  update referral_rewards rr set status = 'earned', earned_at = now()
    from providers p
   where rr.status = 'pending' and p.id = rr.provider_id and p.verified
     and (exists (select 1 from booking_requests b where b.provider_id = p.id
                   and b.status in ('confirmed', 'won') and b.done_at is not null)
          or exists (select 1 from emergency_requests e where e.provider_id = p.id
                      and e.status = 'accepted' and e.done_at is not null));
  get diagnostics n = row_count;
  return n;
end $$;

-- The family after the function, or an admin after calling them.
create or replace function public.mark_function_done(p_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare uid uuid := auth.uid();
begin
  update booking_requests set done_at = now(), done_by = uid
   where id = p_id and done_at is null and status in ('confirmed', 'won') and slot_start < now()
     and (customer_id = uid or is_admin());
  if not found then
    update emergency_requests set done_at = now(), done_by = uid
     where id = p_id and done_at is null and status = 'accepted' and needed_at < now()
       and (customer_id = uid or is_admin());
  end if;
  if not found then raise exception 'This can be marked done after the function, on a confirmed booking.'; end if;
  perform award_referrals();
end $$;

-- ---------------------------------------------------------------- ask all poojaris
create table public.poojari_requests (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id) on delete cascade,
  pooja_type text not null references public.pooja_types(key),
  event_at timestamptz not null,
  locality text not null default '',
  notes text not null default '' check (length(notes) <= 500),
  reply_deadline timestamptz not null,
  status text not null default 'open' check (status in ('open', 'booked', 'cancelled', 'expired')),
  selected_reply_id uuid,
  booking_id uuid references public.booking_requests(id) on delete set null,
  created_at timestamptz not null default now()
);
create index on public.poojari_requests (customer_id, created_at desc);
alter table public.booking_requests
  add constraint booking_requests_poojari_request_fk foreign key (poojari_request_id)
  references public.poojari_requests(id) on delete set null;

create table public.poojari_request_invites (
  request_id uuid not null references public.poojari_requests(id) on delete cascade,
  provider_id uuid not null references public.providers(id) on delete cascade,
  status text not null default 'invited' check (status in ('invited', 'declined', 'replied', 'selected', 'not_selected')),
  created_at timestamptz not null default now(),
  primary key (request_id, provider_id)
);
create index on public.poojari_request_invites (provider_id);

create table public.poojari_replies (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null,
  provider_id uuid not null,
  dakshina int not null check (dakshina between 1 and 1000000),
  note text not null default '' check (length(note) <= 300),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (request_id, provider_id),
  foreign key (request_id, provider_id) references public.poojari_request_invites(request_id, provider_id) on delete cascade
);

-- The family's notes and the poojari's reply note: no numbers, emails or
-- links (the family does not get the poojari's number in the app).
create or replace function public.guard_poojari_request_text() returns trigger
language plpgsql as $$
begin
  perform no_contact_info(new.locality, new.notes);
  return new;
end $$;
create trigger guard_text before insert or update on public.poojari_requests
  for each row execute function public.guard_poojari_request_text();

create trigger guard_text before insert or update on public.poojari_replies
  for each row execute function public.guard_quote_text();

-- Hours poojaris have to reply.
create or replace function public.poojari_reply_hours() returns int language sql immutable as $$ select 12 $$;

-- Approved poojaris with the app who do this pooja and are free then,
-- with their own dakshina for that day.
create or replace function public.matching_poojaris(p_pooja text, p_event_at timestamptz)
returns table (provider_id uuid, dakshina int)
language sql stable security definer set search_path = public as $$
  select p.id, dakshina_for(p.id, p_pooja, p_event_at)
    from providers p join pooja_dakshina d on d.provider_id = p.id and d.pooja_type = p_pooja
   where p.type = 'poojari' and p.verified and p.user_id is not null
     and not exists (select 1 from provider_unavailable u where u.provider_id = p.id and u.day = ist_day(p_event_at))
     and not time_taken(p.id, p_event_at, auth.uid())
   order by p.rating desc nulls last, p.completed_bookings desc
$$;

create or replace function public.create_poojari_request(p_pooja text, p_event_at timestamptz, p_locality text,
  p_notes text default '')
returns uuid language plpgsql security definer set search_path = public as $$
declare
  uid uuid := auth.uid();
  new_id uuid;
  m record;
begin
  if uid is null then raise exception 'Sign in first.'; end if;
  if not exists (select 1 from pooja_types where key = p_pooja) then raise exception 'Choose the pooja.'; end if;
  if p_event_at <= now() + make_interval(hours => poojari_reply_hours()) then
    raise exception 'For a function within 12 hours, use Emergency.';
  end if;
  if p_event_at > now() + interval '365 days' then raise exception 'Pick a date within a year.'; end if;
  if length(coalesce(p_notes, '')) > 500 then raise exception 'Notes can be up to 500 letters.'; end if;
  if (select count(*) from poojari_requests where customer_id = uid and status = 'open') >= 3 then
    raise exception 'You already have 3 open requests to poojaris.';
  end if;
  if not exists (select 1 from matching_poojaris(p_pooja, p_event_at)) then
    raise exception 'No poojari is free for this pooja at that time. Try another date.';
  end if;
  insert into poojari_requests (customer_id, pooja_type, event_at, locality, notes, reply_deadline)
  values (uid, p_pooja, p_event_at, coalesce(p_locality, ''), coalesce(p_notes, ''),
          now() + make_interval(hours => poojari_reply_hours()))
  returning id into new_id;
  for m in select provider_id from matching_poojaris(p_pooja, p_event_at) loop
    insert into poojari_request_invites (request_id, provider_id) values (new_id, m.provider_id);
    perform notify((select user_id from providers where id = m.provider_id), 'poojari_request_new',
                   jsonb_build_object('pooja', p_pooja, 'slot', p_event_at), new_id);
  end loop;
  return new_id;
end $$;

create or replace function public.reply_poojari_request(p_request uuid, p_dakshina int, p_note text default '')
returns uuid language plpgsql security definer set search_path = public as $$
declare
  me uuid := my_provider_id();
  r poojari_requests;
  inv poojari_request_invites;
  reply_id uuid;
begin
  select * into r from poojari_requests where poojari_requests.id = p_request for update;
  select * into inv from poojari_request_invites where request_id = p_request and provider_id = me;
  if r.id is null or inv.request_id is null then raise exception 'This request was not sent to you.'; end if;
  if r.status <> 'open' then raise exception 'This request is closed.'; end if;
  if inv.status not in ('invited', 'replied') then raise exception 'You have declined this request.'; end if;
  if now() >= r.reply_deadline then raise exception 'The reply time has ended.'; end if;
  if coalesce(p_dakshina, 0) not between 1 and 1000000 then raise exception 'Enter your dakshina.'; end if;
  insert into poojari_replies (request_id, provider_id, dakshina, note)
  values (r.id, me, p_dakshina, left(trim(coalesce(p_note, '')), 300))
  on conflict (request_id, provider_id) do update
     set dakshina = excluded.dakshina, note = excluded.note, updated_at = now()
  returning poojari_replies.id into reply_id;
  update poojari_request_invites set status = 'replied' where request_id = r.id and provider_id = me;
  perform notify(r.customer_id, 'poojari_reply',
                 jsonb_build_object('poojari', (select display_name from providers where providers.id = me),
                                    'pooja', r.pooja_type), r.id);
  return reply_id;
end $$;

create or replace function public.decline_poojari_request(p_request uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from poojari_requests where id = p_request and status = 'open') then
    raise exception 'This request is closed.';
  end if;
  update poojari_request_invites set status = 'declined'
   where request_id = p_request and provider_id = my_provider_id() and status in ('invited', 'replied');
  if not found then raise exception 'This request was not sent to you.'; end if;
  delete from poojari_replies where request_id = p_request and provider_id = my_provider_id();
end $$;

-- The family picks a reply: a confirmed booking at that dakshina.
create or replace function public.select_poojari_reply(p_reply uuid)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  q poojari_replies;
  r poojari_requests;
  b uuid;
  inv record;
begin
  select * into q from poojari_replies where id = p_reply;
  if not found then raise exception 'Reply not found.'; end if;
  select * into r from poojari_requests where id = q.request_id and customer_id = auth.uid() for update;
  if not found then raise exception 'Reply not found.'; end if;
  if r.status <> 'open' then raise exception 'This request is closed.'; end if;
  if r.event_at <= now() then raise exception 'This request is closed.'; end if;
  perform pg_advisory_xact_lock(hashtext(q.provider_id::text));
  if exists (select 1 from provider_unavailable where provider_id = q.provider_id and day = ist_day(r.event_at))
     or time_taken(q.provider_id, r.event_at, r.customer_id) then
    raise exception 'This poojari is no longer free at that time. Please choose another.';
  end if;
  insert into booking_requests (provider_id, customer_id, slot_start, status, pooja_type, price,
                                platform_commission, provider_payout, poojari_request_id)
  values (q.provider_id, r.customer_id, r.event_at, 'confirmed', r.pooja_type, q.dakshina, 0, q.dakshina, r.id)
  on conflict (provider_id, slot_start, customer_id) do update
     set status = 'confirmed', pooja_type = excluded.pooja_type, price = excluded.price,
         platform_commission = 0, provider_payout = excluded.price, poojari_request_id = excluded.poojari_request_id
  returning id into b;
  update poojari_requests set status = 'booked', selected_reply_id = q.id, booking_id = b where id = r.id;
  for inv in select i.provider_id, i.status, p.user_id from poojari_request_invites i
               join providers p on p.id = i.provider_id where i.request_id = r.id loop
    if inv.provider_id = q.provider_id then
      update poojari_request_invites set status = 'selected' where request_id = r.id and provider_id = inv.provider_id;
      perform notify(inv.user_id, 'poojari_selected',
                     jsonb_build_object('pooja', r.pooja_type, 'slot', r.event_at, 'dakshina', q.dakshina), b);
    elsif inv.status in ('invited', 'replied') then
      update poojari_request_invites set status = 'not_selected' where request_id = r.id and provider_id = inv.provider_id;
      perform notify(inv.user_id, 'poojari_not_selected', jsonb_build_object('pooja', r.pooja_type), r.id);
    end if;
  end loop;
  return b;
end $$;

create or replace function public.cancel_poojari_request(p_request uuid)
returns void language plpgsql security definer set search_path = public as $$
declare r poojari_requests; u uuid;
begin
  update poojari_requests set status = 'cancelled'
   where id = p_request and customer_id = auth.uid() and status = 'open' returning * into r;
  if not found then raise exception 'This request is closed.'; end if;
  for u in select p.user_id from poojari_request_invites i join providers p on p.id = i.provider_id
            where i.request_id = r.id and i.status in ('invited', 'replied') loop
    perform notify(u, 'poojari_request_cancelled', jsonb_build_object('pooja', r.pooja_type), r.id);
  end loop;
end $$;

create or replace function public.invited_to_poojari_request(p_request uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from poojari_request_invites where request_id = p_request and provider_id = my_provider_id())
$$;
create or replace function public.owns_poojari_request(p_request uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from poojari_requests where id = p_request and customer_id = auth.uid())
$$;

alter table public.poojari_requests enable row level security;
alter table public.poojari_request_invites enable row level security;
alter table public.poojari_replies enable row level security;
create policy "family, asked poojaris, admins" on public.poojari_requests for select using (
  customer_id = auth.uid() or public.is_admin() or public.invited_to_poojari_request(id));
create policy "family, the poojari, admins" on public.poojari_request_invites for select using (
  provider_id = public.my_provider_id() or public.is_admin() or public.owns_poojari_request(request_id));
-- Sealed: a poojari sees only his own reply; the family sees all.
create policy "sealed" on public.poojari_replies for select using (
  provider_id = public.my_provider_id() or public.is_admin() or public.owns_poojari_request(request_id));
revoke insert, update, delete on public.poojari_requests, public.poojari_request_invites, public.poojari_replies
  from anon, authenticated;
revoke all on public.poojari_requests, public.poojari_request_invites, public.poojari_replies from anon;

create view public.poojari_request_view as
  select r.id, r.customer_id, r.pooja_type, r.event_at, r.locality, r.notes, r.reply_deadline, r.status,
         r.selected_reply_id, r.booking_id, r.created_at,
         c.full_name as customer_name,
         r.customer_id = auth.uid() as i_am_customer,
         (select i.status from poojari_request_invites i where i.request_id = r.id and i.provider_id = public.my_provider_id())
           as my_invite_status,
         case when r.customer_id = auth.uid() or public.is_admin()
              then (select count(*)::int from poojari_request_invites i where i.request_id = r.id) end as invited_count
    from poojari_requests r join profiles c on c.id = r.customer_id
   where r.customer_id = auth.uid() or public.is_admin() or public.invited_to_poojari_request(r.id);

-- ---------------------------------------------------------------- phone numbers
-- Families see no provider's number (Shubhakaryam connects them). A poojari
-- sees the family's number once booked; a chef never. Admins see all.
drop view public.booking_view;
create view public.booking_view as
  select r.id, r.provider_id, r.customer_id, r.slot_start, r.status, r.price,
         r.platform_commission, r.provider_payout, r.created_at,
         pr.display_name as provider_name, pr.type as provider_type,
         c.full_name as customer_name, c.locality as customer_locality,
         case when public.is_admin() then coalesce(v.phone, pp.phone) end as provider_phone,
         case when public.is_admin()
                or (r.status in ('confirmed', 'won') and pr.type = 'poojari' and r.provider_id = public.my_provider_id())
              then c.phone end as customer_phone,
         r.customer_id = auth.uid() as i_am_customer,
         pr.user_id is not null as provider_has_app,
         r.pooja_type, r.extra_dakshina, r.chef_request_id, r.poojari_request_id, r.done_at,
         exists (select 1 from reviews w where w.booking_id = r.id) as reviewed
    from booking_requests r
    join providers pr on pr.id = r.provider_id
    left join profiles pp on pp.id = pr.user_id
    left join provider_private v on v.provider_id = pr.id
    join profiles c on c.id = r.customer_id
   where r.customer_id = auth.uid() or r.provider_id = public.my_provider_id() or public.is_admin();

drop view public.emergency_view;
create view public.emergency_view as
  select e.*, pr.display_name as provider_name,
         case when public.is_admin() then coalesce(v.phone, pp.phone) end as provider_phone,
         c.full_name as customer_name,
         case when public.is_admin()
                or (e.status = 'accepted' and e.type = 'poojari' and e.provider_id = public.my_provider_id())
              then c.phone end as customer_phone,
         e.customer_id = auth.uid() as i_am_customer,
         case when me.id is not null then public.provider_emergency_price(me, e.guests) end as my_price
    from emergency_requests e
    join profiles c on c.id = e.customer_id
    left join providers pr on pr.id = e.provider_id
    left join profiles pp on pp.id = pr.user_id
    left join provider_private v on v.provider_id = pr.id
    left join providers me on me.user_id = auth.uid() and me.verified and me.type = e.type
   where e.customer_id = auth.uid() or e.provider_id = public.my_provider_id() or public.is_admin()
      or (e.status = 'open' and me.emergency_available);

revoke all on public.booking_view, public.emergency_view, public.poojari_request_view from anon;
grant select on public.booking_view, public.emergency_view, public.poojari_request_view to authenticated;

-- ---------------------------------------------------------------- scheduled work
create or replace function public.close_due_auctions() returns int
language plpgsql security definer set search_path = public as $$
begin
  update emergency_requests set status = 'expired' where status = 'open' and needed_at <= now();
  update chef_requests set status = 'expired' where status = 'open' and event_at <= now();
  update poojari_requests set status = 'expired' where status = 'open' and event_at <= now();
  with done as (
    update booking_requests set counted = true
     where not counted and status in ('confirmed', 'won') and slot_start < now()
    returning provider_id)
  update providers p set completed_bookings = p.completed_bookings + d.n
    from (select provider_id, count(*)::int as n from done group by provider_id) d
   where p.id = d.provider_id;
  return 0;
end $$;

-- ---------------------------------------------------------------- access
revoke all on function public.has_contact_info(text) from anon;
revoke all on function public.sync_lowest_dakshina() from public, anon, authenticated;
grant execute on function public.mark_function_done(uuid), public.matching_poojaris(text, timestamptz),
  public.create_poojari_request(text, timestamptz, text, text), public.reply_poojari_request(uuid, int, text),
  public.decline_poojari_request(uuid), public.select_poojari_reply(uuid), public.cancel_poojari_request(uuid),
  public.poojari_reply_hours() to authenticated;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.poojari_requests, public.poojari_request_invites,
      public.poojari_replies;
  end if;
end $$;
