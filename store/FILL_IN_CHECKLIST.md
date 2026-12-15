# Things only you can fill in before publishing

Run `python3 tool/check_release.py` – it lists every place that still says FILL IN.

## Your details (one file: `assets/legal/details.json`)
They appear in the in-app Terms and Privacy Policy and on the web pages.
- [ ] `owner` – your full legal name or registered business name
- [ ] `address` – postal address in Kadapa
- [ ] `email` – support email (also the Play/App Store contact email)
- [ ] `phone` – support phone number
- [ ] `grievance_officer` – name of the Grievance Officer (can be you; required under the IT Rules 2021 / DPDP Act)
- [ ] `website` – where the `docs/` pages are published (e.g. GitHub Pages)

Then run `python3 tool/legal_site.py` to rebuild the web pages.
If you change the wording of the terms or policy, also change `version` in
details.json **and** `termsVersion` in `lib/config.dart` (everyone is asked to agree again).

## Build settings
- [ ] Real support phone: `--dart-define=SUPPORT_PHONE=+91…` (now a placeholder +91 00000 00000)
- [ ] `--dart-define=SUPABASE_URL=…` and `SUPABASE_PUBLISHABLE_KEY=…` (publishable key only, never the service-role key)
- [ ] Android upload key + `android/key.properties` (copy `android/key.properties.example`). **Back up the .jks file and passwords** – if lost, you cannot update the app.
- [ ] Apple: your Team in Xcode (needs a Mac)

## Backend
- [ ] Run migrations `20261209000000_…` and `20261215000000_account_deletion_and_terms.sql` in Supabase
- [ ] Supabase Auth → Phone: SMS provider for India (DLT-registered sender ID and template)
- [ ] Supabase Auth → Phone → Test phone numbers: one number + fixed code for store reviewers

## Store accounts
- [ ] Google Play developer account (one-time US$25); new personal accounts need a 14-day closed test with 12+ testers
- [ ] Apple Developer Program (annual fee) – only if you publish on iPhone
- [ ] Publish `docs/` and put the URLs in both consoles: privacy, delete-account, support

## Review
- [ ] Have a lawyer read `assets/legal/terms.md` and `privacy.md` – they are drafts written to match how the app works, not legal advice
- [ ] Have a Telugu speaker check the Telugu app text and the Telugu Play listing
