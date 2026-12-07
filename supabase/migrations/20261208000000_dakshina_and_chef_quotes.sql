-- Bidding is replaced.
--
-- * Poojaris: a fixed dakshina per pooja (optional higher dakshina on
--   muhurtham days). First come, first booked: a request holds the time for
--   that family; others cannot book the poojari within 3 hours of it.
--   An optional extra dakshina after booking is private to that booking.
-- * Chefs: the family picks food type and items from a menu catalogue, then
--   sends the request to chefs of their choice. Only those chefs see it and
--   send sealed quotes (each chef sees only their own). The family picks one.
-- * Reviews, in-app notifications, chef emergency rate per plate.
--
-- Old auctions and bids are kept as a read-only archive: nothing is deleted.

-- ---------------------------------------------------------------- stop bidding (keep the rows)
alter table public.auctions drop constraint auctions_status_check;
alter table public.auctions add constraint auctions_status_check
  check (status in ('open', 'closed', 'no_bids', 'cancelled'));
update public.auctions set status = 'cancelled' where status = 'open';
-- Families who were waiting in an auction go back to a normal request.
update public.booking_requests set status = 'pending' where status = 'in_auction';

create or replace function public.place_bid(p_auction uuid, p_amount int)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  raise exception 'Bidding has ended. Book at the fixed dakshina, or ask chefs for quotes.';
end $$;
revoke all on function public.place_bid(uuid, int) from public, anon, authenticated;

-- Bookings by time and the day in India.
create or replace function public.ist_day(t timestamptz) returns date
language sql immutable as $$ select (t at time zone 'Asia/Kolkata')::date $$;

-- ---------------------------------------------------------------- rates
alter table public.app_rules
  add column poojari_commission_percent int not null default 0 check (poojari_commission_percent between 0 and 100),
  add column min_plate_veg int not null default 120 check (min_plate_veg between 1 and 10000),
  add column min_plate_nonveg int not null default 200 check (min_plate_nonveg between 1 and 10000),
  add column min_plate_satvik int not null default 150 check (min_plate_satvik between 1 and 10000);
comment on column public.app_rules.standard_commission_percent is 'Commission on chef bookings (quotes and emergencies).';
comment on column public.app_rules.platform_share is 'Old bidding share. No longer used.';

-- ---------------------------------------------------------------- providers
alter table public.providers
  add column experience_years int check (experience_years between 0 and 80),
  add column max_plates int check (max_plates between 10 and 10000),          -- chefs
  add column serves_veg boolean not null default true,                          -- chefs
  add column serves_nonveg boolean not null default false,                      -- chefs
  add column pure_satvik boolean not null default false,                        -- chefs: no onion, garlic, egg, non-veg
  add column emergency_plate_rate int check (emergency_plate_rate between 1 and 100000),  -- chefs
  add column review_count int not null default 0;

-- Same as before, plus: review counts are admin-only, and turning on Pure
-- Satvik on an approved listing sends it back for review.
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

  if new.emergency_available and new.user_id is null then
    raise exception 'Emergency availability needs the provider to use the app.';
  end if;
  if tg_op = 'UPDATE' and new.verified and not old.verified then
    problem := public.listing_problem(new);
    if problem is not null then raise exception '%', problem; end if;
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

-- Days a poojari or chef cannot take bookings.
create table public.provider_unavailable (
  provider_id uuid not null references public.providers(id) on delete cascade,
  day date not null,
  primary key (provider_id, day)
);

-- Past work photos (chefs), in the public provider-photos bucket.
create table public.provider_work_photos (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references public.providers(id) on delete cascade,
  path text not null,
  created_at timestamptz not null default now()
);
create index on public.provider_work_photos (provider_id);

create or replace function public.limit_work_photos() returns trigger
language plpgsql as $$
begin
  if (select count(*) from provider_work_photos where provider_id = new.provider_id) >= 12 then
    raise exception 'You can add up to 12 photos.';
  end if;
  return new;
end $$;
create trigger limit_work_photos before insert on public.provider_work_photos
  for each row execute function public.limit_work_photos();

-- ---------------------------------------------------------------- poojari dakshina
create table public.pooja_types (
  key text primary key,
  name_en text not null,
  name_te text not null,
  sort int not null default 0
);
insert into public.pooja_types (key, name_en, name_te, sort) values
  ('griha_pravesam', 'Griha Pravesam', 'గృహ ప్రవేశం', 1),
  ('satyanarayana_vratham', 'Satyanarayana Vratham', 'సత్యనారాయణ వ్రతం', 2),
  ('vivaham', 'Vivaham (Marriage)', 'వివాహం', 3),
  ('upanayanam', 'Upanayanam', 'ఉపనయనం', 4),
  ('namakaranam', 'Namakaranam', 'నామకరణం', 5),
  ('annaprasana', 'Annaprasana', 'అన్నప్రాశన', 6),
  ('aksharabhyasam', 'Aksharabhyasam', 'అక్షరాభ్యాసం', 7),
  ('seemantham', 'Seemantham', 'సీమంతం', 8),
  ('shashtipoorthi', 'Shashtipoorthi', 'షష్టిపూర్తి', 9),
  ('ganapathi_homam', 'Ganapathi Homam', 'గణపతి హోమం', 10),
  ('navagraha_shanti', 'Navagraha Shanti', 'నవగ్రహ శాంతి', 11),
  ('vastu_puja', 'Vastu Puja', 'వాస్తు పూజ', 12),
  ('bhoomi_puja', 'Bhoomi Puja', 'భూమి పూజ', 13),
  ('rudrabhishekam', 'Rudrabhishekam', 'రుద్రాభిషేకం', 14),
  ('vahana_puja', 'Vahana Puja', 'వాహన పూజ', 15),
  ('tithi', 'Tithi / Taddinam', 'తిథి / తద్దినం', 16);

create table public.pooja_dakshina (
  provider_id uuid not null references public.providers(id) on delete cascade,
  pooja_type text not null references public.pooja_types(key),
  dakshina int not null check (dakshina between 1 and 1000000),
  muhurtham_dakshina int check (muhurtham_dakshina between 1 and 1000000),
  primary key (provider_id, pooja_type),
  check (muhurtham_dakshina is null or muhurtham_dakshina >= dakshina)
);

-- Busy auspicious days, set by admins. The muhurtham dakshina applies on these.
create table public.muhurtham_days (
  day date primary key,
  note text not null default ''
);

create or replace function public.dakshina_for(p_provider uuid, p_pooja text, p_slot timestamptz) returns int
language sql stable security definer set search_path = public as $$
  select case when exists (select 1 from muhurtham_days where day = ist_day(p_slot))
              then coalesce(d.muhurtham_dakshina, d.dakshina) else d.dakshina end
    from pooja_dakshina d where d.provider_id = p_provider and d.pooja_type = p_pooja
