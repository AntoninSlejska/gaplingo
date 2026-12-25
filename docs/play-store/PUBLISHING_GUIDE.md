# Google Play Publishing Guide for GapLingo

Application ID (permanent once uploaded): `eu.slejska.gaplingo`  
Privacy Policy URL: `https://www.slejska.eu/gaplingo/privacy.html`

---

## 1. Google Play Developer Account

Because your previous Play Console account was closed, you need an active Google Play Developer account before creating the app:

- **Registration fee**: One-time USD 25 fee at [play.google.com/console](https://play.google.com/console).
- **Identity verification**: Personal accounts require government ID verification and a verified phone number and address.
- **Closed testing rule (personal accounts created after Nov 2023)**: Before applying for Production access, you must run a **Closed testing** track with at least **12 testers opted in for 14 consecutive days**.
- **Account closure check**: If your previous account was closed due to inactivity (dormancy), you can usually open a new account normally. If it was terminated for a policy violation, resolve or appeal it first; creating a replacement account without resolving a policy termination can result in automatic suspension.

---

## 2. Generate the Upload Keystore (Once, Outside Git)

Run this locally outside the repository and store a backup of both the `.jks` file and passwords in your password manager:

```bash
mkdir -p ~/keystores
keytool -genkey -v \
  -keystore ~/keystores/gaplingo-upload-keystore.jks \
  -storetype JKS \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias upload
```

Do not lose this keystore or its passwords. With Play App Signing enabled, Google manages the final app-signing key, and if you ever lose the upload key you can request an upload key reset via Play Console support.

### Local signing config (`android/key.properties`)

Copy `android/key.properties.example` to `android/key.properties` (gitignored) and fill in your real values:

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=/Users/<you>/keystores/gaplingo-upload-keystore.jks
```

### GitHub Actions Secrets (for CI `.aab` builds)

Encode the keystore to single-line base64 (macOS):

```bash
base64 -i ~/keystores/gaplingo-upload-keystore.jks | tr -d '\n' | pbcopy
```

In GitHub (`AntoninSlejska/gaplingo` -> **Settings** -> **Secrets and variables** -> **Actions**), create these four repository secrets:

- `ANDROID_KEYSTORE_BASE64` — pasted base64 string from above
- `ANDROID_KEYSTORE_PASSWORD` — keystore password
- `ANDROID_KEY_ALIAS` — `upload`
- `ANDROID_KEY_PASSWORD` — key password

When these secrets are set, `.github/workflows/release.yml` automatically builds:
- `gaplingo-<tag>-android.apk` (with `DISTRIBUTION_CHANNEL=github`, attached to GitHub Releases)
- `gaplingo-<tag>-android.aab` (with `DISTRIBUTION_CHANNEL=play`, uploaded **only** as the `android-play-bundle` workflow artifact, never attached to the public GitHub Release)

To build a signed `.aab` locally instead:

```bash
flutter build appbundle --release \
  --build-name=1.0.0-beta.1 \
  --dart-define=APP_VERSION=v1.0.0-beta.1 \
  --dart-define=DISTRIBUTION_CHANNEL=play
```

Output path: `build/app/outputs/bundle/release/app-release.aab`

Verify its signature before uploading:

```bash
jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab | grep -E "CN=|jar verified"
```

---

## 3. Store Graphic Assets

Already generated:
- `docs/play-store/icon-512.png` (512x512 PNG from `assets/icon/gaplingo_icon.png`)
- `docs/play-store/feature-graphic-1024x500.png` (1024x500 RGB PNG, no alpha)

Still needed before submitting the store listing:
1. **Phone screenshots**: 4 to 6 portrait screenshots (16:9 or 9:16, minimum 320 px, recommended 1080x2400). Capture from an Android emulator or device using `adb exec-out screencap -p > screenshot.png`:
   - Library / Collections view
   - Discover view (Wikipedia / Wikisource search)
   - Reader view with Wiktionary definition sheet open
   - Active Cloze / Gap-fill exercise
   - Progress screen

---

## 4. Play Console Submission Checklist

1. **Create app**:
   - App name: `GapLingo`
   - Default language: **English (United States)** (`en-US`), which acts as the fallback for any Play Store locale without an explicit translation
   - App or game: **App**
   - Free or paid: **Free**
2. **Play App Signing**: Accept Google-managed App Signing when uploading the first `.aab`.
3. **App content declarations**:
   - **Privacy policy**: `https://www.slejska.eu/gaplingo/privacy.html` (verify it loads over HTTPS after deploying `web/privacy.html` via GitHub Pages).
   - **App access**: All functionality is available without login or special access.
   - **Ads**: No, my app does not contain ads.
   - **Content rating (IARC)**: Complete questionnaire (Educational/Reference; no user-to-user messaging; can fetch public web content).
   - **Target audience**: Select **13+** or **16+** (avoids Families Policy conflicts with arbitrary URL imports).
   - **Data safety**: Declare that no user data is collected or shared by the app.
   - **Government / Financial / Health apps**: None apply.
4. **Store listing**:
   - Category: **Education**
   - Upload `icon-512.png`, the 1024x500 feature graphic, and phone screenshots.
   - Add translations from `docs/play-store/store-listing-translations.csv` (39 major Google Play Store languages across Europe, the Americas, Asia-Pacific, and MENA; `en-US` and `de-DE` are also mirrored in `docs/play-store/listing-en.md` and `docs/play-store/listing-de.md`).
   - In Play Console, open **Grow** -> **Store presence** -> **Main store listing** -> **Manage translations** -> **Add your own translation text** and paste each locale's `App name` (max 30 chars), `Short description` (max 80 chars), and `Full description` (max 4000 chars). Google Play Console does not support bulk CSV import for main store listings directly; add them manually or sync them with Fastlane `supply` or the Google Play Developer API (`edits.listings`).
5. **Global availability and release rollout**:
   - In Play Console, open **Countries/regions** for Production and your testing tracks and select **All countries/regions** so GapLingo is available worldwide rather than limited to a few selected countries.
   - Make sure `pubspec.yaml` version build number (`+N`) is strictly greater than any previously uploaded `.aab`.
   - Upload `gaplingo-<tag>-android.aab` to **Internal testing** first.
   - Install from the Play Store internal testing link on a real Android device and verify onboarding, offline texts, Discover, Wiktionary lookup, audio playback, backup export/import, and Settings -> Privacy Policy. Confirm the GitHub Releases "Latest Release" tile is hidden.
   - Review the Play Console **Pre-launch report** for crashes or accessibility warnings.
   - Promote to **Closed testing** (12+ testers for 14 consecutive days if required for your account), then apply for and roll out to **Production**.
