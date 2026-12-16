import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_mg.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('mg'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'HASINA'**
  String get appTitle;

  /// Bottom navigation label for the home tab
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navBible.
  ///
  /// In en, this message translates to:
  /// **'Bible'**
  String get navBible;

  /// No description provided for @navHymns.
  ///
  /// In en, this message translates to:
  /// **'Hymns'**
  String get navHymns;

  /// No description provided for @navFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get navFavorites;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @followPhone.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get followPhone;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsReadingSize.
  ///
  /// In en, this message translates to:
  /// **'Reading text size'**
  String get settingsReadingSize;

  /// No description provided for @textSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get textSmaller;

  /// No description provided for @textLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get textLarger;

  /// Psalm 23:1 in this language's bundled public-domain Bible, shown as a text size preview
  ///
  /// In en, this message translates to:
  /// **'The LORD is my shepherd; I shall lack nothing.'**
  String get readingPreview;

  /// No description provided for @readingPreviewRef.
  ///
  /// In en, this message translates to:
  /// **'Psalm 23:1'**
  String get readingPreviewRef;

  /// No description provided for @largeMode.
  ///
  /// In en, this message translates to:
  /// **'Large mode'**
  String get largeMode;

  /// No description provided for @largeModeHint.
  ///
  /// In en, this message translates to:
  /// **'Bigger buttons and text everywhere'**
  String get largeModeHint;

  /// No description provided for @settingsLicenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses and sources'**
  String get settingsLicenses;

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get homeWelcome;

  /// No description provided for @verseOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Verse of the day'**
  String get verseOfTheDay;

  /// Marks placeholder content shown before real content exists
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get sampleBadge;

  /// No description provided for @continueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get continueReading;

  /// No description provided for @bibleLanguages.
  ///
  /// In en, this message translates to:
  /// **'Malagasy · French · English'**
  String get bibleLanguages;

  /// No description provided for @hymnCollections.
  ///
  /// In en, this message translates to:
  /// **'FFPM · Fanampiny · Antema'**
  String get hymnCollections;

  /// No description provided for @oldTestament.
  ///
  /// In en, this message translates to:
  /// **'Old Testament'**
  String get oldTestament;

  /// No description provided for @newTestament.
  ///
  /// In en, this message translates to:
  /// **'New Testament'**
  String get newTestament;

  /// No description provided for @chapterCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter} other{{count} chapters}}'**
  String chapterCount(int count);

  /// No description provided for @chapterLabel.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String chapterLabel(int number);

  /// No description provided for @previousChapter.
  ///
  /// In en, this message translates to:
  /// **'Previous chapter'**
  String get previousChapter;

  /// No description provided for @nextChapter.
  ///
  /// In en, this message translates to:
  /// **'Next chapter'**
  String get nextChapter;

  /// No description provided for @chapterUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This chapter is not installed yet. In this prototype, only Psalm 23 has text.'**
  String get chapterUnavailable;

  /// No description provided for @openSampleChapter.
  ///
  /// In en, this message translates to:
  /// **'Open Psalm 23'**
  String get openSampleChapter;

  /// No description provided for @translationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get translationsTitle;

  /// No description provided for @hymnSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Number, title or words'**
  String get hymnSearchHint;

  /// No description provided for @allCollections.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCollections;

  /// No description provided for @noHymnFound.
  ///
  /// In en, this message translates to:
  /// **'No hymn found.'**
  String get noHymnFound;

  /// No description provided for @chorus.
  ///
  /// In en, this message translates to:
  /// **'Chorus'**
  String get chorus;

  /// No description provided for @verseLabel.
  ///
  /// In en, this message translates to:
  /// **'Verse {number}'**
  String verseLabel(int number);

  /// No description provided for @previousHymn.
  ///
  /// In en, this message translates to:
  /// **'Previous hymn'**
  String get previousHymn;

  /// No description provided for @nextHymn.
  ///
  /// In en, this message translates to:
  /// **'Next hymn'**
  String get nextHymn;

  /// No description provided for @hymnLabel.
  ///
  /// In en, this message translates to:
  /// **'Hymn {number}'**
  String hymnLabel(int number);

  /// No description provided for @fullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get fullScreen;

  /// No description provided for @exitFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get exitFullScreen;

  /// No description provided for @sampleHymnsNotice.
  ///
  /// In en, this message translates to:
  /// **'Sample hymns: real hymns are added privately on the phone.'**
  String get sampleHymnsNotice;

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavorite;

  /// No description provided for @addBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark this chapter'**
  String get addBookmark;

  /// No description provided for @removeBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get removeBookmark;

  /// No description provided for @bookmarkedChapters.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked chapters'**
  String get bookmarkedChapters;

  /// No description provided for @favoritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet. Tap the heart on a hymn, or the bookmark on a Bible chapter.'**
  String get favoritesEmpty;

  /// No description provided for @listenEnglish.
  ///
  /// In en, this message translates to:
  /// **'Listen in English'**
  String get listenEnglish;

  /// No description provided for @noEnglishVoice.
  ///
  /// In en, this message translates to:
  /// **'No English voice is installed on this phone yet, so the chapter cannot be read aloud.'**
  String get noEnglishVoice;

  /// No description provided for @installVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Open the speech settings and download an English voice. This needs internet once; after that, audio works offline.'**
  String get installVoiceHint;

  /// No description provided for @openSpeechSettings.
  ///
  /// In en, this message translates to:
  /// **'Open speech settings'**
  String get openSpeechSettings;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @previousVerse.
  ///
  /// In en, this message translates to:
  /// **'Previous verse'**
  String get previousVerse;

  /// No description provided for @nextVerse.
  ///
  /// In en, this message translates to:
  /// **'Next verse'**
  String get nextVerse;

  /// No description provided for @verseProgress.
  ///
  /// In en, this message translates to:
  /// **'Verse {number} of {total}'**
  String verseProgress(int number, int total);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr', 'mg'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'mg':
      return AppLocalizationsMg();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
