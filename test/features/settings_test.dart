import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hasina/app/app.dart';

import '../helpers.dart';

Future<void> openSettings(WidgetTester tester, String label) async {
  await tester.tap(inNavBar(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('text size buttons change and persist the reading size', (
    tester,
  ) async {
    final prefs = await pumpApp(tester);
    await openSettings(tester, 'Réglages');

    expect(find.text('20'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Agrandir le texte'));
    await tester.pumpAndSettle();

    expect(find.text('22'), findsOneWidget);
    expect(prefs.getDouble('readingSize'), 22);
  });

  testWidgets('reading size stops at the bounds', (tester) async {
    await pumpApp(tester, stored: {'readingSize': 32.0});
    await openSettings(tester, 'Réglages');

    final larger = find.ancestor(
      of: find.bySemanticsLabel('Agrandir le texte'),
      matching: find.byType(OutlinedButton),
    );
    expect(tester.widget<OutlinedButton>(larger).onPressed, isNull);
  });

  testWidgets('choosing a language overrides the phone language', (
    tester,
  ) async {
    final prefs = await pumpApp(tester);
    await openSettings(tester, 'Réglages');

    await tester.ensureVisible(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(inNavBar('Settings'), findsOneWidget);
    expect(prefs.getString('languageCode'), 'en');
  });

  testWidgets('appearance choice is stored and announced as checked', (
    tester,
  ) async {
    final prefs = await pumpApp(tester);
    await openSettings(tester, 'Réglages');

    final dark = find.text('Sombre');
    await scrollToTop(tester, dark);
    await tester.tap(dark);
    await tester.pumpAndSettle();

    expect(prefs.getString('themeMode'), 'dark');
    expect(
      tester.getSemantics(find.text('Sombre')),
      isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true),
    );
  });

  testWidgets('stored preferences apply at startup', (tester) async {
    await pumpApp(
      tester,
      stored: {'themeMode': 'dark', 'languageCode': 'mg', 'largeMode': true},
    );

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(inNavBar('Fikirana'), findsOneWidget);

    final scale = MediaQuery.of(tester.element(find.byType(NavigationBar)))
        .textScaler
        .scale(1);
    expect(scale, largeModeScale);
  });
}
