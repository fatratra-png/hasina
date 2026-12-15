import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/preferences.dart';
import '../../app/theme.dart';
import '../../core/widgets/floating_bar.dart';
import '../../core/widgets/grouped_card.dart';
import '../../core/widgets/hasina_icon.dart';
import '../../l10n/app_localizations.dart';
import '../favorites/favorites_repository.dart';
import '../favorites/favorites_screen.dart';
import 'hymn_repository.dart';

class HymnsScreen extends ConsumerStatefulWidget {
  const HymnsScreen({super.key});

  @override
  ConsumerState<HymnsScreen> createState() => _HymnsScreenState();
}

class _HymnsScreenState extends ConsumerState<HymnsScreen> {
  String? _collection;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(hymnRepositoryProvider);
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;
    final names = {for (final c in repo.collections) c.id: c.name};

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder(
          future: repo.search(collectionId: _collection, query: _query),
          builder: (context, snapshot) {
            final hymns = snapshot.data;
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                  sliver: SliverList.list(
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.navHymns,
                          style: theme.textTheme.headlineLarge,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        onChanged: (q) => setState(() => _query = q),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: l10n.hymnSearchHint,
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(14),
                            child: HasinaIcon(HasinaIcons.search),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Wrap, not a horizontal scroller: every collection
                      // stays visible.
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final (id, label) in [
                            (null, l10n.allCollections),
                            for (final c in repo.collections) (c.id, c.name),
                          ])
                            ChoiceChip(
                              label: Text(label),
                              selected: _collection == id,
                              onSelected: (_) =>
                                  setState(() => _collection = id),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.sampleHymnsNotice,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hymns != null && hymns.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.noHymnFound,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                if (hymns != null && hymns.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    // Lazy rows on one card: the full collections run to
                    // hundreds of hymns.
                    sliver: DecoratedSliver(
                      decoration: cardDecoration(theme),
                      sliver: SliverList.separated(
                        itemCount: hymns.length,
                        separatorBuilder: (_, _) =>
                            const Divider(indent: 82, height: 1),
                        itemBuilder: (context, i) => _HymnTile(
                          hymn: hymns[i],
                          collectionName: names[hymns[i].collectionId]!,
                          first: i == 0,
                          last: i == hymns.length - 1,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HymnTile extends StatelessWidget {
  const _HymnTile({
    required this.hymn,
    required this.collectionName,
    required this.first,
    required this.last,
  });

  final Hymn hymn;
  final String collectionName;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;
    const corner = Radius.circular(22);

    // Own ink layer (the card is a decoration, not a Material), clipped to
    // the card's corners on the first and last rows.
    return Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.vertical(
        top: first ? corner : Radius.zero,
        bottom: last ? corner : Radius.zero,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/hymns/${hymn.collectionId}/${hymn.number}'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${hymn.number}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(hymn.title, style: theme.textTheme.titleMedium),
                      Text(
                        collectionName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HymnReaderScreen extends ConsumerWidget {
  const HymnReaderScreen({
    super.key,
    required this.collectionId,
    required this.number,
  });

  final String collectionId;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(hymnRepositoryProvider);
    final name =
        repo.collections.where((c) => c.id == collectionId).firstOrNull?.name ??
        collectionId;

    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text('$name $number'),
        actions: [
          SaveButton(
            favorite: HymnFavorite(collectionId, number),
            icon: HasinaIcons.heart,
            tint: Theme.of(context).extension<HasinaColors>()!.accent,
            addLabel: l10n.addFavorite,
            removeLabel: l10n.removeFavorite,
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: l10n.fullScreen,
            iconSize: 24,
            style: IconButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor: primary.withValues(alpha: 0.12),
              foregroundColor: primary,
            ),
            onPressed: () => context.push('/hymn-full/$collectionId/$number'),
            icon: const HasinaIcon(HasinaIcons.expand),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Stack(
        children: [
          _HymnText(
            collectionId: collectionId,
            number: number,
            bottomPadding:
                MediaQuery.paddingOf(context).bottom + floatingBarClearance,
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.paddingOf(context).bottom + 12,
            child: _HymnNav(collectionId: collectionId, number: number),
          ),
        ],
      ),
    );
  }
}

/// Distraction-free reading: no app bar, no navigation, system bars hidden.
/// A large, always-visible button leaves full screen (no hidden gesture).
class HymnFullScreen extends StatefulWidget {
  const HymnFullScreen({
    super.key,
    required this.collectionId,
    required this.number,
  });

  final String collectionId;
  final int number;

  @override
  State<HymnFullScreen> createState() => _HymnFullScreenState();
}

class _HymnFullScreenState extends State<HymnFullScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            _HymnText(
              collectionId: widget.collectionId,
              number: widget.number,
              extraTopPadding: 64,
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton.filledTonal(
                tooltip: l10n.exitFullScreen,
                iconSize: 28,
                onPressed: () => context.pop(),
                icon: const HasinaIcon(HasinaIcons.cross),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HymnText extends ConsumerWidget {
  const _HymnText({
    required this.collectionId,
    required this.number,
    this.extraTopPadding = 0,
    this.bottomPadding = 32,
  });

  final String collectionId;
  final int number;
  final double extraTopPadding;
  final double bottomPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(hymnRepositoryProvider);
    final size = ref.watch(preferencesProvider.select((p) => p.readingSize));
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;
    final lines = TextStyle(
      fontFamily: readingFontFamily,
      fontSize: size,
      height: 1.5,
      color: theme.colorScheme.onSurface,
    );
    final label = theme.textTheme.labelLarge?.copyWith(color: colors.accent);

    return FutureBuilder(
      future: repo.hymn(collectionId, number),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        final hymn = snapshot.data;
        if (hymn == null) return Center(child: Text(l10n.noHymnFound));

        return ListView(
          padding: EdgeInsets.fromLTRB(
            28,
            12 + extraTopPadding,
            28,
            bottomPadding,
          ),
          children: [
            Semantics(
              header: true,
              child: Text(hymn.title, style: theme.textTheme.headlineMedium),
            ),
            for (final part in hymn.parts)
              Padding(
                padding: const EdgeInsets.only(top: 22),
                child: part.kind == HymnPartKind.verse
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.verseLabel(part.number!), style: label),
                          const SizedBox(height: 6),
                          Text(part.lines.join('\n'), style: lines),
                        ],
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: colors.accent.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.chorus, style: label),
                            const SizedBox(height: 6),
                            Text(
                              part.lines.join('\n'),
                              style: lines.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
          ],
        );
      },
    );
  }
}

/// Floating bar: previous hymn, current number, next hymn (filled, the
/// usual way forward while singing).
class _HymnNav extends ConsumerWidget {
  const _HymnNav({required this.collectionId, required this.number});

  final String collectionId;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(hymnRepositoryProvider);
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;
    final textStyle = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    );

    Widget button(int target, String label, bool next) {
      return Flexible(
        child: FutureBuilder(
          future: repo.hymn(collectionId, target),
          builder: (context, snapshot) {
            final enabled = snapshot.data != null;
            final onPressed = enabled
                ? () => context.go('/hymns/$collectionId/$target')
                : null;
            // scaleDown: fits a narrow phone with large system fonts.
            final content = FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!next) const HasinaIcon(HasinaIcons.chevronLeft),
                  if (enabled) Text('$target'),
                  if (next) const HasinaIcon(HasinaIcons.chevronRight),
                ],
              ),
            );
            const padding = EdgeInsets.symmetric(horizontal: 16);
            return Semantics(
              button: true,
              label: label,
              excludeSemantics: true,
              child: next
                  ? FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(56, 56),
                        padding: padding,
                        shape: const StadiumBorder(),
                        textStyle: textStyle,
                      ),
                      onPressed: onPressed,
                      child: content,
                    )
                  : TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(56, 56),
                        padding: padding,
                        shape: const StadiumBorder(),
                        foregroundColor: theme.colorScheme.onSurface,
                        textStyle: textStyle,
                      ),
                      onPressed: onPressed,
                      child: content,
                    ),
            );
          },
        ),
      );
    }

    return FloatingBar(
      children: [
        button(number - 1, l10n.previousHymn, false),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l10n.hymnLabel(number),
              style: textStyle?.copyWith(color: colors.textSecondary),
            ),
          ),
        ),
        button(number + 1, l10n.nextHymn, true),
      ],
    );
  }
}
