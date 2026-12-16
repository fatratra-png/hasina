import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/preferences.dart';
import '../../app/theme.dart';
import '../../core/widgets/grouped_card.dart';
import '../../core/widgets/hasina_icon.dart';
import '../../l10n/app_localizations.dart';
import '../bible/bible_repository.dart';
import '../bible/books.dart';
import 'speech_engine.dart';

/// The English translation read aloud (public domain, docs/product-spec.md
/// §8).
const _english = 'engwebp';

/// Reads a chapter of the World English Bible aloud, verse by verse, with
/// the phone's speech engine. Opened from the reader; never a tab.
class AudioScreen extends ConsumerStatefulWidget {
  const AudioScreen({super.key, required this.book, required this.chapter});

  final BibleBook book;
  final int chapter;

  @override
  ConsumerState<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends ConsumerState<AudioScreen> {
  late final SpeechEngine _engine = ref.read(speechEngineProvider);
  late final AppLifecycleListener _lifecycle;

  /// `null` while checking.
  bool? _hasVoice;
  List<Verse>? _verses;
  bool _loaded = false;
  int _index = 0;
  bool _playing = false;

  /// Bumped on every play, pause or jump so an older reading loop exits.
  int _run = 0;

  @override
  void initState() {
    super.initState();
    // Re-check when the user comes back from the speech settings.
    _lifecycle = AppLifecycleListener(onResume: _checkVoice);
    _checkVoice();
    ref
        .read(bibleRepositoryProvider)
        .chapter(_english, widget.book.id, widget.chapter)
        .then((v) {
          if (mounted) {
            setState(() {
              _verses = v;
              _loaded = true;
            });
          }
        });
  }

  Future<void> _checkVoice() async {
    final ok = await _engine.hasEnglishVoice();
    if (mounted) setState(() => _hasVoice = ok);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _run++;
    _engine.stop();
    super.dispose();
  }

  Future<void> _play() async {
    final verses = _verses!;
    final run = ++_run;
    setState(() => _playing = true);
    while (true) {
      final finished = await _engine.speak(verses[_index].text);
      if (!mounted || run != _run) return;
      if (!finished || _index == verses.length - 1) break;
      setState(() => _index++);
    }
    setState(() => _playing = false);
  }

  void _pause() {
    _run++;
    _engine.stop();
    setState(() => _playing = false);
  }

  Future<void> _jump(int index) async {
    final wasPlaying = _playing;
    _run++;
    await _engine.stop();
    if (!mounted) return;
    setState(() => _index = index);
    if (wasPlaying) _play();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;
    final lang = Localizations.localeOf(context).languageCode;
    final verses = _verses;
    final name = translations.firstWhere((t) => t.id == _english).name;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.book.name(lang)} ${widget.chapter}'),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Text(
            '$name · ${l10n.listenEnglish}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          if (_hasVoice == false)
            _NoVoice(onOpenSettings: _engine.openSettings)
          else if (_loaded && verses == null)
            Text(l10n.chapterUnavailable, style: theme.textTheme.bodyLarge)
          else if (_hasVoice == true && verses != null) ...[
            Container(
              padding: const EdgeInsets.all(22),
              decoration: cardDecoration(theme),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.verseProgress(verses[_index].number, verses.length),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.accent,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    verses[_index].text,
                    style: TextStyle(
                      fontFamily: readingFontFamily,
                      fontSize: ref.watch(
                        preferencesProvider.select((p) => p.readingSize),
                      ),
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _RoundButton(
                  label: l10n.previousVerse,
                  icon: HasinaIcons.skipPrevious,
                  onPressed: _index > 0 ? () => _jump(_index - 1) : null,
                ),
                const SizedBox(width: 24),
                _RoundButton(
                  label: _playing ? l10n.pause : l10n.play,
                  icon: _playing ? HasinaIcons.pause : HasinaIcons.play,
                  primary: true,
                  onPressed: _playing ? _pause : _play,
                ),
                const SizedBox(width: 24),
                _RoundButton(
                  label: l10n.nextVerse,
                  icon: HasinaIcons.skipNext,
                  onPressed: _index < verses.length - 1
                      ? () => _jump(_index + 1)
                      : null,
                ),
              ],
            ),
          ],
          if (_loaded && verses == null) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(
                '/bible/${SampleBibleRepository.sampleBook}/${SampleBibleRepository.sampleChapter}',
              ),
              child: Text(l10n.openSampleChapter),
            ),
          ],
        ],
      ),
    );
  }
}

/// Spec §9: say plainly that no English voice is installed and offer the
/// way to get one. Never pretend audio works.
class _NoVoice extends StatelessWidget {
  const _NoVoice({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: cardDecoration(theme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.noEnglishVoice, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            l10n.installVoiceHint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.extension<HasinaColors>()!.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: onOpenSettings,
            child: Text(l10n.openSpeechSettings),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final HasinaIcons icon;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = primary ? 76.0 : 60.0;
    return IconButton(
      tooltip: label,
      style: IconButton.styleFrom(
        minimumSize: Size(size, size),
        iconSize: primary ? 36 : 28,
        backgroundColor: primary
            ? theme.colorScheme.primary
            : theme.extension<HasinaColors>()!.fill,
        foregroundColor: primary
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurface,
      ),
      onPressed: onPressed,
      icon: HasinaIcon(icon),
    );
  }
}
