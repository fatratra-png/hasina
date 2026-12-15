import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/preferences.dart';
import '../../app/theme.dart';
import '../../core/widgets/grouped_card.dart';
import '../../core/widgets/hasina_icon.dart';
import '../../l10n/app_localizations.dart';
import 'bible_repository.dart';
import 'books.dart';

String _lang(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  bool _oldTestament = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;
    final books = bibleBooks.where((b) => b.isOldTestament == _oldTestament);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Semantics(
              header: true,
              child: Text(l10n.navBible, style: theme.textTheme.headlineLarge),
            ),
            const SizedBox(height: 16),
            _Segments(
              value: _oldTestament,
              labels: (l10n.oldTestament, l10n.newTestament),
              onChanged: (v) => setState(() => _oldTestament = v),
            ),
            const SizedBox(height: 16),
            GroupedCard(
              children: [
                for (final book in books)
                  InkWell(
                    onTap: () => context.go('/bible/${book.id}'),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 64),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                book.name(_lang(context)),
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              l10n.chapterCount(book.chapters),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            HasinaIcon(
                              HasinaIcons.chevronRight,
                              size: 20,
                              color: colors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Two-way iOS-style segmented control: a filled track with a raised
/// surface thumb on the selected side.
class _Segments extends StatelessWidget {
  const _Segments({
    required this.value,
    required this.labels,
    required this.onChanged,
  });

  final bool value;
  final (String, String) labels;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;

    Widget segment(bool v, String label) {
      final selected = v == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          inMutuallyExclusiveGroup: true,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: selected ? theme.colorScheme.surface : null,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                if (selected && isLifted(theme))
                  BoxShadow(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.14),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
              ],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onChanged(v),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 17,
                        fontWeight: selected ? FontWeight.w700 : null,
                        color: selected ? null : colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.fill,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          children: [
            segment(true, labels.$1),
            const SizedBox(width: 4),
            segment(false, labels.$2),
          ],
        ),
      ),
    );
  }
}

class ChaptersScreen extends StatelessWidget {
  const ChaptersScreen({super.key, required this.book});

  final BibleBook book;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(book.name(_lang(context)))),
      body: GridView.extent(
        maxCrossAxisExtent: 88,
        // The tab bar is translucent and overlaps the bottom of the grid.
        padding: const EdgeInsets.all(16)
            .add(EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          for (var c = 1; c <= book.chapters; c++)
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => context.go('/bible/${book.id}/$c'),
              child: Text(
                '$c',
                semanticsLabel: l10n.chapterLabel(c),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
        ],
      ),
    );
  }
}

/// Translations shown side by side in the reader; `null` means "the one
/// matching the interface language".
final readerTranslationsProvider =
    NotifierProvider<ReaderTranslations, Set<String>?>(ReaderTranslations.new);

class ReaderTranslations extends Notifier<Set<String>?> {
  @override
  Set<String>? build() => null;

  void toggle(Set<String> current, String id) {
    final next = {...current};
    if (!next.remove(id)) next.add(id);
    if (next.isNotEmpty) state = next; // keep at least one translation
  }
}

class ReaderScreen extends ConsumerWidget {
  const ReaderScreen({super.key, required this.book, required this.chapter});

  final BibleBook book;
  final int chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = _lang(context);
    final selected =
        ref.watch(readerTranslationsProvider) ??
        {translations.firstWhere((t) => t.languageCode == lang).id};
    final shown = [
      for (final t in translations)
        if (selected.contains(t.id)) t,
    ];

    return Scaffold(
      appBar: AppBar(title: Text('${book.name(lang)} $chapter')),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final t in translations)
                      FilterChip(
                        label: Text(
                          t.languageCode.toUpperCase(),
                          semanticsLabel: t.name,
                        ),
                        selected: selected.contains(t.id),
                        onSelected: (_) => ref
                            .read(readerTranslationsProvider.notifier)
                            .toggle(selected, t.id),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: _ChapterText(
                  book: book,
                  chapter: chapter,
                  translations: shown,
                ),
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.paddingOf(context).bottom + 12,
            child: _ReaderBar(book: book, chapter: chapter),
          ),
        ],
      ),
    );
  }
}

class _ChapterText extends ConsumerWidget {
  const _ChapterText({
    required this.book,
    required this.chapter,
    required this.translations,
  });