$$;

-- ---------------------------------------------------------------- chef menu catalogue
create table public.menu_categories (
  id uuid primary key default gen_random_uuid(),
  name_en text not null check (length(trim(name_en)) between 1 and 60),
  name_te text not null default '' check (length(name_te) <= 60),
  sort int not null default 0,
  active boolean not null default true
);

create table public.menu_items (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.menu_categories(id),
  name_en text not null check (length(trim(name_en)) between 1 and 60),
  name_te text not null default '' check (length(name_te) <= 60),
  diet text not null check (diet in ('satvik', 'veg', 'nonveg')),
  sort int not null default 0,
  active boolean not null default true
);
create index on public.menu_items (category_id);

-- satvik < veg < nonveg: a request shows items up to its food type.
create or replace function public.diet_rank(d text) returns int
language sql immutable as $$ select case d when 'satvik' then 0 when 'veg' then 1 when 'nonveg' then 2 end $$;

-- Items each chef can cook.
create table public.chef_menu (
  provider_id uuid not null references public.providers(id) on delete cascade,
  item_id uuid not null references public.menu_items(id) on delete cascade,
  primary key (provider_id, item_id)
);

-- Starter catalogue. English names are the Telugu names in English letters.
do $$
declare c uuid;
begin
  insert into menu_categories (name_en, name_te, sort) values ('Sweets', 'స్వీట్లు', 1) returning id into c;
  insert into menu_items (category_id, name_en, name_te, diet, sort) values
    (c, 'Bobbatlu', 'బొబ్బట్లు', 'satvik', 1), (c, 'Boorelu', 'బూరెలు', 'satvik', 2),
    (c, 'Ariselu', 'అరిసెలు', 'satvik', 3), (c, 'Laddu', 'లడ్డు', 'satvik', 4),
    (c, 'Kajjikayalu', 'కజ్జికాయలు', 'satvik', 5), (c, 'Pootharekulu', 'పూతరేకులు', 'satvik', 6),
    (c, 'Mysore Pak', 'మైసూర్ పాక్', 'satvik', 7), (c, 'Jangiri', 'జాంగ్రీ', 'satvik', 8),
    (c, 'Gulab Jamun', 'గులాబ్ జామూన్', 'satvik', 9), (c, 'Ravva Kesari', 'రవ్వ కేసరి', 'satvik', 10),
    (c, 'Sunnundalu', 'సున్నుండలు', 'satvik', 11);
  insert into menu_categories (name_en, name_te, sort) values ('Rice Items', 'అన్నం రకాలు', 2) returning id into c;
  insert into menu_items (category_id, name_en, name_te, diet, sort) values
    (c, 'Annam', 'అన్నం', 'satvik', 1), (c, 'Pulihora', 'పులిహోర', 'satvik', 2),
    (c, 'Nimmakaya Pulihora', 'నిమ్మకాయ పులిహోర', 'satvik', 3), (c, 'Kobbari Annam', 'కొబ్బరి అన్నం', 'satvik', 4),
    (c, 'Daddojanam', 'దద్దోజనం', 'satvik', 5), (c, 'Pongali', 'పొంగలి', 'satvik', 6),
    (c, 'Perugu', 'పెరుగు', 'satvik', 7), (c, 'Neyyi', 'నెయ్యి', 'satvik', 8),
    (c, 'Bagara Annam', 'బగారా అన్నం', 'veg', 9), (c, 'Veg Biryani', 'వెజ్ బిర్యానీ', 'veg', 10),
    (c, 'Tomato Annam', 'టమాటా అన్నం', 'veg', 11), (c, 'Pudina Annam', 'పుదీనా అన్నం', 'veg', 12);
  insert into menu_categories (name_en, name_te, sort) values ('Curries', 'కూరలు', 3) returning id into c;
  insert into menu_items (category_id, name_en, name_te, diet, sort) values
    (c, 'Vankaya Koora', 'వంకాయ కూర', 'satvik', 1), (c, 'Aratikaya Koora', 'అరటికాయ కూర', 'satvik', 2),
    (c, 'Dondakaya Koora', 'దొండకాయ కూర', 'satvik', 3), (c, 'Kanda Bachali Koora', 'కంద బచ్చలి కూర', 'satvik', 4),
    (c, 'Chikkudukaya Koora', 'చిక్కుడుకాయ కూర', 'satvik', 5), (c, 'Gutti Vankaya', 'గుత్తి వంకాయ', 'veg', 6),
    (c, 'Bangaladumpa Koora', 'బంగాళదుంప కూర', 'veg', 7), (c, 'Mixed Veg Koora', 'మిక్స్‌డ్ వెజ్ కూర', 'veg', 8),
    (c, 'Paneer Butter Masala', 'పనీర్ బటర్ మసాలా', 'veg', 9);
  insert into menu_categories (name_en, name_te, sort) values ('Dal / Pappu', 'పప్పు', 4) returning id into c;
  insert into menu_items (category_id, name_en, name_te, diet, sort) values
    (c, 'Mudda Pappu', 'ముద్ద పప్పు', 'satvik', 1), (c, 'Tomato Pappu', 'టమాటా పప్పు', 'satvik', 2),
    (c, 'Mamidikaya Pappu', 'మామిడికాయ పప్పు', 'satvik', 3), (c, 'Palakura Pappu', 'పాలకూర పప్పు', 'satvik', 4),
    (c, 'Dosakaya Pappu', 'దోసకాయ పప్పు', 'satvik', 5), (c, 'Gongura Pappu', 'గోంగూర పప్పు', 'veg', 6);
  insert into menu_categories (name_en, name_te, sort) values ('Sambar / Rasam', 'సాంబారు / చారు', 5) returning id into c;
  insert into menu_items (category_id, name_en, name_te, diet, sort) values
    (c, 'Sambar', 'సాంబారు', 'satvik', 1), (c, 'Charu', 'చారు', 'satvik', 2),
    (c, 'Miriyala Charu', 'మిరియాల చారు', 'satvik', 3), (c, 'Majjiga Pulusu', 'మజ్జిగ పులుసు', 'satvik', 4),
    (c, 'Gummadikaya Pulusu', 'గుమ్మడికాయ పులుసు', 'satvik', 5), (c, 'Ulavacharu', 'ఉలవచారు', 'veg', 6);
  insert into menu_categories (name_en, name_te, sort) values ('Fry Items', 'వేపుళ్ళు', 6) returning id into c;
  insert into menu_items (category_id, name_en, name_te, diet, sort) values
    (c, 'Bendakaya Vepudu', 'బెండకాయ వేపుడు', 'satvik', 1), (c, 'Dondakaya Vepudu', 'దొండకాయ వేపుడు', 'satvik', 2),
    (c, 'Aratikaya Vepudu', 'అరటికాయ వేపుడు', 'satvik', 3), (c, 'Bangaladumpa Vepudu', 'బంగాళదుంప వేపుడు', 'satvik', 4),
    (c, 'Kanda Vepudu', 'కంద వేపుడు', 'satvik', 5);
  insert into menu_categories (name_en, name_te, sort) values ('Pickles / Chutneys', 'పచ్చళ్ళు', 7) returning id into c;
  insert into menu_items (category_id, name_en, name_te, diet, sort) values
    (c, 'Kobbari Pachadi', 'కొబ్బరి పచ్చడి', 'satvik', 1), (c, 'Allam Pachadi', 'అల్లం పచ్చడి', 'satvik', 2),
    (c, 'Tomato Pachadi', 'టమాటా పచ్చడి', 'satvik', 3), (c, 'Perugu Pachadi', 'పెరుగు పచ్చడి', 'satvik', 4),
    (c, 'Avakaya', 'ఆవకాయ', 'veg', 5), (c, 'Gongura Pachadi', 'గోంగూర పచ్చడి', 'veg', 6),
    (c, 'Pandu Mirapakaya Pachadi', 'పండు మిరపకాయ పచ్చడి', 'veg', 7);
  insert into menu_categories (name_en, name_te, sort) values ('Snacks', 'చిరుతిళ్ళు', 8) returning id into c;
  insert into menu_items (category_id, name_en, name_te, diet, sort) values
    (c, 'Vadalu', 'వడలు', 'satvik', 1), (c, 'Aavadalu', 'ఆవడలు', 'satvik', 2),
    (c, 'Mirapakaya Bajji', 'మిరపకాయ బజ్జీ', 'satvik', 3), (c, 'Chekkalu', 'చెక్కలు', 'satvik', 4),
    (c, 'Janthikalu', 'జంతికలు', 'satvik', 5), (c, 'Appadalu', 'అప్పడాలు', 'satvik', 6),
    (c, 'Vadiyalu', 'వడియాలు', 'satvik', 7), (c, 'Punugulu', 'పునుగులు', 'veg', 8),
    (c, 'Samosa', 'సమోసా', 'veg', 9), (c, 'Ullipakodi', 'ఉల్లిపకోడి', 'veg', 10);
  insert into menu_categories (name_en, name_te, sort) values ('Prasadam', 'ప్రసాదం', 9) returning id into c;
  insert into menu_items (category_id, name_en, name_te, diet, sort) values
    (c, 'Chakkera Pongali', 'చక్కెర పొంగలి', 'satvik', 1), (c, 'Paramannam', 'పరమాన్నం', 'satvik', 2),
    (c, 'Panakam', 'పానకం', 'satvik', 3), (c, 'Vadapappu', 'వడపప్పు', 'satvik', 4),
    (c, 'Guggillu', 'గుగ్గిళ్ళు', 'satvik', 5);
  insert into menu_categories (name_en, name_te, sort) values ('Desserts', 'డెజర్ట్స్', 10) returning id into c;
  insert into menu_items (category_id, name_en, name_te, diet, sort) values
    (c, 'Semiya Payasam', 'సేమ్యా పాయసం', 'satvik', 1), (c, 'Saggubiyyam Payasam', 'సగ్గుబియ్యం పాయసం', 'satvik', 2),
    (c, 'Fruit Salad', 'ఫ్రూట్ సలాడ్', 'satvik', 3), (c, 'Kulfi', 'కుల్ఫీ', 'satvik', 4),
    (c, 'Double Ka Meetha', 'డబుల్ కా మీఠా', 'veg', 5), (c, 'Ice Cream', 'ఐస్ క్రీమ్', 'veg', 6);
  insert into menu_categories (name_en, name_te, sort) values ('Non-Veg', 'నాన్-వెజ్', 11) returning id into c;
  insert into menu_items (category_id, name_en, name_te, diet, sort) values
    (c, 'Chicken Biryani', 'చికెన్ బిర్యానీ', 'nonveg', 1), (c, 'Mutton Biryani', 'మటన్ బిర్యానీ', 'nonveg', 2),
    (c, 'Chicken Koora', 'చికెన్ కూర', 'nonveg', 3), (c, 'Mutton Koora', 'మటన్ కూర', 'nonveg', 4),
    (c, 'Natu Kodi Pulusu', 'నాటు కోడి పులుసు', 'nonveg', 5), (c, 'Chepala Pulusu', 'చేపల పులుసు', 'nonveg', 6),
    (c, 'Royyala Vepudu', 'రొయ్యల వేపుడు', 'nonveg', 7), (c, 'Chicken 65', 'చికెన్ 65', 'nonveg', 8),
    (c, 'Kodiguddu Koora', 'కోడిగుడ్డు కూర', 'nonveg', 9), (c, 'Gongura Mamsam', 'గోంగూర మాంసం', 'nonveg', 10);
