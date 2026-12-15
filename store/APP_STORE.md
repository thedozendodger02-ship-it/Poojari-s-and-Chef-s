# App Store Connect – everything to fill in

Bundle id: `com.shubhakaryam.app` · Version `1.0.0`, build `1` (from `pubspec.yaml`)
Anything marked **FILL IN** is yours to supply (see `store/FILL_IN_CHECKLIST.md`).

Already done in the project:
- `ios/Runner/Info.plist`: camera, photo library and location ("when in use") reasons;
  `ITSAppUsesNonExemptEncryption = false` (the app only uses HTTPS, so it is exempt).
- Devices: **iPhone only** (`TARGETED_DEVICE_FAMILY = 1`), so no iPad screenshots are needed.
- In-app account deletion (Account → Delete my account) – required by guideline 5.1.1(v).
- Terms and privacy policy shown in the app and accepted at first sign-in.
- Sign-in is by phone number only (no Google/Facebook login), so "Sign in with Apple" is not required (guideline 4.8).

---

## 1. App information
- **Name** (max 30): `Shubhakaryam – Pujari & Chefs`
- **Subtitle** (max 30): `Poojas & functions in Kadapa` (28)
- **Primary category:** Lifestyle · **Secondary:** Food & Drink
- **Content rights:** No third-party content.
- **Age rating questionnaire:** answer **None / No** to every item (no violence, mature
  themes, gambling, contests, unrestricted web access, user-generated content shown publicly,
  medical info). Result: **4+**. The terms still require users to be 18+.

## 2. Version page
- **Promotional text** (max 170): `Book a poojari or chef in minutes. Not sure whom to choose? Ask all poojaris and pick from their replies.`
- **Description** (max 4000): use the same text as the Play full description in `store/PLAY_STORE.md`.
- **Keywords** (max 100, commas, no spaces):
  `poojari,pujari,purohit,chef,catering,pooja,homam,vratham,griha pravesam,kadapa,telugu,function`
  (98)
- **Support URL:** `<your website>/index.html` (**FILL IN**)
- **Marketing URL:** optional
- **Copyright:** `2026 FILL IN: your legal name or business name`
- **Screenshots, 6.9" iPhone** (1290×2796): `store/screenshots/appstore_6.9/en/*.png`
  (Telugu set in `…/te/` if you add a Telugu localization – App Store has no Telugu
  storefront language, so use the English set for "English (India)" or "English (U.S.)").
- **App icon:** comes from the build (`ios/Runner/Assets.xcassets`, 1024 is
  `store/graphics/app_store_icon_1024.png`, no transparency).

## 3. App Privacy (privacy "nutrition" labels)
- **Privacy policy URL:** `<your website>/privacy.html` (**FILL IN**)
- Do you or your partners collect data? **Yes**
- Tracking (used to track users across other companies' apps/sites)? **No** for every type.

| Data type | Linked to the user | Purposes |
|---|---|---|
| Contact Info → Name | Yes | App Functionality |
| Contact Info → Phone Number | Yes | App Functionality |
| Location → Precise Location (only poojaris/chefs when registering) | Yes | App Functionality |
| User Content → Photos or Videos (listing photo, ID proof) | Yes | App Functionality |
| User Content → Other User Content (bookings, notes, reviews) | Yes | App Functionality |
| Identifiers → User ID | Yes | App Functionality |
| Financial Info → Other Financial Info (UPI ID for referral rewards) | Yes | App Functionality |

Not collected: email, address, health, contacts, browsing/search history, purchases,
usage data, diagnostics, device ID, advertising data.

## 4. App Review information
- **Sign-in required:** Yes. Give a demo account:
  - Phone: **FILL IN** test number (set in Supabase → Authentication → Phone → test phone numbers)
  - Code: **FILL IN** fixed OTP for that number
- **Contact:** first name, last name, phone, email – **FILL IN**
- **Notes for the reviewer:**

```
Shubhakaryam lets families in Kadapa (Andhra Pradesh, India) book a poojari (Hindu priest)
or a chef for functions. Sign in with the test phone number and code above; no SMS is sent.
Tick the box to accept the terms.

Payments are not made in the app: families pay the poojari or chef directly in person, for
a real-world service (guideline 3.1.3(e)). Shubhakaryam's commission on chef bookings is settled
with chefs outside the app.

Location is used only when a poojari or chef registers, to record where they live for staff
verification. Camera/photos are used only for the listing photo and ID proof.

Account deletion: Account tab → Delete my account.
The app language can be switched between English and Telugu on the first screen.
```

## 5. Export compliance
Uses encryption? Only standard HTTPS → **exempt**. `ITSAppUsesNonExemptEncryption` is
already `false` in Info.plist, so App Store Connect will not ask on each build.

## 6. Release
1. On a Mac with Xcode: open `ios/Runner.xcworkspace`, set your **Team** under Signing & Capabilities.
2. `flutter build ipa --release --dart-define=SUPABASE_URL=… --dart-define=SUPABASE_PUBLISHABLE_KEY=… --dart-define=SUPPORT_PHONE=…`
3. Upload with Transporter or Xcode Organizer, then submit for review.
4. Apple Developer Program: ₹ annual fee; as an individual your name shows as the seller.
   **FILL IN** whether you enrol as an individual or an organisation (needs a D-U-N-S number).