  final BibleBook book;
  final int chapter;
  final List<Translation> translations;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(bibleRepositoryProvider);
    final size = ref.watch(preferencesProvider.select((p) => p.readingSize));
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;
    final l10n = AppLocalizations.of(context);

    return FutureBuilder(
      future: Future.wait([
        for (final t in translations) repo.chapter(t.id, book.id, chapter),
      ]),
      builder: (context, snapshot) {
        final texts = snapshot.data;
        if (texts == null) return const SizedBox.shrink();
        final available = texts.whereType<List<Verse>>().toList();
        if (available.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.chapterUnavailable, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.go(
                      '/bible/${SampleBibleRepository.sampleBook}/${SampleBibleRepository.sampleChapter}',
                    ),
                    child: Text(l10n.openSampleChapter),
                  ),
                ],
              ),
            ),
          );
        }

        final verseCount = available.first.length;
        final parallel = translations.length > 1;
        final reading = TextStyle(
          fontFamily: readingFontFamily,
          fontSize: size,
          height: 1.55,
          color: theme.colorScheme.onSurface,
        );
        final number = theme.textTheme.labelLarge?.copyWith(
          color: colors.accent,
        );

        return ListView.separated(
          // Leaves room for the floating bar and the tab bar under it.
          padding: EdgeInsets.fromLTRB(
            24,
            12,
            24,
            MediaQuery.paddingOf(context).bottom + 100,
          ),
          itemCount: verseCount,
          separatorBuilder: (_, _) => const SizedBox(height: 18),
          itemBuilder: (context, i) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              for (final (j, (t, verses)) in [
                for (final (j, v) in texts.indexed)
                  if (v != null && i < v.length) (translations[j], v),
              ].indexed)
                Text.rich(
                  TextSpan(
                    children: [
                      // First line: verse number (and language when
                      // parallel); further translations in secondary color.
                      TextSpan(
                        text:
                            '${[if (j == 0) '${i + 1}', if (parallel) t.languageCode.toUpperCase()].join(' ')}  ',
                        style: number?.copyWith(
                          color: j > 0 ? colors.textSecondary : null,
                        ),
                      ),
                      TextSpan(
                        text: verses[i].text,
                        style: reading.copyWith(
                          color: j > 0 ? colors.textSecondary : null,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Floating translucent bar: previous chapter, text size, next chapter.
class _ReaderBar extends ConsumerWidget {
  const _ReaderBar({required this.book, required this.chapter});

  final BibleBook book;
  final int chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;
    final size = ref.watch(preferencesProvider.select((p) => p.readingSize));
    final prefs = ref.read(preferencesProvider.notifier);
    const step = 2.0;

    Widget tool({
      required String label,
      required VoidCallback? onPressed,
      required Widget child,
    }) => Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: TextButton(
        style: TextButton.styleFrom(
          minimumSize: const Size(56, 56),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: const StadiumBorder(),
          foregroundColor: theme.colorScheme.onSurface,
          textStyle: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        onPressed: onPressed,
        child: child,
      ),
    );

    Widget chapterTool(int target, String label, bool next) {
      final enabled = target >= 1 && target <= book.chapters;
      // Flexible + scaleDown: fits a narrow phone with large system fonts.
      return Flexible(
        child: tool(
          label: label,
          onPressed: enabled
              ? () => context.go('/bible/${book.id}/$target')
              : null,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!next) const HasinaIcon(HasinaIcons.chevronLeft),
                if (enabled) Text('$target'),
                if (next) const HasinaIcon(HasinaIcons.chevronRight),
              ],
            ),
          ),
        ),
      );
    }

    final radius = BorderRadius.circular(34);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          if (isLifted(theme))
            BoxShadow(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.14),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.82),
              borderRadius: radius,
              border: Border.all(color: colors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                chapterTool(chapter - 1, l10n.previousChapter, false),
                tool(
                  label: l10n.textSmaller,
                  onPressed: size > minReadingSize
                      ? () => prefs.setReadingSize(size - step)
                      : null,
                  child: const Text('A−'),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        '${size.round()}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                tool(
                  label: l10n.textLarger,
                  onPressed: size < maxReadingSize
                      ? () => prefs.setReadingSize(size + step)
                      : null,
                  child: const Text('A+', style: TextStyle(fontSize: 22)),
                ),
                chapterTool(chapter + 1, l10n.nextChapter, true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
