# Shubhakaryam – Book Pujari & Chefs

Flutter app (Android first), launching in Kadapa.

Mobile app for booking poojaris and chefs.

- **Poojaris** set their own dakshina for each pooja when they register, and
  change it later from the Work tab. They also set their own higher "muhurtham
  day" dakshina, the days it applies, and their own emergency dakshina. Nobody
  else can change these, not even the super admin, and there is no commission
  on poojaris. Families see one amount and book: first come, first booked.
  After booking, a family may give extra dakshina; only they and the poojari see it.
- **Ask all poojaris** (the Ask tab): a family not sure whom to choose posts one
  pooja, date and area. Every free poojari who does that pooja gets it and
  replies with his dakshina within 12 hours. Only the family sees the replies;
  no poojari sees another's. The family picks one, which books him.
- **Chefs** are booked through a cooking request: the family picks the food
  type, the menu, plates, date and place, then chooses which matching chefs to
  ask. Only those chefs see the request; each sends a sealed price per plate.
  The family compares the quotes and selects one. Commission: the price of 5
  plates in every 100 (5%); 8% on chef emergency bookings.
- **Phone numbers**: a family never sees a poojari's or chef's number in the
  app, and a chef never sees the family's. A poojari sees the family's number
  once booked. Families and chefs use "Call Shubhakaryam"; if a poojari does not
  respond, staff give the family his number. Phone numbers, emails and links
  are refused in notes, quotes and replies.

There is no bidding. Old bidding data is kept (archived), not deleted.

## Run it

Demo mode (sample data, no sign-in). In Account → "Demo: view the app as" you
can switch between a family, a poojari, two chefs, an admin and the super admin:

```bash
flutter pub get
flutter run
```

Live mode, connected to Supabase (see "Backend setup" below):

```bash
flutter run --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_YOUR_KEY
```

Tests:

```bash
flutter test
supabase/tests/run_local.sh   # database rules, needs a local Postgres
```

## Backend setup (Supabase)

1. Create a project at supabase.com (choose the Mumbai region for India).
2. Open SQL Editor and run every file in `supabase/migrations/` in name order
   (or `supabase db push` with the Supabase CLI).
3. Authentication → Sign In / Providers → Phone: turn it on and connect an SMS
   provider. Indian SMS needs DLT registration of your sender ID and OTP
   template. For development, add test phone numbers with fixed codes there
   instead.
4. Integrations → Cron: make sure `pg_cron` is enabled; the migration schedules
   `close_due_auctions()` every minute (it now expires old emergency and
   cooking requests and counts finished bookings) (re-run that part of the migration if
   you enable it afterwards).
5. Make yourself super admin after signing in once in the app (SQL Editor):
   `update profiles set role = 'super_admin' where phone = '+91XXXXXXXXXX';`
   From then on, everything is done in the app's Admin tab: approve providers,
   edit the menu catalogue, change rates and rules, and
   make other people admins.
6. Optional: pass your support number at build time with
   `--dart-define=SUPPORT_PHONE=+91...` (shown in Account → Help).

Never put the secret (service role) key in the app; only the publishable key.

## Who can do what

| Role | Can |
|---|---|
| Customer | Book poojaris, send cooking requests and pick a quote, post emergency requests, give extra dakshina, rate after the function |
| Poojari | Set his own dakshina per pooja, muhurtham-day dakshina and days, emergency dakshina and unavailable dates; answer bookings, reply to "ask all poojaris" requests, accept emergency jobs |
| Chef | Tick menu items, set maximum plates, food types (Pure Satvik), unavailable dates, work photos, emergency rate per plate; quote on requests they are invited to, or decline |
| Admin | Approve or suspend providers, edit the menu catalogue, quote and answer for providers without the app, confirm a function is done (for referral rewards), see earnings |
| Super admin | Everything, plus: change all rates (minimum per plate, chef commissions), a chef's basic rate, anyone's role. Never a poojari's dakshina |

Turning on Pure Satvik sends an approved chef back for a quick review.

## Emergency bookings

For needs within the emergency window (default 48 hours). The family posts the
occasion, time, area, guests and an optional maximum budget. Every verified
provider of that type who has "Available for emergencies" on sees it; the first
to accept gets it. Poojari: his own emergency dakshina (he must set one to
accept). Chef: their emergency rate per plate × plates. Commission: none on
poojaris; 8% on chef emergencies. A poojari sees the family's number after
accepting; the family calls Shubhakaryam. Requests not taken in time expire.

## Telugu and English