end $$;

-- ---------------------------------------------------------------- notifications (in the app)
create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  kind text not null,           -- the app turns kind + params into text in the user's language
  params jsonb not null default '{}',
  ref_id uuid,
  read_at timestamptz,
  created_at timestamptz not null default now()
);
create index on public.notifications (user_id, created_at desc);

create or replace function public.notify(p_user uuid, p_kind text, p_params jsonb, p_ref uuid default null)
returns void language sql security definer set search_path = public as $$
  insert into notifications (user_id, kind, params, ref_id)
  select p_user, p_kind, coalesce(p_params, '{}'), p_ref where p_user is not null
$$;

create or replace function public.mark_notifications_read() returns void
language sql security definer set search_path = public as $$
  update notifications set read_at = now() where user_id = auth.uid() and read_at is null
$$;

-- ---------------------------------------------------------------- poojari booking
alter table public.booking_requests
  add column pooja_type text references public.pooja_types(key),
  add column extra_dakshina int not null default 0 check (extra_dakshina between 0 and 1000000),
  add column chef_request_id uuid,
  add column counted boolean not null default false;   -- added to the provider's completed count

-- Price is set by the booking function; fall back to the listing's fee.
create or replace function public.price_request() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.price is null then
    select base_fee into new.price from providers where id = new.provider_id;
  end if;
  return new;
end $$;

-- The family's own bookings within 3 hours of this time do not count.
create or replace function public.time_taken(p_provider uuid, p_slot timestamptz, p_customer uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from booking_requests b
     where b.provider_id = p_provider and b.status in ('pending', 'confirmed', 'won')
       and b.slot_start > p_slot - interval '3 hours' and b.slot_start < p_slot + interval '3 hours'
       and b.customer_id is distinct from p_customer)
