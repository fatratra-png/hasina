import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/user_database.dart';

/// Something the user saved, identified by a stable content reference so a
/// content update can never orphan it.
@immutable
sealed class Favorite {
  const Favorite();

  String get ref;

  /// `hymn:<collection>:<number>` or `bible:<book>:<chapter>`; anything
  /// else (a newer kind, a damaged row) is skipped rather than crashing.
  static Favorite? parse(String ref) {
    final parts = ref.split(':');
    if (parts.length != 3) return null;
    final n = int.tryParse(parts[2]);
    if (n == null || n < 1) return null;
    return switch (parts[0]) {
      'hymn' when parts[1].isNotEmpty => HymnFavorite(parts[1], n),
      'bible' => switch (int.tryParse(parts[1])) {
        final book? when book >= 1 && book <= 66 => ChapterBookmark(book, n),
        _ => null,
      },
      _ => null,
    };
  }
}

final class HymnFavorite extends Favorite {
  const HymnFavorite(this.collectionId, this.number);

  final String collectionId;
  final int number;

  @override
  String get ref => 'hymn:$collectionId:$number';
}

final class ChapterBookmark extends Favorite {
  const ChapterBookmark(this.book, this.chapter);

  final int book;
  final int chapter;

  @override
  String get ref => 'bible:$book:$chapter';
}

class FavoritesRepository {
  const FavoritesRepository(this._db);

  final UserDatabase _db;

  /// Newest first.
  Stream<List<Favorite>> watchAll() =>
      (_db.select(_db.bookmarks)..orderBy([
            (b) => OrderingTerm.desc(b.createdAt),
            (b) => OrderingTerm.desc(b.id),
          ]))
          .watch()
          .map((rows) => [for (final r in rows) ?Favorite.parse(r.ref)]);

  Stream<bool> watchSaved(String ref) => (_db.select(
    _db.bookmarks,
  )..where((b) => b.ref.equals(ref))).watch().map((rows) => rows.isNotEmpty);

  Future<void> toggle(String ref) => _db.transaction(() async {
    final removed = await (_db.delete(
      _db.bookmarks,
    )..where((b) => b.ref.equals(ref))).go();
    if (removed == 0) {
      await _db.into(_db.bookmarks).insert(BookmarksCompanion.insert(ref: ref));
    }
  });

  Future<void> remove(String ref) =>
      (_db.delete(_db.bookmarks)..where((b) => b.ref.equals(ref))).go();
}

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepository(ref.watch(userDatabaseProvider)),
);

final favoritesProvider = StreamProvider<List<Favorite>>(
  (ref) => ref.watch(favoritesRepositoryProvider).watchAll(),
);

final isSavedProvider = StreamProvider.family<bool, String>(
  (ref, id) => ref.watch(favoritesRepositoryProvider).watchSaved(id),
);
