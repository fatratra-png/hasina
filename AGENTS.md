# AGENTS.md — HASINA

Instructions for AI coding agents working in this repository. Read them before every task.

## Project

HASINA is an **offline-first Android app built with Flutter and Dart**. It brings together the Bible (Malagasy as the primary language, plus French and English), Malagasy Protestant hymns, English text-to-speech, a daily verse, and personal space (favorites, notes, history). The primary audience includes **elderly users**.

Current phase: **Phase 2, design system and UI prototype** (resumed 2026-12-15). The product specification (`docs/product-spec.md`) is approved.

Phase 2 status:
- Done: fonts and Papicons (#6), Settings with persisted accessibility preferences (#7), Home (#8), Bible books/chapters/parallel reader (#9), Hymn library/reader/full screen (#10).
- Done on 2026-12-15: Apple-style redesign of every screen (#12–#18), owner's logo (#13), Favorites with saved hymns and bookmarked chapters (user database).
- Done on 2026-12-16: English audio player (flutter_tts, opened from the reader; explains and opens the TTS settings when no English voice is installed).
- Remaining in Phase 2: favorite verses, notes, history and programs in Favorites. Then Phase 3 (Bible import: Mg1865 zText module, eBible LSG/WEB, versification mapping).
- Not yet tested on a physical device; screens were checked through widget-test renders.

## Non-negotiables

1. **Offline first.** Every core feature works with no network. No backend is mandatory. The network is used only for *optional* content updates, and only after the user agrees. Never download or execute application code.
2. **Personal data is never lost.** Keep content (Bible, hymns) and user data (favorites, notes, history) in separate stores. A content update must never touch user data, and it must apply as a transaction with rollback.
3. **No invented branding.** The logo is the owner's (supplied 2026-12-15): `assets/logo/hasina-wordmark.png`, the launcher icons and `docs/images/logo-horizontal.png` are derived from it. Never create, generate, or redraw a logo, launcher icon, or religious symbol. The logo is shown only through the `Wordmark` widget.
4. **The owner chooses the colors.** Do not settle the palette alone. Once a palette is approved, all colors live in the theme (`ThemeData` / `ColorScheme` / `ThemeExtension`). Never hardcode a color in a widget.
5. **Licensing.** Never scrape or bundle a Bible translation or hymn collection without verified redistribution rights. Record the source, rights holder, license, and attribution for each one. Until rights are confirmed, use clearly labeled placeholder content.
6. **No fake features.** A static mockup must be labeled as a prototype. Never claim something was tested unless it actually was.

## Accessibility (core requirement)

- Body text is 18–20sp at minimum. Reading text is adjustable from 18 to 32sp or more.
- Touch targets are at least 48dp. Primary buttons are 56–64dp tall.
- Text contrast is at least 7:1 (AAA) for body text and 4.5:1 for secondary text.
- Honor Android system font scaling (`MediaQuery.textScaler`). Never lock the scale.
- Every interactive element has `Semantics` and a label. Every navigation item has a text label, never an icon alone.
- No feature is reachable only through a complex gesture. Offer an optional Large Mode, and persist accessibility preferences.

## Icons

- Use **[Papicons](https://github.com/PapillonApp/Papicons)** (MIT): filled, rounded icons that stay readable at large sizes. Do not use the default Material icons.
- Use only the icons the app needs. Copy their SVGs into the repo and add the Papicons `LICENSE` next to them. Never ship brand icons (Papillon, Pronote, Skolengo, EcoleDirecte, Apple).
- When an icon is missing (for example book, music note, share, skip previous/next), draw it in the same style: a 24×24 grid, solid fill, rounded corners. Never fall back to a different library.
- Every icon has a visible text label or a `Semantics` label. An icon is never the only cue.

## Stack (each dependency must be justified)

Flutter (Android first) · Dart · Riverpod · Drift (SQLite) · go_router · flutter_local_notifications · flutter_tts · shared_preferences · flutter_lints. Add a package only when the SDK or an existing package can't do the job.

Architecture: UI → state (Riverpod) → repositories → data sources (Drift / assets / network). Widgets never access the database. Models are immutable. Dependencies are injectable so they can be tested.

## Commands

```bash
flutter pub get
flutter analyze
flutter test
flutter run            # physical device: Motorola G Stylus (exact model to be confirmed)
```

Before proposing a change, `flutter analyze` and `flutter test` must pass. CI (`.github/workflows/ci.yml`) runs on every PR: generated code up to date, `dart format`, `flutter analyze`, `flutter test`, and an arm64 release build.

## Git workflow (strict)

- **Never commit or push to `main`.** One task = one branch = one focused PR to `main`.
- Branch prefixes: `feat/`, `fix/`, `refactor/`, `docs/`, `test/`, `chore/`, `build/`, `design/`.
- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/) and are written in **English only**.
- **Merging:** the agent may squash-merge its own PR into `main` **only after CI is green** on the latest commit. Never merge a red or pending PR, and never bypass CI. Product decisions still need the owner's approval before the work starts.
- No force-push, no destructive reset, no history rewriting, no branch deletion without permission.
- Before starting, check the current branch and the working tree. Never overwrite uncommitted changes.
- Never commit secrets (keystore, `key.properties`, `.env`). See `.gitignore`.
- Every PR includes: summary, technical details, files changed, testing instructions, screenshots (UI), known limitations, and migration notes (DB).

## Working with the owner

The owner makes the product decisions. Never make a major product decision silently. After each phase, report what was done, the files changed, the architecture decisions, how to test, and the limitations, then wait for approval before continuing.
