import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('shows the sample verse and opens Bible and Hymns', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.bySemanticsLabel('HASINA'), findsOneWidget);
    expect(find.textContaining('(Exemple)'), findsOneWidget);
    expect(find.text('Continuer la lecture'), findsOneWidget);

    await tester.tap(find.text('FFPM · Fanampiny · Antema'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Cantiques'),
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
