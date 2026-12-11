import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class HymnCollection {
  const HymnCollection(this.id, this.name);

  final String id;
  final String name;
}

enum HymnPartKind { verse, chorus }

@immutable
class HymnPart {
  const HymnPart(this.kind, this.lines, {this.number});

  final HymnPartKind kind;

  /// Verse number; `null` for a chorus.
  final int? number;
  final List<String> lines;
}

@immutable
class Hymn {
  const Hymn(this.collectionId, this.number, this.title, this.parts);

  final String collectionId;
  final int number;
  final String title;
  final List<HymnPart> parts;
}

abstract interface class HymnRepository {
  List<HymnCollection> get collections;

  /// Hymns of [collectionId] (all collections when `null`) whose number,
  /// title or lyrics match [query]; every hymn when [query] is blank.
  Future<List<Hymn>> search({String? collectionId, String query = ''});

  Future<Hymn?> hymn(String collectionId, int number);
}

final hymnRepositoryProvider = Provider<HymnRepository>(
  (ref) => SampleHymnRepository(),
);

/// Placeholder hymns until private hymn packages are imported (Phase 4).
/// The repository is public, so no real hymn text is ever committed here.
class SampleHymnRepository implements HymnRepository {
  SampleHymnRepository() : _hymns = _build();

  final List<Hymn> _hymns;

  @override
  final collections = const [
    HymnCollection('ffpm', 'FFPM'),
    HymnCollection('fanampiny', 'Fihirana Fanampiny'),
    HymnCollection('antema', 'Antema'),
  ];

  static List<Hymn> _build() => [
    for (final c in ['ffpm', 'fanampiny', 'antema'])
      for (var n = 1; n <= 12; n++)
        Hymn(c, n, 'Hira santionany $n', [
          for (var v = 1; v <= 3; v++) ...[
            HymnPart(HymnPartKind.verse, number: v, [
              'Andininy $v, andalana voalohany,',
              'andalana faharoa amin’ ny hira $n,',
              'andalana fahatelo,',
              'andalana fahefatra.',
            ]),
            if (n.isOdd)
              const HymnPart(HymnPartKind.chorus, [
                'Fiverenany, andalana voalohany,',
                'fiverenany, andalana faharoa.',
              ]),
          ],
        ]),
  ];

  static String _fold(String s) => s.toLowerCase().replaceAll('’', "'");

  @override
  Future<List<Hymn>> search({String? collectionId, String query = ''}) async {
    final q = _fold(query.trim());
    final number = int.tryParse(q);
    return [
      for (final h in _hymns)
        if (collectionId == null || h.collectionId == collectionId)
          if (q.isEmpty ||
              h.number == number ||
              _fold(h.title).contains(q) ||
              h.parts.any((p) => p.lines.any((l) => _fold(l).contains(q))))
            h,
    ];
  }

  @override
  Future<Hymn?> hymn(String collectionId, int number) async {
    for (final h in _hymns) {
      if (h.collectionId == collectionId && h.number == number) return h;
    }
    return null;
  }
}
