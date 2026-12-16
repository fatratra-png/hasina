// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'HASINA';

  @override
  String get navHome => 'Home';

  @override
  String get navBible => 'Bible';

  @override
  String get navHymns => 'Hymns';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get followPhone => 'Same as phone';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsReadingSize => 'Reading text size';

  @override
  String get textSmaller => 'Smaller text';

  @override
  String get textLarger => 'Larger text';

  @override
  String get readingPreview => 'The LORD is my shepherd; I shall lack nothing.';

  @override
  String get readingPreviewRef => 'Psalm 23:1';

  @override
  String get largeMode => 'Large mode';

  @override
  String get largeModeHint => 'Bigger buttons and text everywhere';

  @override
  String get settingsLicenses => 'Licenses and sources';

  @override
  String get homeWelcome => 'Welcome';

  @override
  String get verseOfTheDay => 'Verse of the day';

  @override
  String get sampleBadge => 'Sample';

  @override
  String get continueReading => 'Continue reading';

  @override
  String get bibleLanguages => 'Malagasy · French · English';

  @override
  String get hymnCollections => 'FFPM · Fanampiny · Antema';

  @override
  String get oldTestament => 'Old Testament';

  @override
  String get newTestament => 'New Testament';

  @override
  String chapterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String chapterLabel(int number) {
    return 'Chapter $number';
  }

  @override
  String get previousChapter => 'Previous chapter';

  @override
  String get nextChapter => 'Next chapter';

  @override
  String get chapterUnavailable =>
      'This chapter is not installed yet. In this prototype, only Psalm 23 has text.';

  @override
  String get openSampleChapter => 'Open Psalm 23';

  @override
  String get translationsTitle => 'Translations';

  @override
  String get hymnSearchHint => 'Number, title or words';

  @override
  String get allCollections => 'All';

  @override
  String get noHymnFound => 'No hymn found.';

  @override
  String get chorus => 'Chorus';

  @override
  String verseLabel(int number) {
    return 'Verse $number';
  }

  @override
  String get previousHymn => 'Previous hymn';

  @override
  String get nextHymn => 'Next hymn';

  @override
  String hymnLabel(int number) {
    return 'Hymn $number';
  }

  @override
  String get fullScreen => 'Full screen';

  @override
  String get exitFullScreen => 'Exit full screen';

  @override
  String get sampleHymnsNotice =>
      'Sample hymns: real hymns are added privately on the phone.';

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get addBookmark => 'Bookmark this chapter';

  @override
  String get removeBookmark => 'Remove bookmark';

  @override
  String get bookmarkedChapters => 'Bookmarked chapters';

  @override
  String get favoritesEmpty =>
      'Nothing saved yet. Tap the heart on a hymn, or the bookmark on a Bible chapter.';

  @override
  String get listenEnglish => 'Listen in English';

  @override
  String get noEnglishVoice =>
      'No English voice is installed on this phone yet, so the chapter cannot be read aloud.';

  @override
  String get installVoiceHint =>
      'Open the speech settings and download an English voice. This needs internet once; after that, audio works offline.';

  @override
  String get openSpeechSettings => 'Open speech settings';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get previousVerse => 'Previous verse';

  @override
  String get nextVerse => 'Next verse';

  @override
  String verseProgress(int number, int total) {
    return 'Verse $number of $total';
  }
}
