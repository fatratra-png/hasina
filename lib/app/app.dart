import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'locale.dart';
import 'router.dart';
import 'theme.dart';

class HasinaApp extends StatefulWidget {
  const HasinaApp({super.key});

  @override
  State<HasinaApp> createState() => _HasinaAppState();
}

class _HasinaAppState extends State<HasinaApp> {
  late final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      localizationsDelegates: localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: resolveLocale,
      routerConfig: _router,
    );
  }
}
