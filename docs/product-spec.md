# HASINA — Product specification (Phase 0)

Status: **draft, awaiting owner approval** (updated with answers from 2026-12-11). Decisions marked ✅ have been approved. Decisions marked ❓ are still open.

## 1. Product

HASINA is a personal spiritual library for Android that works **entirely offline**. It provides the Bible in Malagasy, French, and English, Malagasy Protestant hymns, English text-to-speech, a daily verse, and a personal space. No account is needed. The primary audience includes elderly readers, so the interface uses large text, few steps, and calm screens.

## 2. Approved decisions

| Topic | Decision |
|---|---|
| Palette | ✅ **Encre bleue** (see §5) |
| UI language | ✅ Follow the system language (MG / FR / EN), changeable in Settings. Other system languages fall back to Malagasy. |
| Typography | ✅ Atkinson Hyperlegible Next (UI), Literata (scripture and hymn text), both bundled for offline use |
| Default reading size | ✅ 20sp, adjustable from 18 to 32sp+ |
| Navigation | ✅ 5 tabs: Home, Bible, Hymns, Favorites, Settings |
| Icons | ✅ Papicons (MIT). Missing icons are drawn in the same style. |
| Device target | ✅ Any Android phone, not one specific model (§7) |
| Install size budget | ✅ ≤ 150 MB installed, with a hard ceiling of 200 MB |
| FR / EN Bibles | ✅ Louis Segond 1910, KJV, and WEB (public domain, §8). **WEB is the default English Bible.** |
| Malagasy Bible | ✅ 1865 text (public domain), despite its older spelling |
| Audience | ✅ **Private family use** (the owner's grandmother). No store release, no public distribution. |
| Daily verse | ✅ A curated list of 366 verses, chosen with the owner |

## 3. Navigation and screen inventory

Bottom navigation has 5 destinations. Every item has a text label.

| Tab | Screens |
|---|---|
| **Home** | Greeting · verse of the day · "Continue reading" · shortcuts to Bible and Hymns |
| **Bible** | Book list (OT / NT) → chapter grid → reader · reference search · word/phrase search · language switcher (MG/FR/EN) · parallel view · **audio player** (EN, opened from the reader) · verse actions: copy, share, bookmark, highlight, note |
| **Hymns** | Collection filter · search (number, title, lyrics) · hymn reader (verses and chorus separated, full-screen) · **Fandaharana**: create, edit, and present a worship program |
| **Favorites** | Favorite verses · favorite hymns · bookmarks · notes · reading history · recently viewed · worship programs |
| **Settings** | UI language · theme (system/light/dark) · reading size · Large Mode · daily verse and reminders · TTS voice status · licenses and sources · import/export of personal data |

Audio is not a tab: it always starts from the chapter being read. The Fandaharana lives in Hymns because it is mostly made of hymns, but it can also include Bible passages.

## 4. Accessibility specification

- **Text:** body text is 18–20sp minimum. Reading text is adjustable from 18 to 32sp+. Headings are 24sp+.
- **Contrast:** body text ≥ 7:1 (AAA), secondary text ≥ 7:1, button text ≥ 4.5:1. The Encre bleue palette meets all three in both themes.
- **Targets:** ≥ 48dp everywhere. Primary buttons are 56–64dp tall.
- **System scaling:** honor `MediaQuery.textScaler` and never lock it. Layouts must survive the largest Android font scale combined with 32sp reading text, with no overflow.
- **Screen readers:** every interactive element has `Semantics` and a label. Icons are never the only cue. The reading order is logical.
- **Large Mode** (optional, persisted): bigger controls, a simplified Home (verse + 2 large buttons), and fewer actions per screen.
- **Gestures:** swiping between chapters is a shortcut only. A visible button always does the same thing.
- **Motion:** keep it minimal, and respect the system's "remove animations" setting.

## 5. Design system: Encre bleue

| Role | Light | Dark |
|---|---|---|
| Primary | `#1F3A5F` | `#9DB8DB` |
| On primary | `#FFFFFF` | `#0E1A2B` |
| Secondary | `#4A6B8A` | `#7F9BB8` |
| Background | `#FAF8F4` | `#101418` |
| Surface | `#FFFFFF` | `#1A2028` |
| Text primary | `#1A1D23` | `#ECEFF3` |
| Text secondary | `#4B5563` | `#A9B2BD` |
| Accent (references, active verse) | `#B4532A` | `#F0A37A` |
| Border | `#D9DEE5` | `#2E3742` |
| Success | `#2E7D4F` | `#7BC79A` |
| Error | `#B3261E` | `#F2B8B5` |

All colors live in the theme (`ColorScheme` + a `ThemeExtension` for accent and text secondary). Widgets never hardcode a color. Spacing follows a 4dp grid. Corner radii are 12dp for controls and 16dp for cards. Cards are used sparingly, and lists are preferred.

## 6. Branding

The app has no logo and no generated icon. The UI shows the text wordmark "HASINA" from a single `Wordmark` widget, which the owner's logo will replace later. The launcher icon stays the Flutter default until the owner provides one (Phase 8).

## 7. Device and performance targets

- **minSdk 24** (Android 7.0, the Flutter default). That covers almost every Android phone in use. **targetSdk 36.**
- Phone sizes from 360dp to 480dp wide. Tablets work but are not optimized.
- **Size:** ≤ 150 MB installed. Estimate: app ~20 MB, 4 Bibles with search index ~60 MB, hymns < 5 MB, fonts ~2 MB.
- Cold start < 2 s on a mid-range phone. Scrolling at 60 fps. No background work except scheduled notifications.

## 8. Content sources and licensing

| Content | Source | License | Status |
|---|---|---|---|
| Malagasy Bible **1865** (Mg1865) | CrossWire SWORD module `Mg1865` | Public domain | ✅ usable |
| Louis Segond 1910 (FR) | eBible.org `fraLSG` | Public domain | ✅ usable |
| King James Version (EN) | eBible.org `eng-kjv2006` | Public domain | ✅ usable |
| World English Bible (EN) | eBible.org `engwebp` | Public domain | ✅ usable |
| Modern Malagasy Bible (1965 revision, used in churches) | Bible Society of Madagascar | Copyrighted | ❓ needs permission |
| FFPM hymnal | FFPM | Unknown, presumed copyrighted | ✅ private use only, kept out of git |
| Fihirana Fanampiny, Antema | Unknown | Unknown | ✅ required. Private use only, kept out of git |

**Malagasy Bible:** the 1865 text uses older spelling and wording than the Bible read in churches today. ✅ The owner accepted it, so the modern text is out of scope.

**Hymns:** religious content is **not** automatically free of rights. Under Malagasy law (Loi n° 94-036), each text is protected during its author's lifetime and for decades after their death, and the hymnal as a compilation, including its numbering and revisions, can be protected too. Many FFPM hymns are 19th-century works, but some are recent. ✅ HASINA is for **private family use only**: one user, no store release, no public distribution. Hymn texts are therefore treated as private content:

- They are **never committed** to this repository, because it is **public** on GitHub. They live in a git-ignored folder (`assets/private/`) and are bundled only into the owner's local build.
- The repository ships only labeled placeholder hymns, so a fresh clone still builds and runs.
- If HASINA is ever shared beyond the family, written permission from FFPM is needed first.
- Hymn texts are never scraped from websites. HASINA defines a documented hymn package format (JSON). The owner drops a package file into `assets/private/` before building. In Phase 4, Settings also gets an in-app **hymn editor and import** so the family can add or correct hymns directly on the phone.

Every bundled package carries `source`, `rightsHolder`, `license`, and `attribution`. These are shown in Settings → Licenses and sources.

## 9. English audio (TTS)

- Uses the Android system TTS engine through `flutter_tts`.
- Offline speech works only if an **English voice is installed** on the phone. The owner's test phone currently has none.
- At launch, the app checks voice availability. If no voice is installed, the player explains this in plain words and offers a button that opens the Android TTS settings so the user can download one (one-time, needs internet). The app never claims audio works offline when no voice is installed.

## 10. Offline-first data architecture

Data is split into four categories:

1. **Bundled content**: Bibles and hymns, as versioned packages imported into a read-only SQLite content database (Drift) on first launch. Includes a full-text search (FTS5) index.
2. **User data**: favorites, bookmarks, highlights, notes, history, preferences, and programs, kept in a **separate** SQLite database. Content updates never touch it.
3. **Optional downloadable content** (Phase 6): manifest → user consent → download → SHA-256 → validation → transactional swap → rollback on failure.
4. **App code**: updated only through a new signed release. The app never downloads code.

User data references content by stable IDs (`translation:book:chapter:verse`, `collection:hymnNumber`), so a content update cannot orphan a bookmark. Personal data can be exported and imported as versioned JSON.

## 11. Technical stack (to be confirmed in Phase 1)

Flutter · Dart · Riverpod · Drift (SQLite + FTS5) · go_router · flutter_localizations · flutter_tts · flutter_local_notifications · shared_preferences. We will skip `connectivity_plus` and `dio` until Phase 6 and use the `http` package then. Icons ship as an icon font generated from Papicons SVGs at build time, so there is no runtime dependency.

**Localization caveat:** Flutter has no built-in Material translations for Malagasy (`mg`). We will supply HASINA's own strings in MG/FR/EN and fall back to French Material widget strings (dialogs, date pickers) when the UI language is Malagasy.

Proposed structure:

```
lib/
  app/            # app widget, router, theme, l10n setup
  core/           # shared widgets (Wordmark, buttons), utils
  data/
    content/      # content DB (Drift), package import
    user/         # user DB (Drift), export/import
  features/
    home/ bible/ hymns/ audio/ favorites/ settings/
      # each: data (repository), state (providers), ui (screens, widgets)
assets/
  content/        # bundled Bible/hymn packages + LICENSE files
  fonts/          # Atkinson Hyperlegible Next, Literata
  icons/          # Papicons font + LICENSE
```

## 12. Open questions

None. Phase 0 is ready for approval.
