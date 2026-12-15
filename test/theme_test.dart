import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hasina/app/theme.dart';

double contrast(Color a, Color b) {
  final hi = a.computeLuminance() > b.computeLuminance() ? a : b;
  final lo = identical(hi, a) ? b : a;
  return (hi.computeLuminance() + .05) / (lo.computeLuminance() + .05);
}

void main() {
  for (final brightness in Brightness.values) {
    test('selected chip label is readable (${brightness.name})', () {
      final theme = buildTheme(brightness);
      final label = theme.chipTheme.labelStyle!.color! as WidgetStateColor;
      final selected = label.resolve({WidgetState.selected});
      expect(
        contrast(selected, theme.chipTheme.selectedColor!),
        greaterThanOrEqualTo(7),
      );
    });

    test('Encre bleue ${brightness.name} meets the contrast targets', () {
      final theme = buildTheme(brightness);
      final colors = theme.extension<HasinaColors>()!;
      final scheme = theme.colorScheme;

      expect(
        contrast(scheme.onSurface, colors.background),
        greaterThanOrEqualTo(7),
      );
      expect(
        contrast(scheme.onSurface, scheme.surface),
        greaterThanOrEqualTo(7),
      );
      expect(
        contrast(colors.textSecondary, colors.background),
        greaterThanOrEqualTo(7),
      );
      // Search hints and tonal buttons sit on the grouped fill.
      expect(
        contrast(colors.textSecondary, colors.fill),
        greaterThanOrEqualTo(4.5),
      );
      expect(contrast(scheme.onSurface, colors.fill), greaterThanOrEqualTo(7));
      expect(
        contrast(scheme.onPrimary, scheme.primary),
        greaterThanOrEqualTo(4.5),
      );
    });
  }
}
