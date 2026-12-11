# HASINA

An offline-first Android app for reading the Bible, Malagasy Protestant hymns, and worship.

> **Status: Phase 0, product and design discovery.** Right now the repository holds only the default Flutter scaffold. No feature is implemented yet.

## What HASINA will be

A personal spiritual library that works **entirely without internet**:

- **Bible**: Malagasy (primary), French, and English, with parallel reading, search, bookmarks, highlights, and notes.
- **Hymns**: Malagasy Protestant collections (FFPM, Fihirana Fanampiny, …) once redistribution is authorized, plus favorites and worship programs (*Fandaharana*).
- **English audio**: text-to-speech using the device's voice, offline only if that voice is installed locally.
- **Daily verse**: local notifications with no server involved.
- **Personal space**: favorites, history, and notes, stored only on the device. No account is needed.

Accessibility comes first, for elderly readers in particular: large text (18–32sp+), large touch targets, high contrast, an optional Large Mode, and screen reader support.

## Content and licensing

No Bible translation or hymn collection is included unless its redistribution rights have been verified and documented. Until then, development uses placeholder content.

## Branding

The official logo and launcher icon will be supplied by the project owner. Until then, the default Flutter icon stays in place and the app uses a plain text wordmark. Do not add invented branding assets.

## Development

Requirements: Flutter SDK (Dart `^3.13.7`) and the Android SDK.

```bash
flutter pub get
flutter run          # on a connected Android device
flutter test
flutter analyze
```

### Git workflow

- `main` is protected. Never commit or push to it directly.
- One task = one branch (`feat/`, `fix/`, `docs/`, `design/`, `chore/`, …) = one PR to `main`.
- Write commits in English using [Conventional Commits](https://www.conventionalcommits.org/).
- PRs are merged only after the owner explicitly approves them.

## Roadmap

0. Product and design discovery ← *current*
1. Technical foundation
2. Design system and UI prototype
3. Bible module
4. Hymn module
5. Audio and notifications
6. Optional content updates
7. Testing and optimization on the target Motorola G Stylus
8. Release
