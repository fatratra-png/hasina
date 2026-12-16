<p align="center">
  <img src="docs/images/logo-horizontal.png" alt="HASINA" width="560">
</p>

<p align="center">
  <img alt="Flutter 3.47" src="https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white">
  <img alt="Dart 3.13" src="https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white">
  <img alt="Riverpod" src="https://img.shields.io/badge/state-Riverpod-1F3A5F">
  <img alt="Drift (SQLite)" src="https://img.shields.io/badge/storage-Drift%20%C2%B7%20SQLite-003B57?logo=sqlite&logoColor=white">
  <img alt="go_router" src="https://img.shields.io/badge/navigation-go__router-4A6B8A">
  <img alt="Android" src="https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white">
  <img alt="Offline first" src="https://img.shields.io/badge/offline-first-B4532A">
</p>

<p align="center">
  An offline-first Android app for reading the Bible, Malagasy Protestant hymns, and worship.<br>
  Built for everyone, and especially for elderly readers.
</p>

> **Status: Phase 2, design system and UI prototype.** Screens run on sample content: Psalm 23 for the Bible and placeholder hymns. No real hymn collection is bundled yet.

## Screenshots

Malagasy interface, light mode. Rendered from widget tests with the app's real fonts.

<table>
  <tr>
    <td align="center"><img src="docs/images/screenshots/home.png" width="220" alt="Home: verse of the day and shortcuts"><br><sub>Fandraisana · Home</sub></td>
    <td align="center"><img src="docs/images/screenshots/bible.png" width="220" alt="Bible: list of books"><br><sub>Baiboly · Books</sub></td>
    <td align="center"><img src="docs/images/screenshots/reader.png" width="220" alt="Bible reader: Psalm 23"><br><sub>Salamo 23 · Reader</sub></td>
    <td align="center"><img src="docs/images/screenshots/hymns.png" width="220" alt="Hymn library with search and collections"><br><sub>Fihirana · Hymns</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/images/screenshots/hymn.png" width="220" alt="Hymn reader with verses and chorus"><br><sub>Hira · Hymn reader</sub></td>
    <td align="center"><img src="docs/images/screenshots/settings.png" width="220" alt="Settings: text size, Large Mode, language"><br><sub>Fikirana · Settings</sub></td>
    <td align="center"><img src="docs/images/screenshots/home-dark.png" width="220" alt="Home in dark mode"><br><sub>Dark mode</sub></td>
    <td align="center"><img src="docs/images/screenshots/reader-dark.png" width="220" alt="Bible reader in dark mode"><br><sub>Dark mode</sub></td>
  </tr>
</table>

## Features

A personal spiritual library that works **entirely without internet**.

| | Status |
|---|---|
| **Bible** in Malagasy (primary), French and English, with side-by-side parallel reading | Prototype on Psalm 23 |
| **Hymns**: Malagasy Protestant collections (FFPM, Fihirana Fanampiny, Antema), search by number, title or lyrics, full-screen reading | Prototype on placeholder hymns |
| **Accessibility**: reading text from 18 to 32sp, Large Mode, system font scaling, 48dp+ touch targets, AAA contrast, screen reader labels | Done |
| **Languages**: Malagasy, French and English interface | Done |
| **Light and dark mode** | Done |
| **Favorites, history and notes**, stored only on the device, no account | Favorite hymns and bookmarked chapters work; verses, notes and history planned |
| **English audio** through the device's text-to-speech voice | Prototype: reads the sample chapter verse by verse; needs an English voice on the phone |
| **Daily verse** with local notifications, no server | Planned |

## Stack

| Layer | Choice |
|---|---|
| UI | Flutter (Android first), Material 3 with the HASINA theme |
| State | Riverpod |
| Storage | Drift (SQLite), with content and user data in **separate databases** |
| Navigation | go_router, one stack per tab |
| Preferences | shared_preferences |
| Localization | `flutter_localizations` + ARB files (mg, fr, en) |
| Icons | [Papicons](https://github.com/PapillonApp/Papicons) (MIT) and icons drawn in the same style |
| Fonts | [Atkinson Hyperlegible Next](https://www.brailleinstitute.org/freefont/) for the interface, [Literata](https://github.com/googlefonts/literata) for reading (both OFL) |

Architecture: UI → state (Riverpod) → repositories → data sources (Drift, assets). Widgets never touch the database.

## Design

- **Palette "Encre bleue"**: ink blue `#1F3A5F`, warm paper `#FAF8F4`, terracotta accent `#B4532A`, and matching dark tones. All colors live in `lib/app/theme.dart`.
- **Type** that tightens on large titles and stays open on body text, with a serif for long reading.
- **Grouped lists**, a translucent tab bar over scrolling content, and feedback on press-down.

## Content and licensing

No Bible translation or hymn collection is included unless its redistribution rights have been verified and documented. The Bible sample comes from public-domain texts: Baiboly Malagasy 1865, Louis Segond 1910 and the World English Bible. The hymns shown are placeholders.

## Branding

The logo belongs to the project owner. The in-app wordmark, the launcher icons and the banner above are derived from it. Do not create or modify branding assets.

## Development

Requirements: Flutter 3.47 (Dart `^3.13.7`) and the Android SDK.

```bash
flutter pub get
flutter run          # on a connected Android device
flutter analyze
flutter test
```

CI runs on every pull request: generated code up to date, `dart format`, `flutter analyze`, `flutter test`, and an arm64 release build.

### Git workflow

- Never commit or push to `main` directly.
- One task = one branch (`feat/`, `fix/`, `docs/`, `design/`, `chore/`, …) = one PR to `main`, squash-merged once CI is green.
- Commit messages in English, following [Conventional Commits](https://www.conventionalcommits.org/).

## Roadmap

0. Product and design discovery ✓
1. Technical foundation ✓
2. Design system and UI prototype ← *current*
3. Bible module (Mg1865, LSG, WEB import)
4. Hymn module
5. Audio and notifications
6. Optional content updates
7. Testing and optimization on the target Motorola G Stylus
8. Release
