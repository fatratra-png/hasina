import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hasina/core/widgets/hasina_icon.dart';

void main() {
  test('every icon has an SVG asset', () {
    for (final icon in HasinaIcons.values) {
      expect(File(icon.asset).existsSync(), isTrue, reason: icon.asset);
    }
  });

  testWidgets('is silent for screen readers unless given a label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Row(
          children: [
            HasinaIcon(HasinaIcons.heart),
            HasinaIcon(HasinaIcons.play, semanticLabel: 'Play'),
          ],
        ),
      ),
    );

    expect(find.bySemanticsLabel('Play'), findsOneWidget);
    expect(find.bySemanticsLabel('heart'), findsNothing);
    semantics.dispose();
  });
}
