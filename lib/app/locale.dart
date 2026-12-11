import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../l10n/app_localizations.dart';

/// Malagasy is the default for any system language HASINA does not support.
const fallbackLocale = Locale('mg');

Locale resolveLocale(Locale? system, Iterable<Locale> supported) {
  for (final locale in supported) {
    if (locale.languageCode == system?.languageCode) return locale;
  }
  return fallbackLocale;
}

/// Flutter ships no Material/Cupertino/Widgets strings for Malagasy,
/// so those widgets (dialogs, pickers) use French when the UI is Malagasy.
class _FrenchFallback<T> extends LocalizationsDelegate<T> {
  const _FrenchFallback(this.inner);

  final LocalizationsDelegate<T> inner;

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'mg' || inner.isSupported(locale);

  @override
  Future<T> load(Locale locale) =>
      inner.load(locale.languageCode == 'mg' ? const Locale('fr') : locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<T> old) => false;
}

const List<LocalizationsDelegate<Object>> localizationsDelegates = [
  AppLocalizations.delegate,
  _FrenchFallback<MaterialLocalizations>(GlobalMaterialLocalizations.delegate),
  _FrenchFallback<CupertinoLocalizations>(
    GlobalCupertinoLocalizations.delegate,
  ),
  _FrenchFallback<WidgetsLocalizations>(GlobalWidgetsLocalizations.delegate),
];
