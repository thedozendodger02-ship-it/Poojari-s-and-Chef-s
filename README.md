# Shubhakaryam – Book Pujari & Chefs

Flutter app (Android first), launching in Kadapa.

Mobile app for booking poojaris and chefs.

- **Poojaris** have a fixed dakshina for each pooja (and optionally a higher
  "muhurtham day" dakshina on busy auspicious days the admins mark). Families
  see one amount and book: first come, first booked. After booking, a family
  may give extra dakshina; only they and the poojari see it.
- **Chefs** are booked through a cooking request: the family picks the food
  type, the menu, plates, date and place, then chooses which matching chefs to
  ask. Only those chefs see the request; each sends a sealed price per plate.
  The family compares the quotes and selects one.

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
   edit the menu catalogue and muhurtham days, change rates and rules, and
   make other people admins.
6. Optional: pass your support number at build time with
   `--dart-define=SUPPORT_PHONE=+91...` (shown in Account → Help).

Never put the secret (service role) key in the app; only the publishable key.

## Who can do what

| Role | Can |
|---|---|
| Customer | Book poojaris, send cooking requests and pick a quote, post emergency requests, give extra dakshina, rate after the function |
| Poojari | Set dakshina per pooja and unavailable dates, answer bookings, accept emergency jobs |
| Chef | Tick menu items, set maximum plates, food types (Pure Satvik), unavailable dates, work photos, emergency rate per plate; quote on requests they are invited to, or decline |
| Admin | Approve or suspend providers, edit the menu catalogue and muhurtham days, quote and answer for providers without the app, see earnings |
| Super admin | Everything, plus: change all rates (minimum per plate, commissions), change anyone's role |

Turning on Pure Satvik sends an approved chef back for a quick review.

## Emergency bookings

For needs within the emergency window (default 48 hours). The family posts the
occasion, time, area, guests and an optional maximum budget. Every verified
provider of that type who has "Available for emergencies" on sees it; the first
to accept gets it. Poojari: basic dakshina + emergency surcharge (default 30%).
Chef: their emergency rate per plate × plates. Commission: dakshina 0% by
default; chef bookings use the chef commission (default 0%). Phone numbers are
exchanged only after acceptance. Requests not taken in time expire.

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
- A reward is **earned only after that provider's first booking has taken place**
  (a confirmed or won booking, or an accepted emergency, whose time has passed).
  It is checked every 15 minutes (`award_referrals`).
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
| Dakshina comes from the poojari's list (muhurtham dakshina on marked days); unavailable dates and times already booked within 3 h are refused | `request_booking()` |
| Extra dakshina only on your own confirmed poojari booking; never counted for commission or ranking | `give_extra_dakshina()` |
| Only chefs who match (food type, plates, free that day) can be asked; at most 20 | `matching_chefs()`, `create_chef_request()` |
| Sealed quotes: a chef sees only their own quote; the family sees all | `chef_quotes` policies |
| Quotes below the admin minimum per plate, or after the deadline, are refused | `submit_quote()` |
| Deadline extended once; selecting a quote books that chef and tells the others | `extend_quote_deadline()`, `select_quote()` |
| Reviews only by the family, after the function, once per booking | `add_review()` |
| Providers cannot verify themselves or change ratings | `guard_provider` trigger |
| Earnings visible to admins only | `admin_earnings()` |
| Emergency window, budget check, first-to-accept, surcharge split | `create_emergency()`, `accept_emergency()` |
| Only the super admin sets prices, rates and roles | `guard_provider`, `guard_profile`, `app_rules` policy |
| Phone numbers shared only after confirmation | `booking_view`, `emergency_view` |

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
| `test/` | Dart rule tests and widget tests of booking a poojari and the chef quote flow |

## Not done yet

- Payments (Razorpay Route to split each payment) and the 20% hold deposit.
- A native Telugu speaker should review the wording in `tool/strings.py`.
- Push notifications to the phone (now: in-app notifications under the bell) and an SMS
  to a referred provider telling them they were registered.
- Paying referral rewards automatically (now: UPI by hand, then "Mark paid").
- Chef bidding open to everyone (a possible later change, depending on how families respond).

## Old bidding data

The migration `20261208000000_dakshina_and_chef_quotes.sql` stops bidding but
deletes nothing: open auctions are marked cancelled, slot requests that were
waiting in an auction go back to pending, and every old auction and bid stays
in the database. To see what exists (SQL Editor):

```sql
select status, count(*) from auctions group by status;
select count(*) as bids from bids;
```
