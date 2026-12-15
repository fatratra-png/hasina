import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/preferences.dart';
import '../../app/theme.dart';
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
    final books = bibleBooks.where((b) => b.isOldTestament == _oldTestament);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navBible)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              expandedInsets: EdgeInsets.zero,
              style: SegmentedButton.styleFrom(minimumSize: const Size(0, 56)),
              segments: [
                ButtonSegment(value: true, label: Text(l10n.oldTestament)),
                ButtonSegment(value: false, label: Text(l10n.newTestament)),
              ],
              selected: {_oldTestament},
              onSelectionChanged: (s) =>
                  setState(() => _oldTestament = s.first),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final book in books)
                  ListTile(
                    minTileHeight: 64,
                    title: Text(book.name(_lang(context))),
                    subtitle: Text(l10n.chapterCount(book.chapters)),
                    trailing: const HasinaIcon(HasinaIcons.chevronRight),
                    onTap: () => context.go('/bible/${book.id}'),
                  ),
              ],
            ),
          ),
        ],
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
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
          _ChapterNav(book: book, chapter: chapter),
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
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: verseCount,
          separatorBuilder: (_, _) => SizedBox(height: parallel ? 20 : 12),
          itemBuilder: (context, i) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (parallel) Text('${i + 1}', style: number),
              for (final (t, verses) in [
                for (final (j, v) in texts.indexed)
                  if (v != null && i < v.length) (translations[j], v),
              ])
                Padding(
                  padding: EdgeInsets.only(top: parallel ? 4 : 0),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: parallel
                              ? '${t.languageCode.toUpperCase()}  '
                              : '${i + 1}  ',
                          style: number?.copyWith(
                            color: parallel ? colors.textSecondary : null,
                          ),
                        ),
                        TextSpan(text: verses[i].text, style: reading),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ChapterNav extends StatelessWidget {
  const _ChapterNav({required this.book, required this.chapter});

  final BibleBook book;
  final int chapter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget button(int target, String label, HasinaIcons icon, bool trailing) {
      final enabled = target >= 1 && target <= book.chapters;
      return Expanded(
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
          onPressed: enabled
              ? () => context.go('/bible/${book.id}/$target')
              : null,
          child: Semantics(
            label: label,
            excludeSemantics: true,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!trailing) HasinaIcon(icon),
                if (!trailing) const SizedBox(width: 8),
                if (enabled) Text('$target'),
                if (trailing) const SizedBox(width: 8),
                if (trailing) HasinaIcon(icon),
              ],
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            button(
              chapter - 1,
              l10n.previousChapter,
              HasinaIcons.chevronLeft,
              false,
            ),
            const SizedBox(width: 12),
            button(
              chapter + 1,
              l10n.nextChapter,
              HasinaIcons.chevronRight,
              true,
            ),
          ],
        ),
      ),
    );
  }
}
