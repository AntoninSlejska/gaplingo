# GapLingo

[![Latest Release](https://img.shields.io/github/v/release/AntoninSlejska/gaplingo?include_prereleases&label=release)](https://github.com/AntoninSlejska/gaplingo/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-teal.svg)](LICENSE)

**GapLingo** is an offline-first Flutter language-learning app for Android and iOS that turns open-licensed texts into interactive language exercises.

## Try & Download (Web, Android, iOS)

- **Web App (PWA — Android, iPhone & Desktop)**: https://lebenslauf.slejska.eu/gaplingo/ *(Open in Chrome or Safari → **Share / Menu → Add to Home Screen**)*
- **Android APK (`v1.0.0-alpha.2`)**: [gaplingo-v1.0.0-alpha.2-android.apk](https://github.com/AntoninSlejska/gaplingo/releases/download/v1.0.0-alpha.2/gaplingo-v1.0.0-alpha.2-android.apk)
- **All Releases (Android APK, iOS Unsigned IPA, Web Bundle)**: [GitHub Releases](https://github.com/AntoninSlejska/gaplingo/releases)

### Install Notes
- **Android**: Download the `.apk`, open it from Chrome or **Files**, allow **Install unknown apps** if prompted, and tap **Install**.
- **iPhone (iOS)**: Either install the **Web App (PWA)** from Safari (**Share → Add to Home Screen**), or download the unsigned `.ipa` from a release and sideload it via [AltStore](https://altstore.io/) or [Sideloadly](https://sideloadly.io/) using your Apple ID.

## What You Can Do

- **Practice German and English** (with a German or English app interface) using built-in texts from **A1 to C2**.
- **Discover & save** free articles and multi-chapter books from Wikipedia, Simple English Wikipedia, Klexikon, Wikisource, and Global Voices (with **Load More** pagination) — or paste your own text, fetch from a URL, and edit saved texts anytime.
- **Organize books & texts in Collections**: Save Wikisource books with their table of contents, create custom collections, download chapters individually or all at once, customize exercise defaults per collection or per chapter, and start exercises directly.
- **Tap any word** while reading or during an exercise to see its **Wiktionary definition** (and click linked words inside definitions to keep exploring).
- **Practice with 5 exercises**: Articles, Prepositions, Missing Words, Paragraph Order, and Sentence Word Order — with beginner-friendly Multiple Choice, Word Bank, Type-in, and Hints.
- **Read comfortably**: Light, Sepia, and Dark themes, adjustable font size, automatic splitting of long texts into parts, offline storage, progress tracking, and JSON backup/restore.

## How to Use It

1. **Set up once**: Choose your app language, the language you want to practice, and your current CEFR level (`A1`–`C2`).
2. **Pick or add texts**: Open a text or collection from **Library**, browse **Discover** to save articles or multi-chapter books, or tap **Paste Text** / fetch by URL.
3. **Read or jump right in**: Open a collection to download chapters, configure default exercise settings (type, input mode, gap density, paragraphs per part) for the collection or individual chapters, or tap **Start Exercise** directly. In the reader, tap any unfamiliar word for its Wiktionary definition.
4. **Practice**: Choose an exercise type and difficulty, and use **Hint** or **Original** whenever you get stuck. Long texts and collections let you continue directly to the next part or chapter after each test.
5. **Track & back up**: Check your accuracy and streak in **Progress**, and export/import a `.json` backup anytime in **Settings**.

## Adding a New Language Pack

1. Create `assets/language_packs/<iso_code>.json` with `code`, `nativeName`, `englishName`, `quickChars`, `readabilityMetric`, `abbreviations`, `wordlists`, and `sources`.
2. Optionally add `lib/l10n/app_<iso_code>.arb` to translate the app interface.
3. Register the language pack in `assets/language_packs/` and `DatabaseSeeder`.

## Development & Verification

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

### Running in Chrome (with persistent local storage)

`flutter run -d chrome` launches a temporary browser profile on a random port each time, which resets `localStorage` and IndexedDB on restart. To keep your onboarding choices, saved texts, and progress across restarts in Chrome, run on a fixed port and open it in your regular Chrome browser:

```bash
flutter run -d web-server --web-port=8080
```

Then open `http://localhost:8080` in Chrome.

## License

Code is released under the [MIT License](LICENSE). Bundled and fetched texts remain under their respective open licenses (see [NOTICE.md](NOTICE.md)).
