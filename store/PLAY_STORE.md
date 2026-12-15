# Google Play Console – everything to fill in

Copy each answer into the Play Console. Anything marked **FILL IN** is yours to supply
(see `store/FILL_IN_CHECKLIST.md`). These answers match what the app actually does
today; if you add features (payments, chat, ads, analytics), update them.

App id: `com.shubhakaryam.app` · Version `1.0.0 (1)` from `pubspec.yaml`

---

## 1. Store listing (Grow → Store presence → Main store listing)

**App name** (max 30): `Shubhakaryam – Pujari & Chefs` (29)

**Short description** (max 80):
`Book verified poojaris and chefs for poojas and functions in Kadapa.` (68)

**Full description** (max 4000):

```
Shubhakaryam helps families in Kadapa book a poojari or a chef for every function – griha pravesam, satyanarayana vratham, homams, weddings, upanayanam and more – in Telugu or English.

POOJARIS
• See verified poojaris near you, the poojas they perform, their dakshina, experience and reviews.
• Each poojari sets his own dakshina and his own muhurtham-day dakshina. Shubhakaryam takes no commission from poojaris.
• Not sure whom to choose? Use "Ask all poojaris": tell us the pooja and date, and every free poojari for that pooja can reply with his dakshina within 12 hours. Only you see the replies. You choose.
• Once you book, the poojari gets your number and calls you. If he does not answer, call Shubhakaryam and we will help.

CHEFS
• Choose veg, non-veg or pure satvik, pick your menu and the number of plates.
• Verified chefs send sealed quotes; you pick one.
• Shubhakaryam handles everything with the chef for you.

EMERGENCIES
• Need a poojari or chef today? Send an emergency request and available people near you are told at once.

FOR POOJARIS AND CHEFS
• List yourself for free with your photo, ID and location. Our staff verify every listing.
• Get bookings in Kadapa and manage your days, dakshina or prices from the Work tab.
• Register a poojari or chef you know and get ₹100 after their first function through Shubhakaryam is done.

PRIVACY
• Sign in with your mobile number. No ads. We do not sell your data.
• Delete your account any time from Account → Delete my account.
```

**Category:** Lifestyle · **Tags:** Events, Home services (pick the closest offered)

**Contact details:** Email **FILL IN** (required) · Phone **FILL IN** (optional) ·
Website **FILL IN** (the `docs/` site, optional)

**Privacy policy URL:** `<your website>/privacy.html` (**FILL IN** once `docs/` is published)

**Graphics** (all in `store/`):
| Item | File | Rule |
|---|---|---|
| App icon | `graphics/play_icon_512.png` | 512×512 PNG |
| Feature graphic | `graphics/play_feature_graphic_1024x500.png` | 1024×500 |
| Phone screenshots (English) | `screenshots/play/en/*.png` | 1080×2160 (2:1), 2–8 |
| Phone screenshots (Telugu listing) | `screenshots/play/te/*.png` | same |

**Telugu listing** (Store listing → Manage translations → add Telugu – te-IN):

- Short: `కడపలో పూజలు, శుభకార్యాలకు పూజారులు, వంటవారిని బుక్ చేయండి.`
- Full (have a Telugu speaker check it before publishing):

```
శుభకార్యం యాప్‌తో కడపలోని కుటుంబాలు గృహప్రవేశం, సత్యనారాయణ వ్రతం, హోమాలు, పెళ్ళిళ్ళు, ఉపనయనం వంటి ప్రతి కార్యక్రమానికి పూజారిని లేదా వంటవారిని తెలుగులో లేదా ఇంగ్లీషులో బుక్ చేసుకోవచ్చు.

పూజారులు
• మీ దగ్గరలోని ధృవీకరించిన పూజారులు, వారు చేసే పూజలు, దక్షిణ, అనుభవం, సమీక్షలు చూడండి.
• ప్రతి పూజారి తన దక్షిణ, ముహూర్తం రోజుల దక్షిణ తానే నిర్ణయిస్తారు. పూజారుల నుండి మేము ఎలాంటి కమీషన్ తీసుకోము.
• ఎవరిని ఎంచుకోవాలో తెలియదా? "పూజారులందరినీ అడగండి" – పూజ, తేదీ చెప్పండి; ఖాళీగా ఉన్న పూజారులు 12 గంటల్లో తమ దక్షిణతో జవాబిస్తారు. జవాబులు మీకు మాత్రమే కనిపిస్తాయి. ఎంపిక మీదే.

వంటవారు
• శాకాహారం, మాంసాహారం లేదా సాత్విక – మెనూ, ప్లేట్ల సంఖ్య ఎంచుకోండి. ధృవీకరించిన వంటవారి కొటేషన్లలో ఒకరిని ఎంచుకోండి.

అత్యవసరం
• ఈరోజే పూజారి లేదా వంటవారు కావాలా? అత్యవసర అభ్యర్థన పంపండి.

పూజారులు, వంటవారి కోసం
• ఫోటో, గుర్తింపు, లొకేషన్‌తో ఉచితంగా నమోదు చేసుకోండి. మీకు తెలిసిన వారిని నమోదు చేస్తే, వారి మొదటి కార్యక్రమం పూర్తయిన తర్వాత ₹100 పొందండి.

గోప్యత
• మొబైల్ నంబర్‌తో సైన్ ఇన్. ప్రకటనలు లేవు. మీ డేటాను అమ్మము. ఖాతా → నా ఖాతా తొలగించండి ద్వారా ఎప్పుడైనా ఖాతాను తొలగించవచ్చు.
```

