import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hasina/features/hymns/hymn_repository.dart';

import '../helpers.dart';

void main() {
  group('sample hymn search', () {
    final repo = SampleHymnRepository();

    test('matches by number, title and lyrics', () async {
      expect(
        (await repo.search(
          collectionId: 'ffpm',
          query: '7',
        )).map((h) => h.number),
        [7],
      );
      expect(await repo.search(query: 'santionany 12'), hasLength(3));
      expect(await repo.search(query: 'FIVERENANY'), isNotEmpty);
      expect(await repo.search(query: 'zzz'), isEmpty);
    });

    test('filters by collection', () async {
      final hymns = await repo.search(collectionId: 'antema');
      expect(hymns.every((h) => h.collectionId == 'antema'), isTrue);
    });
  });

  testWidgets('search, open a hymn, read verse and chorus, go full screen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(inNavBar('Cantiques'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cantiques d’exemple'), findsOneWidget);

    await tester.tap(find.text('Antema'));
    await tester.enterText(find.byType(TextField), '3');
    await tester.pumpAndSettle();
    expect(find.text('Hira santionany 3'), findsOneWidget);

    await tester.tap(find.text('Hira santionany 3'));
    await tester.pumpAndSettle();
    expect(find.text('Antema 3'), findsOneWidget);
    expect(find.text('Cantique 3'), findsOneWidget);
    expect(find.text('Couplet 1'), findsOneWidget);
    expect(find.text('Refrain'), findsWidgets);

    await tester.tap(find.byTooltip('Plein écran'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.byTooltip('Quitter le plein écran'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Cantique suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Antema 4'), findsOneWidget);
    expect(find.text('Refrain'), findsNothing);
  });

  testWidgets('hymn bar fits a narrow phone with large system fonts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester);
    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/hymns/ffpm/2');
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Cantique précédent'));
    await tester.pumpAndSettle();
    expect(find.text('FFPM 1'), findsOneWidget);
  });
}
