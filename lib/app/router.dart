import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/hasina_icon.dart';
import '../features/audio/audio_screen.dart';
import '../features/bible/bible_screens.dart';
import '../features/favorites/favorites_screen.dart';
import '../features/bible/books.dart';
import '../features/home/home_screen.dart';
import '../features/hymns/hymn_screens.dart';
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
                  _Tab.bible => const BooksScreen(),
                  _Tab.hymns => const HymnsScreen(),
                  _Tab.favorites => const FavoritesScreen(),
                  _Tab.settings => const SettingsScreen(),
                },
                routes: switch (tab) {
                  _Tab.bible => _bibleRoutes,
                  _Tab.hymns => [
                    GoRoute(
                      path: ':collection/:number',
                      redirect: _validHymn,
                      builder: (context, state) => HymnReaderScreen(
                        collectionId: state.pathParameters['collection']!,
                        number: int.parse(state.pathParameters['number']!),
                      ),
                    ),
                  ],
                  _ => const [],
                },
              ),
            ],
          ),
      ],
    ),
    // Outside the shell so it covers the navigation bar.
    GoRoute(
      path: '/hymn-full/:collection/:number',
      redirect: _validHymn,
      builder: (context, state) => HymnFullScreen(
        collectionId: state.pathParameters['collection']!,
        number: int.parse(state.pathParameters['number']!),
      ),
    ),
  ],
);

String? _validHymn(BuildContext context, GoRouterState state) {
  final n = int.tryParse(state.pathParameters['number'] ?? '');
  return n == null || n < 1 ? '/hymns' : null;
}

BibleBook? _book(GoRouterState state) {
  final id = int.tryParse(state.pathParameters['book'] ?? '');
  return id != null && id >= 1 && id <= bibleBooks.length
      ? bibleBooks[id - 1]
      : null;
}

int? _chapter(GoRouterState state, BibleBook book) {
  final c = int.tryParse(state.pathParameters['chapter'] ?? '');
  return c != null && c >= 1 && c <= book.chapters ? c : null;
}

/// `/bible/:book/:chapter`; unknown books or chapters fall back to `/bible`.
final _bibleRoutes = [
  GoRoute(
    path: ':book',
    redirect: (context, state) => _book(state) == null ? '/bible' : null,
    builder: (context, state) => ChaptersScreen(book: _book(state)!),
    routes: [
      GoRoute(
        path: ':chapter',
        redirect: (context, state) {
          final book = _book(state);
          return book == null || _chapter(state, book) == null
              ? '/bible'
              : null;
        },
        builder: (context, state) {
          final book = _book(state)!;
          return ReaderScreen(book: book, chapter: _chapter(state, book)!);
        },
        routes: [
          GoRoute(
            path: 'audio',
            builder: (context, state) {
              final book = _book(state)!;
              return AudioScreen(book: book, chapter: _chapter(state, book)!);
            },
          ),
        ],
      ),
    ],
  ),
];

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
      // Content scrolls under the translucent bar; lists get its height as
      // bottom padding through MediaQuery.
      extendBody: true,
      body: shell,
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: NavigationBar(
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
        ),
      ),
    );
  }
}
