import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/hasina_icon.dart';
import '../core/widgets/placeholder_screen.dart';
import '../features/home/home_screen.dart';
import '../features/settings/settings_screen.dart';
import '../l10n/app_localizations.dart';

/// One branch per bottom-navigation tab; each keeps its own back stack.
GoRouter createRouter() => GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _TabShell(shell: shell),
      branches: [
        for (final tab in _Tab.values)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/${tab.name}',
                builder: (context, state) => switch (tab) {
                  _Tab.home => const HomeScreen(),
                  _Tab.settings => const SettingsScreen(),
                  _ => PlaceholderScreen(title: tab.label(context)),
                },
              ),
            ],
          ),
      ],
    ),
  ],
);

enum _Tab {
  home,
  bible,
  hymns,
  favorites,
  settings;

  String label(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (this) {
      home => l10n.navHome,
      bible => l10n.navBible,
      hymns => l10n.navHymns,
      favorites => l10n.navFavorites,
      settings => l10n.navSettings,
    };
  }

  HasinaIcons get icon => switch (this) {
    home => HasinaIcons.home,
    bible => HasinaIcons.book,
    hymns => HasinaIcons.music,
    favorites => HasinaIcons.heart,
    settings => HasinaIcons.gears,
  };
}

class _TabShell extends StatelessWidget {
  const _TabShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          for (final tab in _Tab.values)
            NavigationDestination(
              icon: HasinaIcon(tab.icon),
              label: tab.label(context),
            ),
        ],
      ),
    );
  }
}
