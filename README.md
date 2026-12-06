# Shubhakaryam – Book Pujari & Chefs

Flutter app (Android first), launching in Kadapa.

Mobile app for booking poojaris and chefs. When a provider is in high demand
for a date, the slot is auctioned; the platform keeps 50% of the amount bid
above the provider's base fee.

## Run it

```bash
flutter pub get
flutter run          # with an Android emulator or phone connected
flutter test
```

## Layout

| Path | What it holds |
|---|---|
| `lib/logic/commission.dart` | The 50/50 split of the extra over base fee |
| `lib/logic/auction_rules.dart` | Demand trigger (3+ requests), ₹250 minimum raise, 5-minute anti-sniping extension, 20% hold deposit, ₹ formatting |
| `lib/data/booking_repository.dart` | `BookingRepository` interface + `MockBookingRepository` (sample data, simulated rival bids) |
| `lib/screens/` | Explore, provider detail / bidding, My bids, Register, Earnings (admin) |
| `test/` | Rule tests and a widget test of the bidding flow |

## Next steps

1. Backend: implement `BookingRepository` on Supabase or Firebase (phone OTP
   login, realtime bids). Bid validation and auction closing must run on the
   server with the same rules as `auction_rules.dart`.
2. Payments: Razorpay Route to split each payment between platform and provider.
3. ID proof upload and an admin web panel to verify providers.