- The first screen asks for the language: తెలుగు or English. It is saved on the
  phone and, at sign-up, on the profile (`profiles.language`). There is no switch
  later; signing in on a new phone uses the profile's language.
- All text lives in `tool/strings.py` (English and Telugu side by side). After
  changing it run:

  ```
  python3 tool/strings.py && flutter gen-l10n
  ```

- Server messages stay in English and are translated in the app
  (`localizeMessage` in `lib/l10n/l10n.dart`). Area names are stored in English
  and shown in Telugu.

## Provider photos

- Providers must add a face photo (camera or gallery) and an ID proof to register.
  The photo is shown on every list, on the provider's page (tap for full screen),
  on bookings and on accepted emergency requests, so families recognise who is coming.
- Photos go to the public `provider-photos` bucket (2 MB, JPG/PNG/WebP, each
  provider writes only their own folder). ID proofs stay in the private `id-proofs` bucket.
- Admins see a large photo next to "View ID proof" to check they match.
- A new photo or ID on an approved listing sends it back for review (database rule).
- The demo pictures in `assets/demo/` are drawings, not real people.

## Referrals: register a poojari or chef, earn a reward

- Anyone signed in can register a poojari or chef they know (Account → "Earn ₹100").
  They enter the provider's name, **mobile number**, photo, ID proof and **location
  taken with the phone's GPS at the provider's home**, and tick that the provider agreed.
- Reward amounts are set by the super admin in Rates & rules (poojari ₹100, chef ₹100
  to start; 0 turns it off). The amount is fixed when the person is registered.
- A reward is **earned only after that provider's first function is done**: the
  family taps "Function done" on the booking after its time, or an admin confirms
  it by phone (Admin → Referrals → "Function done?"). It is checked every 15 minutes
  (`award_referrals`) and right after "Function done" (`mark_function_done`).
- There is no payment gateway yet: the super admin sends the money by UPI to the
  referrer's UPI ID (shown in Admin → Referrals) and taps "Mark paid".
- Fraud checks: valid 10-digit number, each number registered once, not your own
  number (also cancelled if you later sign in with it), up to 10 a day, files must be
  your own uploads, location must be in India. Admins see a warning for a fake-GPS app,
  a location far from Kadapa, or another listing within 100 m.
- Before approving a referred listing, an admin must **call the provider** and confirm
  they agreed ("I called, they agreed").
- A referred provider does not need the app. Their booking requests appear in
  Admin → Providers under "Answer for providers without the app"; staff call them and
  accept or decline for them. When the provider signs in with that number, the listing
  becomes theirs (`claim_my_listing`).

## Location

- Every listing needs a location before approval (self-registered too). It is taken
  from the phone's GPS; a fake-GPS app is refused.
- Phone numbers and locations are kept in `provider_private`, readable only by admins,
  the provider and the person who registered them. Families never see them.
- A new location on an approved listing sends it back for review.

## How the rules are enforced

Everything about money and booking rules runs inside the database, so a modified app
cannot cheat:

| Rule | Where |
|---|---|
| Only the poojari sets his dakshina, muhurtham days and emergency dakshina; admins cannot | `may_set_dakshina()`, `pooja_dakshina` / `provider_muhurtham_days` policies, `guard_provider` |
| Dakshina comes from the poojari's list (his muhurtham dakshina on his marked days); unavailable dates and times already booked within 3 h are refused | `request_booking()` |
| Ask all poojaris: matching free poojaris only, 12 h replies, sealed replies, at most 3 open requests; choosing books that poojari | `create_poojari_request()`, `reply_poojari_request()`, `select_poojari_reply()` |
| No phone numbers, emails or links in notes, quotes and replies | `guard_text` triggers (`no_contact_info()`) |
| Referral reward only after the function is done | `mark_function_done()`, `award_referrals()` |
| Extra dakshina only on your own confirmed poojari booking; never counted for commission or ranking | `give_extra_dakshina()` |
| Only chefs who match (food type, plates, free that day) can be asked; at most 20 | `matching_chefs()`, `create_chef_request()` |
| Sealed quotes: a chef sees only their own quote; the family sees all | `chef_quotes` policies |
| Quotes below the admin minimum per plate, or after the deadline, are refused | `submit_quote()` |
| Deadline extended once; selecting a quote books that chef and tells the others | `extend_quote_deadline()`, `select_quote()` |
| Reviews only by the family, after the function, once per booking | `add_review()` |
| Providers cannot verify themselves or change ratings | `guard_provider` trigger |
| Earnings visible to admins only | `admin_earnings()` |
| Emergency window, budget check, first-to-accept, commission (0 poojari, 8% chef) | `create_emergency()`, `accept_emergency()` |
| Only the super admin sets chef rates, rules and roles; never poojari commission | `guard_provider`, `guard_profile`, `app_rules` policy and checks |
| Families never get a provider's number; chefs never get the family's; a poojari gets it once booked | `booking_view`, `emergency_view` |