---

## 2. App content (Policy → App content)

### Privacy policy
URL: `<your website>/privacy.html` – the same text is in the app (Account → Privacy policy).

### Ads
**No**, the app does not contain ads.

### App access
**All or some functionality is restricted** → add instructions:

```
Sign in uses a one-time code sent by SMS.
Test number: FILL IN (e.g. +91 90000 00001)  ·  Code: FILL IN (e.g. 123456)
This is a test number set in Supabase (Authentication → Sign In / Providers → Phone →
Test phone numbers and OTPs), so no SMS is sent. After signing in, tick the box to agree
to the terms. Poojari and chef features need a listing; use "Register as a poojari or
chef" in the Account tab.
```
(Set the test number in Supabase before you submit. **FILL IN**)

### Content rating (IARC questionnaire)
- Category: **All other app types** (not a game, not social, not news).
- Violence, fear, sexuality, language, controlled substances, gambling: **No** to all.
- Does the app let users interact or exchange content? **Yes** – families and poojaris
  see each other's name, and a booked poojari sees the family's phone number. There is no
  open chat and no user-uploaded media visible to the public except listing photos that
  staff verify.
- Shares the user's current physical location with other users? **No** (only staff see it).
- Allows purchase of digital goods? **No**.
- Expected result: rated for everyone / 3+ (content), with "Users interact".

### Target audience and content
- Target age group: **18 and over** only. The app is not designed for children.
- Appeals to children? **No**.

### News app: **No** · COVID-19 app: **No** · Government app: **No**
### Financial features: **None** (the app does not handle payments; families pay poojaris and chefs directly).
### Health apps: **None**

### Data safety
Overview answers:
- Does your app collect or share any of the required user data types? **Yes**
- Is all user data collected by your app encrypted in transit? **Yes** (HTTPS/TLS to Supabase)
- Do you provide a way for users to request that their data is deleted? **Yes**
  → in the app and at `<your website>/delete-account.html` (**FILL IN** URL)
- Independent security review: **No**

Data types (collected = sent off the phone; shared = none, see note):

| Data type | Collected | Shared | Optional? | Purposes |
|---|---|---|---|---|
| Personal info → Name | Yes | No | Required | App functionality, Account management |
| Personal info → Phone number | Yes | No | Required | App functionality, Account management, Fraud prevention |
| Personal info → User IDs | Yes | No | Required | App functionality, Account management |
| Personal info → Other info (ID proof of poojaris/chefs) | Yes | No | Optional (only to be listed) | App functionality, Fraud prevention & security |
| Location → Precise location | Yes | No | Optional (only to be listed) | App functionality, Fraud prevention & security |
| Financial info → Other financial info (UPI ID for referral reward) | Yes | No | Optional | App functionality |
| Photos and videos → Photos | Yes | No | Optional (only to be listed) | App functionality |
| App activity → Other user-generated content (bookings, requests, notes, reviews) | Yes | No | Required to book | App functionality |
| App activity → Other actions (bookings, replies) | Yes | No | Required | App functionality |

Not collected: email, address, contacts, messages, call logs, health, files, calendar,
audio, web history, device IDs, crash logs, diagnostics, advertising ID.

Note on "Shared": Supabase (database, Mumbai region) and the SMS provider process data
for us as service providers, and data a user chooses to give another user (e.g. a
booked poojari seeing the family's number) is a user-initiated transfer. Google's
definition excludes both from "sharing", so answer **No**. Is data processed ephemerally? **No**.

### Account deletion (required because users create accounts)
- In-app path: **Account → Delete my account** (deletes at once).
- Web link: `<your website>/delete-account.html` (**FILL IN** URL).

### Permissions declared in the manifest
- `INTERNET` – talk to Supabase.
- `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` – foreground only, when a poojari or
  chef (or a referrer) taps "Take location here" during registration. No background
  location, so no location declaration form or prominent-disclosure video is needed.
- Camera and photos go through the system picker (no CAMERA or READ_MEDIA permission),
  so no Photo & Video permissions declaration is needed.

---

## 3. Release
1. Create an upload key and `android/key.properties` (see README → Release signing).
2. `flutter build appbundle --release --dart-define=SUPABASE_URL=… --dart-define=SUPABASE_PUBLISHABLE_KEY=… --dart-define=SUPPORT_PHONE=…`
3. Upload `build/app/outputs/bundle/release/app-release.aab`; let Google manage the app signing key (Play App Signing).
4. New personal developer accounts must run a **closed test with at least 12 testers for 14 days** before production access – plan for this.
5. Countries: India. Price: Free.
