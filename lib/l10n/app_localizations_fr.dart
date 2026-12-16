// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'HASINA';

  @override
  String get navHome => 'Accueil';

  @override
  String get navBible => 'Bible';

  @override
  String get navHymns => 'Cantiques';

  @override
  String get navFavorites => 'Favoris';

  @override
  String get navSettings => 'Réglages';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get followPhone => 'Comme le téléphone';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsReadingSize => 'Taille du texte de lecture';

  @override
  String get textSmaller => 'Réduire le texte';

  @override
  String get textLarger => 'Agrandir le texte';

  @override
  String get readingPreview =>
      'L’Éternel est mon berger: je ne manquerai de rien.';

  @override
  String get readingPreviewRef => 'Psaume 23:1';

  @override
  String get largeMode => 'Mode grand affichage';

  @override
  String get largeModeHint => 'Boutons et textes plus grands partout';

  @override
  String get settingsLicenses => 'Licences et sources';

  @override
  String get homeWelcome => 'Bienvenue';

  @override
  String get verseOfTheDay => 'Verset du jour';

  @override
  String get sampleBadge => 'Exemple';

  @override
  String get continueReading => 'Continuer la lecture';

  @override
  String get bibleLanguages => 'Malgache · Français · Anglais';

  @override
  String get hymnCollections => 'FFPM · Fanampiny · Antema';

  @override
  String get oldTestament => 'Ancien Testament';

  @override
  String get newTestament => 'Nouveau Testament';

  @override
  String chapterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$_temp0';
  }

  @override
  String chapterLabel(int number) {
    return 'Chapitre $number';
  }

  @override
  String get previousChapter => 'Chapitre précédent';

  @override
  String get nextChapter => 'Chapitre suivant';

  @override
  String get chapterUnavailable =>
      'Ce chapitre n’est pas encore installé. Dans ce prototype, seul le Psaume 23 a son texte.';

  @override
  String get openSampleChapter => 'Ouvrir le Psaume 23';

  @override
  String get translationsTitle => 'Traductions';

  @override
  String get hymnSearchHint => 'Numéro, titre ou paroles';

  @override
  String get allCollections => 'Tous';

  @override
  String get noHymnFound => 'Aucun cantique trouvé.';

  @override
  String get chorus => 'Refrain';

  @override
  String verseLabel(int number) {
    return 'Couplet $number';
  }

  @override
  String get previousHymn => 'Cantique précédent';

  @override
  String get nextHymn => 'Cantique suivant';

  @override
  String hymnLabel(int number) {
    return 'Cantique $number';
  }

  @override
  String get fullScreen => 'Plein écran';

  @override
  String get exitFullScreen => 'Quitter le plein écran';

  @override
  String get sampleHymnsNotice =>
      'Cantiques d’exemple : les vrais cantiques sont ajoutés en privé sur le téléphone.';

  @override
  String get addFavorite => 'Ajouter aux favoris';

  @override
  String get removeFavorite => 'Retirer des favoris';

  @override
  String get addBookmark => 'Marquer ce chapitre';

  @override
  String get removeBookmark => 'Retirer le marque-page';

  @override
  String get bookmarkedChapters => 'Chapitres marqués';

  @override
  String get favoritesEmpty =>
      'Rien d’enregistré pour l’instant. Touchez le cœur d’un cantique ou le marque-page d’un chapitre de la Bible.';

  @override
  String get listenEnglish => 'Écouter en anglais';

  @override
  String get noEnglishVoice =>
      'Aucune voix anglaise n’est encore installée sur ce téléphone : le chapitre ne peut pas être lu à voix haute.';

  @override
  String get installVoiceHint =>
      'Ouvrez les réglages de synthèse vocale et téléchargez une voix anglaise. Il faut Internet une seule fois ; ensuite, l’audio fonctionne hors ligne.';

  @override
  String get openSpeechSettings => 'Ouvrir les réglages vocaux';

  @override
  String get play => 'Lecture';

  @override
  String get pause => 'Pause';

  @override
  String get previousVerse => 'Verset précédent';

  @override
  String get nextVerse => 'Verset suivant';

  @override
  String verseProgress(int number, int total) {
    return 'Verset $number sur $total';
  }
}