The numbers live in the `app_rules` table and are edited in Admin → Rates & rules, without an app update.

## Layout

| Path | What it holds |
|---|---|
| `lib/logic/` | Rates and commission split (same as the database, for instant feedback) |
| `lib/data/booking_repository.dart` | Repository interface |
| `lib/data/mock_repository.dart` | Demo implementation with sample data |
| `lib/data/supabase_repository.dart` | Live implementation with realtime updates |
| `lib/screens/` | Login, Explore, provider page (dakshina / menu), Book a Chef (4 steps, quotes), Emergency, Bookings, Work, Admin, Account, Register |
| `supabase/migrations/` | Database schema, rules and security |
| `supabase/tests/` | Database rule tests |
| `test/` | Dart rule tests and widget tests: booking a poojari, the chef quote flow, asking all poojaris |

## Publishing to Google Play and the App Store

Everything the stores require is in the project; what only you can supply is
marked **FILL IN**. Start with `store/FILL_IN_CHECKLIST.md`, and run
`python3 tool/check_release.py` to see what is left.

- **Terms and Privacy Policy**: `assets/legal/terms.md` and `privacy.md` (drafts:
  have a lawyer read them). Your name, address, email, phone and Grievance
  Officer go in `assets/legal/details.json`. The app shows them (Account → Help,
  and on the sign-in screen) and everyone must agree once before using the app
  (`profiles.terms_version`). Poojaris and chefs also agree when they list
  themselves. When you change the text, raise `version` in details.json and
  `termsVersion` in `lib/config.dart` together: everyone is asked to agree again.
- **Web pages** the stores link to (privacy policy, account deletion, support):
  `python3 tool/legal_site.py` writes them to `docs/`. Publish that folder, for
  example with GitHub Pages (Settings → Pages → branch `main`, folder `/docs`).
- **Account deletion**: Account → Delete my account (type DELETE to confirm).
  `delete_my_account()` removes the login, profile, listing, photos, ID proof,
  bookings and notifications; upcoming bookings are cancelled and the other side
  is told. The only super admin cannot delete themselves.
- **Store listing and forms**: `store/PLAY_STORE.md` (listing in English and
  Telugu, data safety, content rating, app access) and `store/APP_STORE.md`
  (privacy labels, age rating, review notes, export compliance).
- **Graphics**: `python3 tool/make_icons.py` draws the diya icon for Android,
  iOS and the stores, and the Play feature graphic (`store/graphics/`).
  Screenshots are in `store/screenshots/` (Play 1080×2160, iPhone 6.9" 1290×2796,
  English and Telugu).
- **iOS**: Info.plist has the camera, photos and location reasons and declares
  no non-exempt encryption. The app is iPhone-only.

### Release signing (Android)

Create an upload key once and keep a backup of it and its passwords:

```bash
keytool -genkey -v -keystore ~/shubhakaryam-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Copy `android/key.properties.example` to `android/key.properties` and fill it in
(it is git-ignored). Then build:

```bash
flutter build appbundle --release --dart-define=SUPABASE_URL=https://xyz.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_... --dart-define=SUPPORT_PHONE=+91...
```

Without `key.properties` a release build is debug-signed, which Play rejects.

## Not done yet

- Payments (Razorpay Route to split each payment) and the 20% hold deposit.
- A native Telugu speaker should review the wording in `tool/strings.py`.
- In-app calls without showing numbers (a paid masked-number service such as
  Exotel, or a free call-back request). Now: "Call Shubhakaryam".
- Push notifications to the phone (now: in-app notifications under the bell) and an SMS
  to a referred provider telling them they were registered.
- Paying referral rewards automatically (now: UPI by hand, then "Mark paid").
- Chef bidding open to everyone (a possible later change, depending on how families respond).

## Muhurtham days

The admin-wide `muhurtham_days` table from earlier migrations is no longer used
(read-only, kept). Each poojari now marks his own days in `provider_muhurtham_days`.

## Old bidding data

The migration `20261208000000_dakshina_and_chef_quotes.sql` stops bidding but
deletes nothing: open auctions are marked cancelled, slot requests that were
waiting in an auction go back to pending, and every old auction and bid stays
in the database. To see what exists (SQL Editor):

```sql
select status, count(*) from auctions group by status;
select count(*) as bids from bids;
```
