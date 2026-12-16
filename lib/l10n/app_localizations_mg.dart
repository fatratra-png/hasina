// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malagasy (`mg`).
class AppLocalizationsMg extends AppLocalizations {
  AppLocalizationsMg([String locale = 'mg']) : super(locale);

  @override
  String get appTitle => 'HASINA';

  @override
  String get navHome => 'Fandraisana';

  @override
  String get navBible => 'Baiboly';

  @override
  String get navHymns => 'Fihirana';

  @override
  String get navFavorites => 'Ankafiziko';

  @override
  String get navSettings => 'Fikirana';

  @override
  String get settingsLanguage => 'Fiteny';

  @override
  String get followPhone => 'Araka ny finday';

  @override
  String get settingsAppearance => 'Endrika';

  @override
  String get themeLight => 'Mazava';

  @override
  String get themeDark => 'Maizina';

  @override
  String get settingsReadingSize => 'Haben\'ny soratra';

  @override
  String get textSmaller => 'Hampihena ny soratra';

  @override
  String get textLarger => 'Hampitombo ny soratra';

  @override
  String get readingPreview =>
      'Jehovah no Mpiandry ahy, tsy hanan-java-mahory aho,';

  @override
  String get readingPreviewRef => 'Salamo 23:1';

  @override
  String get largeMode => 'Fampisehoana lehibe';

  @override
  String get largeModeHint => 'Bokotra sy soratra lehibe kokoa';

  @override
  String get settingsLicenses => 'Lisansy sy loharano';

  @override
  String get homeWelcome => 'Tongasoa';

  @override
  String get verseOfTheDay => 'Andininy anio';

  @override
  String get sampleBadge => 'Ohatra';

  @override
  String get continueReading => 'Hanohy hamaky';

  @override
  String get bibleLanguages => 'Malagasy · Frantsay · Anglisy';

  @override
  String get hymnCollections => 'FFPM · Fanampiny · Antema';

  @override
  String get oldTestament => 'Testamenta Taloha';

  @override
  String get newTestament => 'Testamenta Vaovao';

  @override
  String chapterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count toko',
    );
    return '$_temp0';
  }

  @override
  String chapterLabel(int number) {
    return 'Toko $number';
  }

  @override
  String get previousChapter => 'Toko teo aloha';

  @override
  String get nextChapter => 'Toko manaraka';

  @override
  String get chapterUnavailable =>
      'Mbola tsy misy ity toko ity. Amin’ity santionany ity, ny Salamo 23 ihany no misy soratra.';

  @override
  String get openSampleChapter => 'Sokafy ny Salamo 23';

  @override
  String get translationsTitle => 'Dika';

  @override
  String get hymnSearchHint => 'Laharana, lohateny na tononkira';

  @override
  String get allCollections => 'Rehetra';

  @override
  String get noHymnFound => 'Tsy nisy hira hita.';

  @override
  String get chorus => 'Fiverenany';

  @override
  String verseLabel(int number) {
    return 'Andininy $number';
  }

  @override
  String get previousHymn => 'Hira teo aloha';

  @override
  String get nextHymn => 'Hira manaraka';

  @override
  String hymnLabel(int number) {
    return 'Hira $number';
  }

  @override
  String get fullScreen => 'Efijery feno';

  @override
  String get exitFullScreen => 'Hiala amin’ny efijery feno';

  @override
  String get sampleHymnsNotice =>
      'Hira santionany: ampidirina manokana ao amin’ny finday ny tena hira.';

  @override
  String get addFavorite => 'Ampidiro ao amin’ny ankafiziko';

  @override
  String get removeFavorite => 'Esory amin’ny ankafiziko';

  @override
  String get addBookmark => 'Marihio ity toko ity';

  @override
  String get removeBookmark => 'Esory ny marika';

  @override
  String get bookmarkedChapters => 'Toko voamarika';

  @override
  String get favoritesEmpty =>
      'Mbola tsy misy voatahiry. Tsindrio ny fo amin’ny hira iray, na ny marika amin’ny toko iray ao amin’ny Baiboly.';

  @override
  String get listenEnglish => 'Henoy amin’ny teny anglisy';

  @override
  String get noEnglishVoice =>
      'Mbola tsy misy feo anglisy ao amin’ity finday ity, ka tsy azo vakiana mafy ny toko.';

  @override
  String get installVoiceHint =>
      'Sokafy ny fikirana momba ny feo ary alaivo ny feo anglisy. Mila Internet indray mandeha monja izany; aorian’izay dia mandeha na tsy misy Internet aza ny feo.';

  @override
  String get openSpeechSettings => 'Sokafy ny fikirana momba ny feo';

  @override
  String get play => 'Alefa';

  @override
  String get pause => 'Ajanony';

  @override
  String get previousVerse => 'Andininy teo aloha';

  @override
  String get nextVerse => 'Andininy manaraka';

  @override
  String verseProgress(int number, int total) {
    return 'Andininy $number amin’ny $total';
  }
}