$$;

drop function public.request_booking(uuid, timestamptz);
create function public.request_booking(p_provider uuid, p_slot timestamptz, p_pooja_type text default null)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  uid uuid := auth.uid();
  p providers;
  amount int;
begin
  if uid is null then raise exception 'Sign in to book.'; end if;
  select * into p from providers where id = p_provider and verified;
  if not found then raise exception 'This provider is not available.'; end if;
  if p.type = 'chef' then raise exception 'Chefs are booked through a cooking request.'; end if;
  if p_slot <= now() then raise exception 'Pick a future date and time.'; end if;
  if p_pooja_type is null then raise exception 'Choose the pooja.'; end if;
  amount := dakshina_for(p.id, p_pooja_type, p_slot);
  if amount is null then raise exception 'This poojari does not perform this pooja.'; end if;

  -- One booking at a time for this poojari: first come, first booked.
  perform pg_advisory_xact_lock(hashtext(p_provider::text));
  if exists (select 1 from provider_unavailable where provider_id = p.id and day = ist_day(p_slot)) then
    raise exception 'The poojari is not available on this date.';
  end if;
  if time_taken(p.id, p_slot, uid) then
    raise exception 'This time is already booked. Please choose another time.';
  end if;

  insert into booking_requests (provider_id, customer_id, slot_start, pooja_type, price)
  values (p.id, uid, p_slot, p_pooja_type, amount)
  on conflict (provider_id, slot_start, customer_id) do update
     set status = 'pending', pooja_type = excluded.pooja_type, price = excluded.price
   where booking_requests.status in ('cancelled', 'declined');
  perform notify(p.user_id, 'booking_new', jsonb_build_object('pooja', p_pooja_type, 'slot', p_slot));
  return jsonb_build_object('status', 'pending', 'price', amount);
end $$;

-- Times already taken, so the app can warn before sending (times only).
create or replace function public.taken_times(p_provider uuid) returns setof timestamptz
language sql stable security definer set search_path = public as $$
  select slot_start from booking_requests
   where provider_id = p_provider and status in ('pending', 'confirmed', 'won') and slot_start > now()
     and customer_id is distinct from auth.uid()
$$;

create or replace function public.respond_to_request(p_request uuid, p_accept boolean)
returns void language plpgsql security definer set search_path = public as $$
declare
  r app_rules;
  b booking_requests;
  pct int;
begin
  select * into r from app_rules;
  select br.* into b from booking_requests br where br.id = p_request and br.status = 'pending'
     and (br.provider_id = my_provider_id()
          -- admins answer for providers who do not use the app yet
          or (is_admin() and exists (select 1 from providers p where p.id = br.provider_id and p.user_id is null)))
  for update;
  if not found then raise exception 'Request not found or already answered.'; end if;
  pct := case (select type from providers where id = b.provider_id)
           when 'poojari' then r.poojari_commission_percent else r.standard_commission_percent end;
  update booking_requests
     set status = case when p_accept then 'confirmed' else 'declined' end,
         platform_commission = case when p_accept then floor(price * pct / 100.0)::int end,
         provider_payout = case when p_accept then price - floor(price * pct / 100.0)::int end
   where id = b.id;
  perform notify(b.customer_id, case when p_accept then 'booking_confirmed' else 'booking_declined' end,
                 jsonb_build_object('provider', (select display_name from providers where id = b.provider_id),
                                    'slot', b.slot_start), b.id);
end $$;

-- A gesture after booking. Private to the family, the poojari and admins;
-- never used for ranking or shown to other families.
create or replace function public.give_extra_dakshina(p_request uuid, p_amount int)
returns void language plpgsql security definer set search_path = public as $$
declare b booking_requests;
begin
  if coalesce(p_amount, -1) < 0 or p_amount > 100000 then raise exception 'Enter an amount up to ₹1,00,000.'; end if;
  update booking_requests br set extra_dakshina = p_amount
   where br.id = p_request and br.customer_id = auth.uid() and br.status in ('confirmed', 'won')
     and exists (select 1 from providers p where p.id = br.provider_id and p.type = 'poojari')
  returning * into b;
  if not found then raise exception 'Extra dakshina can be offered on a confirmed poojari booking.'; end if;
  if p_amount > 0 then
    perform notify((select user_id from providers where id = b.provider_id), 'extra_dakshina',
                   jsonb_build_object('amount', p_amount, 'slot', b.slot_start), b.id);
  end if;
end $$;

-- ---------------------------------------------------------------- reviews
create table public.reviews (
  booking_id uuid primary key references public.booking_requests(id) on delete cascade,
  provider_id uuid not null references public.providers(id) on delete cascade,
  customer_id uuid not null references public.profiles(id) on delete cascade,
  stars int not null check (stars between 1 and 5),
  comment text not null default '' check (length(comment) <= 500),
  created_at timestamptz not null default now()
);
create index on public.reviews (provider_id, created_at desc);

create or replace function public.add_review(p_booking uuid, p_stars int, p_comment text default '')
returns void language plpgsql security definer set search_path = public as $$
declare b booking_requests;
begin
  select * into b from booking_requests where id = p_booking and customer_id = auth.uid()
     and status in ('confirmed', 'won');
  if not found then raise exception 'You can rate only your own confirmed bookings.'; end if;
  if b.slot_start > now() then raise exception 'You can rate after the function.'; end if;
  if p_stars not between 1 and 5 then raise exception 'Choose 1 to 5 stars.'; end if;
  insert into reviews (booking_id, provider_id, customer_id, stars, comment)
  values (b.id, b.provider_id, b.customer_id, p_stars, left(trim(coalesce(p_comment, '')), 500))
  on conflict (booking_id) do update set stars = excluded.stars, comment = excluded.comment, created_at = now();
  update providers p set rating = s.avg, review_count = s.n
    from (select round(avg(stars), 1) as avg, count(*)::int as n from reviews where provider_id = b.provider_id) s
   where p.id = b.provider_id;
end $$;

-- ---------------------------------------------------------------- chef requests and quotes
create table public.chef_requests (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id) on delete cascade,
  food_type text not null check (food_type in ('satvik', 'veg', 'nonveg')),
  plates int not null check (plates between 10 and 10000),
  function_type text not null check (length(trim(function_type)) between 1 and 80),
  event_at timestamptz not null,
  locality text not null default '',
  notes text not null default '' check (length(notes) <= 1000),
  madi boolean not null default false,                -- cooking after bath, in madi
  naivedyam_first boolean not null default false,     -- offer naivedyam before serving
  deadline_hours int not null check (deadline_hours in (24, 48)),
  quote_deadline timestamptz not null,
  extended boolean not null default false,            -- the family may extend once
  status text not null default 'open' check (status in ('open', 'booked', 'cancelled', 'expired')),
  selected_quote_id uuid,
  booking_id uuid references public.booking_requests(id) on delete set null,
  from_booking_id uuid references public.booking_requests(id) on delete set null,   -- "Need a cook?" after a poojari booking
  created_at timestamptz not null default now()
);
create index on public.chef_requests (customer_id, created_at desc);
alter table public.booking_requests
  add constraint booking_requests_chef_request_fk foreign key (chef_request_id)
  references public.chef_requests(id) on delete set null;

