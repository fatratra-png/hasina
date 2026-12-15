import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hasina/data/user_database.dart';
import 'package:hasina/features/favorites/favorites_repository.dart';

import '../helpers.dart';

void main() {
  test('parses stable refs and skips unknown or damaged ones', () {
    expect(Favorite.parse('hymn:ffpm:12'), isA<HymnFavorite>());
    expect(Favorite.parse('bible:19:23'), isA<ChapterBookmark>());
    expect(Favorite.parse('hymn:ffpm:12')!.ref, 'hymn:ffpm:12');
    for (final bad in [
      'bible:67:1',
      'bible:0:1',
      'hymn::3',
      'hymn:ffpm:0',
      'hymn:ffpm:x',
      'note:1:2',
      'bible:mg1865:19:23:1',
      '',
    ]) {
      expect(Favorite.parse(bad), isNull, reason: bad);
    }
  });

  test('toggle saves then removes, newest first', () async {
    final db = UserDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = FavoritesRepository(db);

    await repo.toggle('hymn:ffpm:1');
    await repo.toggle('bible:19:23');
    expect((await repo.watchAll().first).map((f) => f.ref), [
      'bible:19:23',
      'hymn:ffpm:1',
    ]);
    expect(await repo.watchSaved('hymn:ffpm:1').first, isTrue);

    await repo.toggle('hymn:ffpm:1');
    expect(await repo.watchSaved('hymn:ffpm:1').first, isFalse);
    expect((await repo.watchAll().first).map((f) => f.ref), ['bible:19:23']);
  });

  Future<void> go(WidgetTester tester, String location) async {
    GoRouter.of(tester.element(find.byType(NavigationBar))).go(location);
    await tester.pumpAndSettle();
  }

  testWidgets('save a hymn and a chapter, open and remove them in Favorites', (
    tester,
  ) async {
    await pumpApp(tester);
    await go(tester, '/favorites');
    expect(find.textContaining('Rien d’enregistré'), findsOneWidget);

    await go(tester, '/hymns/ffpm/3');
    await tester.tap(find.byTooltip('Ajouter aux favoris'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);

    await go(tester, '/bible/19/23');
    await tester.tap(find.byTooltip('Marquer ce chapitre'));
    await tester.pumpAndSettle();

    await tester.tap(inNavBar('Favoris'));
    await tester.pumpAndSettle();
    expect(find.text('FFPM 3'), findsOneWidget);
    expect(find.text('Chapitres marqués'), findsOneWidget);
    expect(find.text('Psaumes 23'), findsOneWidget);

    await tester.tap(find.byTooltip('Retirer des favoris, FFPM 3'));
    await tester.pumpAndSettle();
    expect(find.text('FFPM 3'), findsNothing);

    await tester.tap(find.text('Psaumes 23'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Retirer le marque-page'), findsOneWidget);
  });
}
