# Shubhakaryam – Book Pujari & Chefs

Flutter app (Android first), launching in Kadapa.

Mobile app for booking poojaris and chefs. When a provider is in high demand
for a date, the slot is auctioned; the platform keeps 50% of the amount bid
above the provider's base fee.

## Run it

Demo mode (sample data, no sign-in):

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
2. Open SQL Editor, paste `supabase/migrations/20261206000000_init.sql` and run it
   (or `supabase db push` with the Supabase CLI).
3. Authentication → Sign In / Providers → Phone: turn it on and connect an SMS
   provider. Indian SMS needs DLT registration of your sender ID and OTP
   template. For development, add test phone numbers with fixed codes there
   instead.
4. Integrations → Cron: make sure `pg_cron` is enabled; the migration schedules
   `close_due_auctions()` every minute (re-run that part of the migration if
   you enable it afterwards).
5. Make yourself admin after signing in once in the app:
   `update profiles set role = 'admin' where phone = '+91XXXXXXXXXX';`
6. Verify new providers from the Table Editor: set `providers.verified = true`.

Never put the secret (service role) key in the app; only the publishable key.

## How the rules are enforced

Everything about money and bidding runs inside the database, so a modified app
cannot cheat:

| Rule | Where |
|---|---|
| 3+ requests for one provider and slot open an auction, closing 24 h before the slot | `request_booking()` |
| Only families who requested the slot can bid; ₹250 minimum raise; bids over 3× are rejected | `place_bid()` |
| A bid in the last 5 minutes extends the close by 5 minutes | `place_bid()` |
| On close: winner set, platform takes 50% of (winning bid − base fee) | `close_due_auctions()` |
| Rival bidders shown only as "Family in (area)" | `auction_bids` view |
| Providers cannot verify themselves or change ratings | `guard_provider` trigger |
| Earnings visible to admins only | `admin_earnings()` |

The numbers live in the `app_rules` table, so you can change them without an app update.

## Layout

| Path | What it holds |
|---|---|
| `lib/logic/` | Commission split and bidding rules (same as the database, for instant feedback) |
| `lib/data/booking_repository.dart` | Repository interface + demo implementation with sample data |
| `lib/data/supabase_repository.dart` | Live implementation with realtime auction updates |
| `lib/screens/` | Login, Explore, provider detail / bidding, My bids, Register, Earnings (admins) |
| `supabase/migrations/` | Database schema, rules and security |
| `supabase/tests/` | Database rule tests |
| `test/` | Dart rule tests and a widget test of the bidding flow |

## Not done yet

- Payments (Razorpay Route to split each payment) and the 20% hold deposit.
- ID proof upload in the Register screen (the storage bucket and its access rules exist).
- Provider-side screens: incoming requests to accept or decline (`respond_to_request()` exists).
- Admin screen to verify providers (done in the Supabase dashboard for now).
- Telugu translation.
