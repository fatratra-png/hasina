import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hasina/data/content_database.dart';
import 'package:hasina/data/user_database.dart';

void main() {
  test('content database stores and reads a verse', () async {
    final db = ContentDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await db
        .into(db.translations)
        .insert(
          TranslationsCompanion.insert(
            id: 'mg1865',
            name: 'Baiboly 1865',
            language: 'mg',
            license: 'Public domain',
            source: 'CrossWire Mg1865',
          ),
        );
    await db
        .into(db.verses)
        .insert(
          VersesCompanion.insert(
            translationId: 'mg1865',
            book: 19,
            chapter: 23,
            verse: 1,
            body: 'Sample verse text',
          ),
        );

    final verse = await (db.select(
      db.verses,
    )..where((v) => v.book.equals(19) & v.chapter.equals(23))).getSingle();
    expect(verse.body, 'Sample verse text');
  });

  test('user database keeps one bookmark per reference', () async {
    final db = UserDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    const ref = 'bible:mg1865:19:23:1';

    await db.into(db.bookmarks).insert(BookmarksCompanion.insert(ref: ref));
    await expectLater(
      db.into(db.bookmarks).insert(BookmarksCompanion.insert(ref: ref)),
      throwsA(isA<SqliteException>()),
    );
    expect(await db.select(db.bookmarks).get(), hasLength(1));
  });
}
