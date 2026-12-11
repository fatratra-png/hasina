import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/preferences.dart';
import '../../app/theme.dart';
import '../../core/widgets/hasina_icon.dart';
import '../../core/widgets/wordmark.dart';
import '../../l10n/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final largeMode = ref.watch(preferencesProvider.select((p) => p.largeMode));
    final readingSize = ref.watch(
      preferencesProvider.select((p) => p.readingSize),
    );

    final shortcuts = [
      _Shortcut(
        icon: HasinaIcons.book,
        title: l10n.navBible,
        subtitle: l10n.bibleLanguages,
        onTap: () => context.go('/bible'),
      ),
      _Shortcut(
        icon: HasinaIcons.music,
        title: l10n.navHymns,
        subtitle: l10n.hymnCollections,
        onTap: () => context.go('/hymns'),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            const Wordmark(),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.homeWelcome,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 24),
            _VerseCard(fontSize: readingSize),
            const SizedBox(height: 24),
            // Large Mode keeps only the verse and two big shortcuts.
            if (!largeMode) ...[
              FilledButton.icon(
                onPressed: () => context.go('/bible'),
                icon: const HasinaIcon(HasinaIcons.book),
                label: Text(l10n.continueReading),
              ),
              const SizedBox(height: 16),
            ],
            for (final s in shortcuts) ...[s, const SizedBox(height: 12)],
          ],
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${l10n.verseOfTheDay} · ${l10n.readingPreviewRef}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.accent,
                ),
              ),
              Text(
                '(${l10n.sampleBadge})',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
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
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final HasinaIcons icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;

    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: HasinaIcon(
                    icon,
                    size: 28,
                    color: theme.colorScheme.primary,
                  ),
                ),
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
              HasinaIcon(HasinaIcons.chevronRight, color: colors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
