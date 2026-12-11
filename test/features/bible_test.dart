import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hasina/features/bible/bible_repository.dart';
import 'package:hasina/features/bible/books.dart';

import '../helpers.dart';

void main() {
  test('canon has 66 books and the LSG/WEB chapter totals', () {
    expect(bibleBooks, hasLength(66));
    int total(bool ot) => bibleBooks
        .where((b) => b.isOldTestament == ot)
        .fold(0, (sum, b) => sum + b.chapters);
    expect(total(true), 929);
    expect(total(false), 260);
    expect(bibleBooks[18].name('mg'), 'Salamo');
    expect(bibleBooks[18].name('fr'), 'Psaumes');
  });

  test('sample repository serves Psalm 23 only', () async {
    const repo = SampleBibleRepository();
    for (final t in translations) {
      expect(await repo.chapter(t.id, 19, 23), hasLength(6));
    }
    expect(await repo.chapter('fraLSG', 19, 24), isNull);
  });

  Future<void> go(WidgetTester tester, String location) async {
    GoRouter.of(tester.element(find.byType(NavigationBar))).go(location);
    await tester.pumpAndSettle();
  }

  testWidgets('browse to Psalm 23, read in parallel, move between chapters', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(inNavBar('Bible'));
    await tester.pumpAndSettle();
    expect(find.text('Genèse'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Psaumes'), 300);
    await tester.tap(find.text('Psaumes'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.bySemanticsLabel('Chapitre 23'), 300);
    await tester.tap(find.bySemanticsLabel('Chapitre 23'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('je ne manquerai de rien', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('shepherd', findRichText: true), findsNothing);

    await tester.tap(find.bySemanticsLabel('World English Bible'));
    await tester.pumpAndSettle();
    expect(find.textContaining('shepherd', findRichText: true), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Chapitre suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Psaumes 24'), findsOneWidget);
    expect(find.text('Ouvrir le Psaume 23'), findsOneWidget);
  });

  testWidgets('invalid references fall back to the book list', (tester) async {
    await pumpApp(tester);
    await go(tester, '/bible/99');
    expect(find.text('Genèse'), findsOneWidget);
    await go(tester, '/bible/19/151');
    expect(find.text('Genèse'), findsOneWidget);
  });
}
