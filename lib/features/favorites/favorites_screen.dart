import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/widgets/grouped_card.dart';
import '../../core/widgets/hasina_icon.dart';
import '../../l10n/app_localizations.dart';
import '../bible/books.dart';
import '../hymns/hymn_repository.dart';
import 'favorites_repository.dart';

/// App bar toggle that saves or removes [favorite]. A filled tint marks the
/// saved state, the label says what a tap will do, and screen readers hear
/// it as a toggle.
class SaveButton extends ConsumerWidget {
  const SaveButton({
    super.key,
    required this.favorite,
    required this.icon,
    required this.tint,
    required this.addLabel,
    required this.removeLabel,
  });

  final Favorite favorite;
  final HasinaIcons icon;

  /// Color of the saved state, matching the row in the Favorites list.
  final Color tint;
  final String addLabel;
  final String removeLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(isSavedProvider(favorite.ref)).value ?? false;
    final theme = Theme.of(context);

    return Semantics(
      toggled: saved,
      child: IconButton(
        tooltip: saved ? removeLabel : addLabel,
        iconSize: 24,
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: saved ? tint.withValues(alpha: 0.12) : null,
          foregroundColor: saved
              ? tint
              : theme.extension<HasinaColors>()!.textSecondary,
        ),
        onPressed: () =>
            ref.read(favoritesRepositoryProvider).toggle(favorite.ref),
        icon: HasinaIcon(icon),
      ),
    );
  }
}

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;
    final favorites = ref.watch(favoritesProvider).value;
    final hymns = [...?favorites?.whereType<HymnFavorite>()];
    final chapters = [...?favorites?.whereType<ChapterBookmark>()];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.navFavorites,
                style: theme.textTheme.headlineLarge,
              ),
            ),
            if (favorites != null && favorites.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Text(
                  l10n.favoritesEmpty,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            if (hymns.isNotEmpty) ...[
              _Section(l10n.navHymns),
              GroupedCard(
                indent: 80,
                children: [for (final h in hymns) _HymnRow(favorite: h)],
              ),
            ],
            if (chapters.isNotEmpty) ...[
              _Section(l10n.bookmarkedChapters),
              GroupedCard(
                indent: 80,
                children: [for (final c in chapters) _ChapterRow(bookmark: c)],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.extension<HasinaColors>()!.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _HymnRow extends ConsumerWidget {
  const _HymnRow({required this.favorite});

  final HymnFavorite favorite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final collection =
        ref
            .watch(hymnRepositoryProvider)
            .collections
            .where((c) => c.id == favorite.collectionId)
            .firstOrNull
            ?.name ??
        favorite.collectionId;
    final title = '$collection ${favorite.number}';

    return _Row(
      icon: HasinaIcons.heart,
      tint: Theme.of(context).extension<HasinaColors>()!.accent,
      title: title,
      removeLabel: '${l10n.removeFavorite}, $title',
      onOpen: () =>
          context.go('/hymns/${favorite.collectionId}/${favorite.number}'),
      onRemove: () =>
          ref.read(favoritesRepositoryProvider).remove(favorite.ref),
    );
  }
}

class _ChapterRow extends ConsumerWidget {
  const _ChapterRow({required this.bookmark});

  final ChapterBookmark bookmark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final title =
        '${bibleBooks[bookmark.book - 1].name(lang)} ${bookmark.chapter}';

    return _Row(
      icon: HasinaIcons.bookmark,
      tint: Theme.of(context).colorScheme.primary,
      title: title,
      removeLabel: '${l10n.removeBookmark}, $title',
      onOpen: () => context.go('/bible/${bookmark.book}/${bookmark.chapter}'),
      onRemove: () =>
          ref.read(favoritesRepositoryProvider).remove(bookmark.ref),
    );
  }
}

/// Opens on tap; a visible trash button removes it (no swipe-only action).
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.tint,
    required this.title,
    required this.removeLabel,
    required this.onOpen,
    required this.onRemove,
  });

  final HasinaIcons icon;
  final Color tint;
  final String title;
  final String removeLabel;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;

    return InkWell(
      onTap: onOpen,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(child: HasinaIcon(icon, color: tint)),
              ),
              const SizedBox(width: 16),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              IconButton(
                tooltip: removeLabel,
                style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: colors.textSecondary,
                ),
                onPressed: onRemove,
                icon: const HasinaIcon(HasinaIcons.trash),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
