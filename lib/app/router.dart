import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/placeholder_screen.dart';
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
                builder: (context, state) =>
                    PlaceholderScreen(title: tab.label(context)),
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

  // shortcut: Material icons until the Papicons font lands in Phase 2.
  IconData get icon => switch (this) {
    home => Icons.home_rounded,
    bible => Icons.menu_book_rounded,
    hymns => Icons.music_note_rounded,
    favorites => Icons.favorite_rounded,
    settings => Icons.settings_rounded,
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
              icon: Icon(tab.icon),
              label: tab.label(context),
            ),
        ],
      ),
    );
  }
}
