import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import 'locale.dart';
import 'preferences.dart';
import 'router.dart';
import 'theme.dart';

/// Extra text scale on top of the system setting when Large Mode is on.
const largeModeScale = 1.2;

class HasinaApp extends ConsumerStatefulWidget {
  const HasinaApp({super.key});

  @override
  ConsumerState<HasinaApp> createState() => _HasinaAppState();
}

class _HasinaAppState extends ConsumerState<HasinaApp> {
  late final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(preferencesProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: prefs.themeMode,
      locale: prefs.languageCode == null ? null : Locale(prefs.languageCode!),
      localizationsDelegates: localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: resolveLocale,
      routerConfig: _router,
      builder: (context, child) {
        if (!prefs.largeMode) return child!;
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(
              media.textScaler.scale(1) * largeModeScale,
            ),
          ),
          child: child!,
        );
      },
    );
  }
}
