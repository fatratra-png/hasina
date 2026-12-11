import 'package:drift/drift.dart';

part 'content_database.g.dart';

/// Bundled, read-only content (Bibles, hymns). Rebuilt from content
/// packages, so it never holds anything the user created.
class Translations extends Table {
  TextColumn get id => text()(); // e.g. 'mg1865', 'fraLSG', 'engwebp'
  TextColumn get name => text()();
  TextColumn get language => text()(); // 'mg' | 'fr' | 'en'
  TextColumn get license => text()();
  TextColumn get source => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Verses extends Table {
  TextColumn get translationId => text().references(Translations, #id)();
  IntColumn get book => integer()(); // 1 = Genesis … 66 = Revelation
  IntColumn get chapter => integer()();
  IntColumn get verse => integer()();
  TextColumn get body => text()();

  @override
  Set<Column<Object>> get primaryKey => {translationId, book, chapter, verse};
}

@DriftDatabase(tables: [Translations, Verses])
class ContentDatabase extends _$ContentDatabase {
  ContentDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
