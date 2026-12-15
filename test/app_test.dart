import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hasina/app/locale.dart';
import 'package:hasina/l10n/app_localizations.dart';

import 'helpers.dart';

void main() {
  group('resolveLocale', () {
    const supported = AppLocalizations.supportedLocales;

    test('follows a supported system language', () {
      expect(
        resolveLocale(const Locale('fr', 'FR'), supported).languageCode,
        'fr',
      );
      expect(
        resolveLocale(const Locale('en', 'US'), supported).languageCode,
        'en',
      );
    });

    test('falls back to Malagasy for anything else', () {
      expect(resolveLocale(const Locale('de'), supported), fallbackLocale);
      expect(resolveLocale(null, supported), fallbackLocale);
    });
  });

  testWidgets('shows five labelled tabs and switches between them', (
    tester,
  ) async {
    await pumpApp(tester);

    for (final label in [
      'Accueil',
      'Bible',
      'Cantiques',
      'Favoris',
      'Réglages',
    ]) {
      expect(inNavBar(label), findsOneWidget);
    }

    await tester.tap(inNavBar('Cantiques'));
    await tester.pumpAndSettle();
    // Large title on the Hymns screen plus the tab label.
    expect(find.text('Cantiques'), findsNWidgets(2));
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('runs in Malagasy with French Material fallback', (tester) async {
    await pumpApp(tester, locale: const Locale('mg'));

    expect(inNavBar('Baiboly'), findsOneWidget);
    final context = tester.element(find.byType(NavigationBar));
    expect(MaterialLocalizations.of(context).cancelButtonLabel, 'Annuler');
  });

  testWidgets('survives a 2x system font scale without overflow', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, locale: const Locale('mg'));
    expect(tester.takeException(), isNull);
  });
}
