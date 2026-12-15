import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/preferences.dart';
import '../../app/theme.dart';
import '../../core/widgets/grouped_card.dart';
import '../../core/widgets/hasina_icon.dart';
import '../../core/widgets/wordmark.dart';
import '../../l10n/app_localizations.dart';
import '../bible/bible_repository.dart';
import '../bible/books.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;
    final largeMode = ref.watch(preferencesProvider.select((p) => p.largeMode));
    final readingSize = ref.watch(
      preferencesProvider.select((p) => p.readingSize),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            const Align(alignment: Alignment.centerLeft, child: Wordmark()),
            const SizedBox(height: 12),
            Semantics(
              header: true,
              child: Text(
                l10n.homeWelcome,
                style: theme.textTheme.headlineLarge,
              ),
            ),
            const SizedBox(height: 24),
            // Large Mode keeps only the verse and two big shortcuts.
            if (!largeMode) ...[
              const _ContinueCard(),
              const SizedBox(height: 24),
            ],
            _VerseCard(fontSize: readingSize),
            const SizedBox(height: 24),
            GroupedCard(
              indent: 80,
              children: [
                _Shortcut(
                  icon: HasinaIcons.book,
                  tint: theme.colorScheme.primary,
                  title: l10n.navBible,
                  subtitle: l10n.bibleLanguages,
                  onTap: () => context.go('/bible'),
                ),
                _Shortcut(
                  icon: HasinaIcons.music,
                  tint: colors.accent,
                  title: l10n.navHymns,
                  subtitle: l10n.hymnCollections,
                  onTap: () => context.go('/hymns'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Prototype: always resumes Psalm 23, the only sample chapter.
// shortcut: no reading history yet, read the last position from the user
// database once history exists.
class _ContinueCard extends StatelessWidget {
  const _ContinueCard();

  static const _book = 19;
  static const _chapter = 23;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = Localizations.localeOf(context).languageCode;
    final translation = translations.firstWhere(
      (t) => t.languageCode == language,
      orElse: () => translations.first,
    );
    final soft = scheme.onPrimary.withValues(alpha: 0.85);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          if (isLifted(theme))
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.22),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Material(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          highlightColor: scheme.onPrimary.withValues(alpha: 0.12),
          onTap: () => context.go('/bible/$_book/$_chapter'),
          child: Semantics(
            button: true,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.continueReading,
                    style: theme.textTheme.labelLarge?.copyWith(color: soft),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${bibleBooks[_book - 1].name(language)} $_chapter',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: scheme.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          translation.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: soft,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ExcludeSemantics(
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: scheme.onPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: HasinaIcon(
                              HasinaIcons.play,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Prototype: shows Psalm 23:1 marked as a sample until the daily verse
/// list (Phase 5) exists.
class _VerseCard extends StatelessWidget {
  const _VerseCard({required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: cardDecoration(theme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(
                  l10n.verseOfTheDay,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${l10n.readingPreviewRef} · ${l10n.sampleBadge}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.readingPreview,
            style: TextStyle(
              fontFamily: readingFontFamily,
              fontSize: fontSize,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.tint,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final HasinaIcons icon;
  final Color tint;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 76),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(child: HasinaIcon(icon, size: 26, color: tint)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleLarge),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              HasinaIcon(
                HasinaIcons.chevronRight,
                size: 22,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
