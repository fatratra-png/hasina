import 'package:drift/drift.dart';

part 'user_database.g.dart';

/// The user's own data. Kept in a separate file from content so a content
/// update can never touch it.
class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Stable content reference that survives content updates, e.g.
  /// 'bible:mg1865:19:23:1' or 'hymn:ffpm:1'.
  TextColumn get ref => text().unique()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [Bookmarks])
class UserDatabase extends _$UserDatabase {
  UserDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Every schema bump adds a step here; user data is never dropped.
    onUpgrade: (m, from, to) async {},
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
