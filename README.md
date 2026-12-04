# GapLingo

[![Latest Release](https://img.shields.io/github/v/release/AntoninSlejska/gaplingo?include_prereleases&label=release)](https://github.com/AntoninSlejska/gaplingo/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-teal.svg)](LICENSE)

**GapLingo** is an offline-first Flutter language-learning app for Android and iOS that turns open-licensed texts into interactive language exercises. It is the modern mobile successor to [text2test](https://github.com/AntoninSlejska/text2test).

## Try & Download (Web, Android, iOS)

- **Web App (PWA — Android, iPhone & Desktop)**: https://antoninslejska.github.io/gaplingo/ *(Open in Chrome or Safari → **Share / Menu → Add to Home Screen**)*
- **Android APK (`v1.0.0-alpha.1`)**: [gaplingo-v1.0.0-alpha.1-android.apk](https://github.com/AntoninSlejska/gaplingo/releases/download/v1.0.0-alpha.1/gaplingo-v1.0.0-alpha.1-android.apk)
- **All Releases (Android APK, iOS Unsigned IPA, Web Bundle)**: [GitHub Releases](https://github.com/AntoninSlejska/gaplingo/releases)

### Install Notes
- **Android**: Download the `.apk`, open it from Chrome or **Files**, allow **Install unknown apps** if prompted, and tap **Install**.
- **iPhone (iOS)**: Either install the **Web App (PWA)** from Safari (**Share → Add to Home Screen**), or download the unsigned `.ipa` from a release and sideload it via [AltStore](https://altstore.io/) or [Sideloadly](https://sideloadly.io/) using your Apple ID.

## Features (Phase 1 — Offline Self-Study MVP)

- **Local-First Library**: Texts, resumable test sessions, and granular attempt history stored locally in SQLite via [Drift](https://drift.simonbinder.eu/).
- **German (`de`) & English (`en`) Out of the Box**: Decoupled UI localization (`en`, `de`) and modular JSON language packs (`assets/language_packs/*.json`), making new languages easy to add.
- **5 Classic Exercise Types + Beginner Modes**:
  - **Article Gap Fill** (`Multiple Choice`, `Word Bank`, or `Type-in`)
  - **Preposition Gap Fill** (`Multiple Choice`, `Word Bank`, or `Type-in`)
  - **Missing Words** (Word bank with tap-to-place & drag-and-drop)
  - **Paragraph Sequence** (Reorderable paragraph cards)
  - **Word Order** (Sentence-by-sentence word assembly)
  - **Reader Grammar Highlighting** (Study articles/prepositions in context before testing)
  - **Adjustable Gap Density** (`Light`, `Standard`, `Full`)
- **Automated CEFR Estimation**: Flesch-Kincaid (EN), Amstad Flesch-DE (DE), and LIX fallback.
- **Material 3 Reading UI**: Light, Dark, and Sepia reading themes with adjustable font scale and clickable Wiktionary word lookup.

## Features (Phase 2 & 3 — Discovery, Editing & Backup)

- **Live Open-Source Discovery**: Curated feeds and search across Simple English Wikipedia, Wikipedia, Klexikon, Global Voices, and Wikisource with Excerpt/Full preview.
- **Edit Saved Texts & Import from URL**: Edit titles, bodies, CEFR levels, and source attribution of saved texts, or fetch open-licensed articles directly from a URL.
- **Local Backup & Restore**: Export and import full JSON backups (Merge or Replace) covering saved texts, favorites, preferences, and completed session history.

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
