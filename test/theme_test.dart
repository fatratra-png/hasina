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
      expect(
        contrast(scheme.onPrimary, scheme.primary),
        greaterThanOrEqualTo(4.5),
      );
    });
  }
}
