import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('shows the sample verse and opens Bible and Hymns', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.bySemanticsLabel('HASINA'), findsOneWidget);
    expect(find.text('Psaume 23:1 · Exemple'), findsOneWidget);
    expect(find.text('Continuer la lecture'), findsOneWidget);

    final hymns = find.text('FFPM · Fanampiny · Antema');
    await scrollToTop(tester, hymns);
    await tester.tap(hymns);
    await tester.pumpAndSettle();
    // Large title on the Hymns screen plus the tab label.
    expect(find.text('Cantiques'), findsNWidgets(2));
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('continue reading opens Psalm 23 in the reader', (tester) async {
    await pumpApp(tester);

    expect(find.text('Louis Segond 1910'), findsOneWidget);
    await tester.tap(find.text('Continuer la lecture'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Psaumes 23'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Large Mode keeps only the verse and two shortcuts', (
    tester,
  ) async {
    await pumpApp(tester, stored: {'largeMode': true});

    expect(find.text('Continuer la lecture'), findsNothing);
    expect(find.text('Malgache · Français · Anglais'), findsOneWidget);
  });
}