create table public.chef_request_items (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.chef_requests(id) on delete cascade,
  item_id uuid references public.menu_items(id),
  custom_name text check (length(trim(custom_name)) between 1 and 80),
  check ((item_id is null) <> (custom_name is null))
);
create index on public.chef_request_items (request_id);

-- Only the chefs the family chose.
create table public.chef_request_invites (
  request_id uuid not null references public.chef_requests(id) on delete cascade,
  provider_id uuid not null references public.providers(id) on delete cascade,
  status text not null default 'invited' check (status in ('invited', 'declined', 'quoted', 'selected', 'not_selected')),
  created_at timestamptz not null default now(),
  primary key (request_id, provider_id)
);
create index on public.chef_request_invites (provider_id);

create table public.chef_quotes (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null,
  provider_id uuid not null,
  per_plate int not null check (per_plate between 1 and 100000),
  total int not null check (total > 0),
  groceries boolean not null default false,
  vessels boolean not null default false,
  serving_staff boolean not null default false,
  cleaning boolean not null default false,
  leaves_plates boolean not null default false,
  note text not null default '' check (length(note) <= 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (request_id, provider_id),
  foreign key (request_id, provider_id) references public.chef_request_invites(request_id, provider_id) on delete cascade
);

create or replace function public.min_per_plate(p_food text) returns int
language sql stable security definer set search_path = public as $$
  select case p_food when 'satvik' then min_plate_satvik when 'nonveg' then min_plate_nonveg else min_plate_veg end
    from app_rules
$$;

-- Chefs who can take this request: approved, cook this food type, enough
-- plates, free that day. matched = how many of the chosen items they cook.
create or replace function public.matching_chefs(p_food_type text, p_plates int, p_event_at timestamptz,
  p_items uuid[] default '{}')
returns table (provider_id uuid, matched int, total int, missing uuid[])
language sql stable security definer set search_path = public as $$
  select p.id,
         (select count(*)::int from unnest(coalesce(p_items, '{}')) i where exists
            (select 1 from chef_menu m where m.provider_id = p.id and m.item_id = i)),
         cardinality(coalesce(p_items, '{}')),
         coalesce((select array_agg(i) from unnest(coalesce(p_items, '{}')) i where not exists
            (select 1 from chef_menu m where m.provider_id = p.id and m.item_id = i)), '{}')
    from providers p
   where p.type = 'chef' and p.verified
     and p.max_plates >= p_plates
     and case p_food_type when 'satvik' then p.pure_satvik
                          when 'nonveg' then p.serves_nonveg
                          else p.serves_veg end
     and not exists (select 1 from provider_unavailable u where u.provider_id = p.id and u.day = ist_day(p_event_at))
     and not exists (select 1 from booking_requests b where b.provider_id = p.id
                       and b.status in ('pending', 'confirmed', 'won') and ist_day(b.slot_start) = ist_day(p_event_at))
   order by 2 desc, p.rating desc nulls last, p.completed_bookings desc
$$;

create or replace function public.create_chef_request(p_food_type text, p_plates int, p_function_type text,
  p_event_at timestamptz, p_locality text, p_notes text, p_madi boolean, p_naivedyam_first boolean,
  p_deadline_hours int, p_items uuid[], p_custom_items text[], p_chefs uuid[], p_from_booking uuid default null)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  uid uuid := auth.uid();
  new_id uuid;
  ok_chefs uuid[];
  chef uuid;
begin
  if uid is null then raise exception 'Sign in first.'; end if;
  if p_food_type not in ('satvik', 'veg', 'nonveg') then raise exception 'Choose the food type.'; end if;
  if coalesce(p_plates, 0) < 10 or p_plates > 10000 then raise exception 'Enter the number of plates (10 to 10,000).'; end if;
  if length(trim(coalesce(p_function_type, ''))) = 0 then raise exception 'Enter the function type.'; end if;
  if p_deadline_hours not in (24, 48) then raise exception 'Choose a 24 or 48 hour quote deadline.'; end if;
  if p_event_at <= now() + make_interval(hours => p_deadline_hours) then
    raise exception 'The quote deadline must end before the function. Choose a shorter deadline or a later date.';
  end if;
  if cardinality(coalesce(p_items, '{}')) + cardinality(coalesce(p_custom_items, '{}')) = 0 then
    raise exception 'Select at least one item.';
  end if;
  if cardinality(coalesce(p_items, '{}')) > 150 or cardinality(coalesce(p_custom_items, '{}')) > 20 then
    raise exception 'Too many items.';
  end if;
  if exists (select 1 from unnest(coalesce(p_items, '{}')) i
              where not exists (select 1 from menu_items m where m.id = i and m.active
                                  and diet_rank(m.diet) <= diet_rank(p_food_type))) then
    raise exception 'Some items do not suit the food type.';
  end if;
  if exists (select 1 from unnest(coalesce(p_custom_items, '{}')) c where length(trim(c)) not between 1 and 80) then
    raise exception 'Custom items must be 1 to 80 letters.';
  end if;
  if cardinality(coalesce(p_chefs, '{}')) = 0 then raise exception 'Select at least one chef.'; end if;
  if cardinality(p_chefs) > 20 then raise exception 'Select up to 20 chefs.'; end if;
  select array_agg(m.provider_id) into ok_chefs from matching_chefs(p_food_type, p_plates, p_event_at, p_items) m;
  if exists (select 1 from unnest(p_chefs) c where not c = any(coalesce(ok_chefs, '{}'))) then
    raise exception 'Some selected chefs are not available for this request.';
  end if;
  if (select count(*) from chef_requests where customer_id = uid and status = 'open') >= 5 then
    raise exception 'You already have 5 open cooking requests.';
  end if;

  insert into chef_requests (customer_id, food_type, plates, function_type, event_at, locality, notes, madi,
                             naivedyam_first, deadline_hours, quote_deadline, from_booking_id)
  values (uid, p_food_type, p_plates, trim(p_function_type), p_event_at, coalesce(p_locality, ''),
          left(coalesce(p_notes, ''), 1000),
          p_food_type = 'satvik' and coalesce(p_madi, false),
          p_food_type = 'satvik' and coalesce(p_naivedyam_first, false),
          p_deadline_hours, now() + make_interval(hours => p_deadline_hours),
          (select id from booking_requests where id = p_from_booking and customer_id = uid))
  returning id into new_id;
  insert into chef_request_items (request_id, item_id) select new_id, i from unnest(coalesce(p_items, '{}')) i;
  insert into chef_request_items (request_id, custom_name)
    select new_id, trim(c) from unnest(coalesce(p_custom_items, '{}')) c;
  foreach chef in array (select array_agg(distinct c) from unnest(p_chefs) c) loop
    insert into chef_request_invites (request_id, provider_id) values (new_id, chef);
    perform notify((select user_id from providers where id = chef), 'chef_request_new',
                   jsonb_build_object('function', trim(p_function_type), 'plates', p_plates, 'slot', p_event_at), new_id);
  end loop;
  return new_id;
end $$;

-- The listing that acts: my own, or (admins) a chef who has no app yet.
create or replace function public.acting_chef(p_provider uuid) returns uuid
language plpgsql stable security definer set search_path = public as $$
begin
  if p_provider is null or p_provider = my_provider_id() then return my_provider_id(); end if;
  if is_admin() and exists (select 1 from providers where id = p_provider and user_id is null) then
    return p_provider;
  end if;
  raise exception 'Not allowed.';
end $$;

create or replace function public.submit_quote(p_request uuid, p_per_plate int, p_groceries boolean,
  p_vessels boolean, p_serving_staff boolean, p_cleaning boolean, p_leaves_plates boolean,
  p_note text default '', p_provider uuid default null)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  chef uuid := acting_chef(p_provider);
  r chef_requests;
  inv chef_request_invites;
  minimum int;
  q uuid;
begin
  select * into r from chef_requests where id = p_request for update;
  select * into inv from chef_request_invites where request_id = p_request and provider_id = chef;
  if r.id is null or inv.request_id is null then raise exception 'You were not asked to quote on this request.'; end if;
  if r.status <> 'open' then raise exception 'This request is closed.'; end if;
  if inv.status not in ('invited', 'quoted') then raise exception 'You have declined this request.'; end if;
  if now() >= r.quote_deadline then raise exception 'The quote deadline has passed.'; end if;
  if r.food_type = 'satvik' and not (select pure_satvik from providers where id = chef) then
    raise exception 'Only Pure Satvik chefs can quote on this request.';
  end if;
  minimum := min_per_plate(r.food_type);
  if coalesce(p_per_plate, 0) < minimum then
    raise exception 'The minimum is % per plate for this food type. Please quote at least that.', inr(minimum);
  end if;
  insert into chef_quotes (request_id, provider_id, per_plate, total, groceries, vessels, serving_staff, cleaning,
                           leaves_plates, note)
  values (r.id, chef, p_per_plate, p_per_plate * r.plates, coalesce(p_groceries, false), coalesce(p_vessels, false),
          coalesce(p_serving_staff, false), coalesce(p_cleaning, false), coalesce(p_leaves_plates, false),
          left(trim(coalesce(p_note, '')), 500))
  on conflict (request_id, provider_id) do update
     set per_plate = excluded.per_plate, total = excluded.total, groceries = excluded.groceries,
         vessels = excluded.vessels, serving_staff = excluded.serving_staff, cleaning = excluded.cleaning,
         leaves_plates = excluded.leaves_plates, note = excluded.note, updated_at = now()
  returning id into q;
  update chef_request_invites set status = 'quoted' where request_id = r.id and provider_id = chef;
  perform notify(r.customer_id, 'quote_received',
                 jsonb_build_object('chef', (select display_name from providers where id = chef),
                                    'function', r.function_type), r.id);
  return q;
end $$;

create or replace function public.decline_chef_request(p_request uuid, p_provider uuid default null)
returns void language plpgsql security definer set search_path = public as $$
declare chef uuid := acting_chef(p_provider);
begin
  if not exists (select 1 from chef_requests where id = p_request and status = 'open') then
    raise exception 'This request is closed.';
  end if;
  update chef_request_invites set status = 'declined'
   where request_id = p_request and provider_id = chef and status in ('invited', 'quoted');
  if not found then raise exception 'You were not asked to quote on this request.'; end if;
  delete from chef_quotes where request_id = p_request and provider_id = chef;
end $$;

create or replace function public.extend_quote_deadline(p_request uuid)
returns timestamptz language plpgsql security definer set search_path = public as $$
declare
  r chef_requests;
  new_deadline timestamptz;
  chef uuid;
begin
  select * into r from chef_requests where id = p_request and customer_id = auth.uid() for update;
  if not found or r.status <> 'open' then raise exception 'This request is closed.'; end if;
  if r.extended then raise exception 'The deadline can be extended only once.'; end if;
  new_deadline := greatest(r.quote_deadline, now()) + make_interval(hours => r.deadline_hours);
  if new_deadline >= r.event_at then raise exception 'The deadline cannot go past the function.'; end if;
  update chef_requests set quote_deadline = new_deadline, extended = true where id = r.id;
  for chef in select p.user_id from chef_request_invites i join providers p on p.id = i.provider_id
               where i.request_id = r.id and i.status in ('invited', 'quoted') loop
    perform notify(chef, 'deadline_extended', jsonb_build_object('function', r.function_type, 'deadline', new_deadline), r.id);
  end loop;
  return new_deadline;
end $$;

-- The family chooses a quote: the request closes and becomes a confirmed booking.
create or replace function public.select_quote(p_quote uuid)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  q chef_quotes;
  r chef_requests;
  pct int;
  b uuid;
  inv record;
begin
  select * into q from chef_quotes where id = p_quote;
  if not found then raise exception 'Quote not found.'; end if;
  select * into r from chef_requests where id = q.request_id and customer_id = auth.uid() for update;
  if not found then raise exception 'Quote not found.'; end if;
  if r.status <> 'open' then raise exception 'This request is closed.'; end if;
  perform pg_advisory_xact_lock(hashtext(q.provider_id::text));
  if exists (select 1 from booking_requests where provider_id = q.provider_id
               and status in ('pending', 'confirmed', 'won') and ist_day(slot_start) = ist_day(r.event_at)) then
    raise exception 'This chef is no longer free on that date. Please choose another quote.';
  end if;
  select standard_commission_percent into pct from app_rules;
  insert into booking_requests (provider_id, customer_id, slot_start, status, price, platform_commission,
                                provider_payout, chef_request_id)
  values (q.provider_id, r.customer_id, r.event_at, 'confirmed', q.total, floor(q.total * pct / 100.0)::int,
          q.total - floor(q.total * pct / 100.0)::int, r.id)
  returning id into b;
  update chef_requests set status = 'booked', selected_quote_id = q.id, booking_id = b where id = r.id;
  for inv in select i.provider_id, i.status, p.user_id from chef_request_invites i
               join providers p on p.id = i.provider_id where i.request_id = r.id loop
    if inv.provider_id = q.provider_id then
      update chef_request_invites set status = 'selected' where request_id = r.id and provider_id = inv.provider_id;
      perform notify(inv.user_id, 'chef_selected',
                     jsonb_build_object('function', r.function_type, 'slot', r.event_at, 'total', q.total), r.id);
    elsif inv.status in ('invited', 'quoted') then
      update chef_request_invites set status = 'not_selected' where request_id = r.id and provider_id = inv.provider_id;
      perform notify(inv.user_id, 'chef_not_selected', jsonb_build_object('function', r.function_type), r.id);
    end if;
  end loop;
  return b;
end $$;

create or replace function public.cancel_chef_request(p_request uuid)
returns void language plpgsql security definer set search_path = public as $$
declare r chef_requests; chef uuid;
begin
  update chef_requests set status = 'cancelled'
   where id = p_request and customer_id = auth.uid() and status = 'open' returning * into r;
  if not found then raise exception 'This request is closed.'; end if;
  for chef in select p.user_id from chef_request_invites i join providers p on p.id = i.provider_id
               where i.request_id = r.id and i.status in ('invited', 'quoted') loop
    perform notify(chef, 'chef_request_cancelled', jsonb_build_object('function', r.function_type), r.id);
  end loop;
end $$;

-- What the app shows. Families see their own requests; chefs see requests
-- they were invited to (with their own invite status), never other chefs.
create view public.chef_request_view as
  select r.id, r.customer_id, r.food_type, r.plates, r.function_type, r.event_at, r.locality, r.notes,
         r.madi, r.naivedyam_first, r.deadline_hours, r.quote_deadline, r.extended, r.status,
         r.selected_quote_id, r.booking_id, r.from_booking_id, r.created_at,
         c.full_name as customer_name,
         r.customer_id = auth.uid() as i_am_customer,
         (select i.status from chef_request_invites i where i.request_id = r.id and i.provider_id = public.my_provider_id())
           as my_invite_status,
         case when r.customer_id = auth.uid() or public.is_admin()
              then (select count(*)::int from chef_request_invites i where i.request_id = r.id) end as invited_count
    from chef_requests r join profiles c on c.id = r.customer_id
   where r.customer_id = auth.uid() or public.is_admin()
      or exists (select 1 from chef_request_invites i where i.request_id = r.id and i.provider_id = public.my_provider_id());

-- ---------------------------------------------------------------- emergencies for chefs: rate per plate
create or replace function public.provider_emergency_price(p public.providers, p_guests int) returns int
language sql stable security definer set search_path = public as $$
  select case when p.type = 'chef' then p.emergency_plate_rate * p_guests else emergency_price(p.base_fee) end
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
  if p_type = 'chef' and coalesce(p_guests, 0) <= 0 then raise exception 'Enter the number of guests.'; end if;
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
  if p.type = 'chef' and p.max_plates is not null and e.guests > p.max_plates then
    raise exception 'This is more plates than your maximum.';
  end if;
  total := provider_emergency_price(p, e.guests);
  if e.max_budget is not null and total > e.max_budget then
    raise exception 'Your emergency price % is above this family''s budget of %.', inr(total), inr(e.max_budget);
  end if;
  -- Commission is a percentage of the total: poojaris 0% unless the super admin changes it.
  commission := floor(total * (case when p.type = 'poojari' then r.poojari_commission_percent
                                    else r.standard_commission_percent end) / 100.0)::int;
  update emergency_requests set status = 'accepted', provider_id = p.id, price = total,
         platform_commission = commission, provider_payout = total - commission, accepted_at = now()
   where id = e.id;
  perform notify(e.customer_id, 'emergency_accepted', jsonb_build_object('provider', p.display_name, 'price', total), e.id);
  return jsonb_build_object('price', total, 'payout', total - commission);
end $$;

create or replace function public.emergency_ready_counts()
returns table (type public.provider_type, ready int, from_price int)
language sql stable security definer set search_path = public as $$
  select type, count(*)::int,
         min(case when type = 'chef' then emergency_plate_rate else public.emergency_price(base_fee) end)
    from providers
   where verified and emergency_available and (type = 'poojari' or emergency_plate_rate is not null)
   group by type
$$;

drop view public.emergency_view;
create view public.emergency_view as
  select e.*, pr.display_name as provider_name,
         case when e.status = 'accepted' and (e.customer_id = auth.uid() or public.is_admin())
              then coalesce(v.phone, pp.phone) end as provider_phone,
         c.full_name as customer_name,
         case when e.status = 'accepted' and (e.provider_id = public.my_provider_id() or public.is_admin())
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

-- ---------------------------------------------------------------- bookings view (pooja, extra dakshina)
drop view public.booking_view;
create view public.booking_view as
  select r.id, r.provider_id, r.customer_id, r.slot_start, r.status, r.price,
         r.platform_commission, r.provider_payout, r.created_at,
         pr.display_name as provider_name, pr.type as provider_type,
         c.full_name as customer_name, c.locality as customer_locality,
         case when r.status in ('confirmed', 'won') or public.is_admin() then coalesce(v.phone, pp.phone) end as provider_phone,
         case when r.status in ('confirmed', 'won') or public.is_admin() then c.phone end as customer_phone,
         r.customer_id = auth.uid() as i_am_customer,
         pr.user_id is not null as provider_has_app,
         r.pooja_type, r.extra_dakshina, r.chef_request_id,
         exists (select 1 from reviews w where w.booking_id = r.id) as reviewed
    from booking_requests r
    join providers pr on pr.id = r.provider_id
    left join profiles pp on pp.id = pr.user_id
    left join provider_private v on v.provider_id = pr.id
    join profiles c on c.id = r.customer_id
   where r.customer_id = auth.uid() or r.provider_id = public.my_provider_id() or public.is_admin();

-- ---------------------------------------------------------------- scheduled work
-- Same name as before so the existing every-minute schedule keeps running.
create or replace function public.close_due_auctions() returns int
language plpgsql security definer set search_path = public as $$
begin
  update emergency_requests set status = 'expired' where status = 'open' and needed_at <= now();
  update chef_requests set status = 'expired' where status = 'open' and event_at <= now();
  -- Count finished bookings towards "functions done".
  with done as (
    update booking_requests set counted = true
     where not counted and status in ('confirmed', 'won') and slot_start < now()
    returning provider_id)
  update providers p set completed_bookings = p.completed_bookings + d.n
    from (select provider_id, count(*)::int as n from done group by provider_id) d
   where p.id = d.provider_id;
  return 0;
end $$;
-- Bookings already in the past were counted by hand.
update public.booking_requests set counted = true where slot_start < now();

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
    select 'emergency', e.id, pr.display_name, e.accepted_at, e.price, e.price,
           e.platform_commission, e.provider_payout
      from emergency_requests e join providers pr on pr.id = e.provider_id where e.status = 'accepted'
    union all
    select case when r.chef_request_id is not null then 'chef' else 'standard' end, r.id, pr.display_name,
           r.slot_start, r.price, r.price, r.platform_commission, r.provider_payout
      from booking_requests r join providers pr on pr.id = r.provider_id where r.status = 'confirmed'
    order by 4 desc;
end $$;

-- ---------------------------------------------------------------- security
alter table public.provider_unavailable enable row level security;
alter table public.provider_work_photos enable row level security;
alter table public.pooja_types enable row level security;
alter table public.pooja_dakshina enable row level security;
alter table public.muhurtham_days enable row level security;
alter table public.menu_categories enable row level security;
alter table public.menu_items enable row level security;
alter table public.chef_menu enable row level security;
alter table public.notifications enable row level security;
alter table public.reviews enable row level security;
alter table public.chef_requests enable row level security;
alter table public.chef_request_items enable row level security;
alter table public.chef_request_invites enable row level security;
alter table public.chef_quotes enable row level security;

-- Public lists; each provider edits only their own (admins: anyone's).
create policy "readable" on public.provider_unavailable for select using (true);
create policy "own dates" on public.provider_unavailable for all
  using (provider_id = public.my_provider_id() or public.is_admin())
  with check (provider_id = public.my_provider_id() or public.is_admin());
create policy "readable" on public.provider_work_photos for select using (true);
create policy "own photos" on public.provider_work_photos for insert
  with check (provider_id = public.my_provider_id() or public.is_admin());
create policy "remove own photos" on public.provider_work_photos for delete
  using (provider_id = public.my_provider_id() or public.is_admin());
create policy "readable" on public.pooja_types for select using (true);
create policy "readable" on public.pooja_dakshina for select using (true);
create policy "own dakshina" on public.pooja_dakshina for all
  using (provider_id = public.my_provider_id() or public.is_admin())
  with check ((provider_id = public.my_provider_id() or public.is_admin())
              and exists (select 1 from public.providers p where p.id = provider_id and p.type = 'poojari'));
create policy "readable" on public.muhurtham_days for select using (true);
create policy "admins set muhurtham days" on public.muhurtham_days for all
  using (public.is_admin()) with check (public.is_admin());
create policy "readable" on public.menu_categories for select using (true);
create policy "admins edit" on public.menu_categories for all using (public.is_admin()) with check (public.is_admin());
create policy "readable" on public.menu_items for select using (true);
create policy "admins edit" on public.menu_items for all using (public.is_admin()) with check (public.is_admin());
create policy "readable" on public.chef_menu for select using (true);
create policy "own menu" on public.chef_menu for all
  using (provider_id = public.my_provider_id() or public.is_admin())
  with check ((provider_id = public.my_provider_id() or public.is_admin())
              and exists (select 1 from public.providers p where p.id = provider_id and p.type = 'chef'));
create policy "own notifications" on public.notifications for select using (user_id = auth.uid());
create policy "readable" on public.reviews for select using (true);

-- Helpers that read without RLS, so the policies below do not loop.
create or replace function public.invited_to(p_request uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from chef_request_invites where request_id = p_request and provider_id = my_provider_id())
$$;
create or replace function public.owns_request(p_request uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from chef_requests where id = p_request and customer_id = auth.uid())
$$;

create policy "family, invited chefs, admins" on public.chef_requests for select using (
  customer_id = auth.uid() or public.is_admin() or public.invited_to(id));
create policy "same as the request" on public.chef_request_items for select using (
  public.owns_request(request_id) or public.is_admin() or public.invited_to(request_id));
create policy "family, the chef, admins" on public.chef_request_invites for select using (
  provider_id = public.my_provider_id() or public.is_admin() or public.owns_request(request_id));
-- Sealed quotes: a chef sees only their own; the family sees all of theirs.
create policy "sealed" on public.chef_quotes for select using (
  provider_id = public.my_provider_id() or public.is_admin() or public.owns_request(request_id));

-- Families' names on reviews stay private.
revoke all on public.reviews from anon, authenticated;
grant select (booking_id, provider_id, stars, comment, created_at) on public.reviews to anon, authenticated;
revoke insert, update, delete on public.pooja_types, public.notifications, public.chef_requests,
  public.chef_request_items, public.chef_request_invites, public.chef_quotes from anon, authenticated;
revoke all on public.provider_unavailable, public.provider_work_photos, public.pooja_dakshina, public.muhurtham_days,
  public.menu_categories, public.menu_items, public.chef_menu from anon;
grant select on public.provider_unavailable, public.provider_work_photos, public.pooja_dakshina, public.muhurtham_days,
  public.menu_categories, public.menu_items, public.chef_menu to anon;

revoke all on public.booking_view, public.emergency_view, public.chef_request_view from anon;
grant select on public.booking_view, public.emergency_view, public.chef_request_view to authenticated;

revoke all on function public.notify(uuid, text, jsonb, uuid) from public, anon, authenticated;
revoke all on function public.close_due_auctions() from public, anon, authenticated;
revoke all on function public.time_taken(uuid, timestamptz, uuid) from public, anon, authenticated;
revoke all on function public.acting_chef(uuid) from public, anon, authenticated;
grant execute on function public.request_booking(uuid, timestamptz, text), public.taken_times(uuid),
  public.respond_to_request(uuid, boolean), public.give_extra_dakshina(uuid, int),
  public.add_review(uuid, int, text), public.mark_notifications_read(), public.dakshina_for(uuid, text, timestamptz),
  public.min_per_plate(text), public.matching_chefs(text, int, timestamptz, uuid[]),
  public.create_chef_request(text, int, text, timestamptz, text, text, boolean, boolean, int, uuid[], text[], uuid[], uuid),
  public.submit_quote(uuid, int, boolean, boolean, boolean, boolean, boolean, text, uuid),
  public.decline_chef_request(uuid, uuid), public.extend_quote_deadline(uuid), public.select_quote(uuid),
  public.cancel_chef_request(uuid), public.create_emergency(public.provider_type, text, timestamptz, text, int, int, text),
  public.accept_emergency(uuid), public.emergency_ready_counts(), public.admin_earnings() to authenticated;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.chef_requests, public.chef_request_invites,
      public.chef_quotes, public.notifications;
  end if;
end $$;
