import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class Translation {
  const Translation(this.id, this.languageCode, this.name);

  final String id;
  final String languageCode;
  final String name;
}

/// Bundled public-domain translations (docs/product-spec.md §8).
const translations = [
  Translation('mg1865', 'mg', 'Baiboly Malagasy 1865'),
  Translation('fraLSG', 'fr', 'Louis Segond 1910'),
  Translation('engwebp', 'en', 'World English Bible'),
];

@immutable
class Verse {
  const Verse(this.number, this.text);

  final int number;
  final String text;
}

abstract interface class BibleRepository {
  /// The chapter's verses, or `null` when that chapter is not installed.
  Future<List<Verse>?> chapter(String translationId, int book, int chapter);
}

final bibleRepositoryProvider = Provider<BibleRepository>(
  (ref) => const SampleBibleRepository(),
);

/// Prototype data until the content import (Phase 3): Psalm 23 only, taken
/// verbatim from the Mg1865 module, eBible fraLSG and eBible engwebp.
class SampleBibleRepository implements BibleRepository {
  const SampleBibleRepository();

  static const sampleBook = 19;
  static const sampleChapter = 23;

  static const _psalm23 = {
    'mg1865': [
      'Jehovah no Mpiandry ahy, tsy hanan-java-mahory aho,',
      'Mampandry ahy amin’ ny ahi-maitso Izy; mitondra ahy eo amoron’ ny rano fialan-tsasatra Izy.',
      'Mamelombelona ny fanahiko Izy; mitarika ahy amin’ ny lalan’ ny fahamarinana noho ny anarany Izy.',
      'Eny, na dia mandeha mamaky ny lohasaha aloky ny fahafatesana aza aho, dia tsy hatahotra ny loza aho, fa Hianao no amiko; ny tsorakazonao sy ny tehinao, ireo no mahafa-tahotra ahy.',
      'Mamelatra latabatra eo anoloako eo imason’ ny fahavaloko Hianao; manosotra diloilo ny lohako Hianao; ny kapoakako feno dia feno.',
      'Eny tokoa, fahasoavana sy famindram-po no hanaraka ahy amin’ ny andro rehetra hiainako, dia hitoetra ao an-tranon’ i Jehovah andro lava aho.',
    ],
    'fraLSG': [
      'Cantique de David. L’Éternel est mon berger: je ne manquerai de rien.',
      'Il me fait reposer dans de verts pâturages, Il me dirige près des eaux paisibles.',
      'Il restaure mon âme, Il me conduit dans les sentiers de la justice, A cause de son nom.',
      'Quand je marche dans la vallée de l’ombre de la mort, Je ne crains aucun mal, car tu es avec moi: Ta houlette et ton bâton me rassurent.',
      'Tu dresses devant moi une table, En face de mes adversaires; Tu oins d’huile ma tête, Et ma coupe déborde.',
      'Oui, le bonheur et la grâce m’accompagneront Tous les jours de ma vie, Et j’habiterai dans la maison de l’Éternel Jusqu’à la fin de mes jours.',
    ],
    'engwebp': [
      'A Psalm by David. The LORD is my shepherd; I shall lack nothing.',
      'He makes me lie down in green pastures. He leads me beside still waters.',
      'He restores my soul. He guides me in the paths of righteousness for his name’s sake.',
      'Even though I walk through the valley of the shadow of death, I will fear no evil, for you are with me. Your rod and your staff, they comfort me.',
      'You prepare a table before me in the presence of my enemies. You anoint my head with oil. My cup runs over.',
      'Surely goodness and loving kindness shall follow me all the days of my life, and I will dwell in the LORD’s house forever.',
    ],
  };

  @override
  Future<List<Verse>?> chapter(
    String translationId,
    int book,
    int chapter,
  ) async {
    if (book != sampleBook || chapter != sampleChapter) return null;
    final verses = _psalm23[translationId];
    return verses == null
        ? null
        : [for (final (i, text) in verses.indexed) Verse(i + 1, text)];
  }
}
