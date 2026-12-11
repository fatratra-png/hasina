import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/preferences.dart';
import '../../app/theme.dart';
import '../../core/widgets/hasina_icon.dart';
import '../../l10n/app_localizations.dart';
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
    final colors = Theme.of(context).extension<HasinaColors>()!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navHymns)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l10n.sampleHymnsNotice,
              style: TextStyle(color: colors.textSecondary, fontSize: 16),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (q) => setState(() => _query = q),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.hymnSearchHint,
                prefixIcon: const Padding(
                  padding: EdgeInsets.all(14),
                  child: HasinaIcon(HasinaIcons.search),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            // Wrap, not a horizontal scroller: every collection stays visible.
            child: Wrap(
              runSpacing: 8,
              children: [
                for (final (id, label) in [
                  (null, l10n.allCollections),
                  for (final c in repo.collections) (c.id, c.name),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _collection == id,
                      onSelected: (_) => setState(() => _collection = id),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: repo.search(collectionId: _collection, query: _query),
              builder: (context, snapshot) {
                final hymns = snapshot.data;
                if (hymns == null) return const SizedBox.shrink();
                if (hymns.isEmpty) {
                  return Center(child: Text(l10n.noHymnFound));
                }
                final names = {for (final c in repo.collections) c.id: c.name};
                return ListView.builder(
                  itemCount: hymns.length,
                  itemBuilder: (context, i) => _HymnTile(
                    hymn: hymns[i],
                    collectionName: names[hymns[i].collectionId]!,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HymnTile extends StatelessWidget {
  const _HymnTile({required this.hymn, required this.collectionName});

  final Hymn hymn;
  final String collectionName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      minTileHeight: 72,
      leading: Container(
        width: 56,
        height: 52,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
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
      title: Text(hymn.title),
      subtitle: Text(collectionName),
      onTap: () => context.go('/hymns/${hymn.collectionId}/${hymn.number}'),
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

    return Scaffold(
      appBar: AppBar(
        title: Text('$name $number'),
        actions: [
          IconButton(
            tooltip: l10n.fullScreen,
            iconSize: 28,
            onPressed: () => context.push('/hymn-full/$collectionId/$number'),
            icon: const HasinaIcon(HasinaIcons.expand),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _HymnText(collectionId: collectionId, number: number),
          ),
          _HymnNav(collectionId: collectionId, number: number),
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
  });

  final String collectionId;
  final int number;
  final double extraTopPadding;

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
          padding: EdgeInsets.fromLTRB(16, 8 + extraTopPadding, 16, 32),
          children: [
            Semantics(
              header: true,
              child: Text(
                hymn.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final part in hymn.parts)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: part.kind == HymnPartKind.verse
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.verseLabel(part.number!), style: label),
                          const SizedBox(height: 4),
                          Text(part.lines.join('\n'), style: lines),
                        ],
                      )
                    : Container(
                        padding: const EdgeInsets.fromLTRB(16, 4, 0, 4),
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(color: colors.accent, width: 4),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.chorus, style: label),
                            const SizedBox(height: 4),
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

class _HymnNav extends ConsumerWidget {
  const _HymnNav({required this.collectionId, required this.number});

  final String collectionId;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(hymnRepositoryProvider);

    Widget button(int target, String label, HasinaIcons icon, bool trailing) {
      return Expanded(
        child: FutureBuilder(
          future: repo.hymn(collectionId, target),
          builder: (context, snapshot) {
            final enabled = snapshot.data != null;
            return OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
              onPressed: enabled
                  ? () => context.go('/hymns/$collectionId/$target')
                  : null,
              child: Semantics(
                label: label,
                excludeSemantics: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!trailing) HasinaIcon(icon),
                    if (enabled) ...[
                      const SizedBox(width: 8),
                      Text('$target'),
                      const SizedBox(width: 8),
                    ],
                    if (trailing) HasinaIcon(icon),
                  ],
                ),
              ),
            );
          },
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
              number - 1,
              l10n.previousHymn,
              HasinaIcons.chevronLeft,
              false,
            ),
            const SizedBox(width: 12),
            button(number + 1, l10n.nextHymn, HasinaIcons.chevronRight, true),
          ],
        ),
      ),
    );
  }
}
