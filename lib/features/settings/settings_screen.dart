import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/preferences.dart';
import '../../app/theme.dart';
import '../../core/widgets/grouped_card.dart';
import '../../core/widgets/hasina_icon.dart';
import '../../l10n/app_localizations.dart';

/// Languages are shown in their own language so anyone can find theirs.
const _languages = {'mg': 'Malagasy', 'fr': 'Français', 'en': 'English'};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final prefs = ref.watch(preferencesProvider);
    final notifier = ref.read(preferencesProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.navSettings,
                style: theme.textTheme.headlineLarge,
              ),
            ),
            _Section(l10n.settingsReadingSize),
            _ReadingSize(
              size: prefs.readingSize,
              onChanged: notifier.setReadingSize,
            ),
            const SizedBox(height: 10),
            GroupedCard(
              children: [
                SwitchListTile(
                  minTileHeight: 76,
                  title: Text(l10n.largeMode),
                  subtitle: Text(l10n.largeModeHint),
                  value: prefs.largeMode,
                  onChanged: notifier.setLargeMode,
                ),
              ],
            ),
            _Section(l10n.settingsLanguage),
            GroupedCard(
              indent: 20,
              children: [
                for (final (code, name) in [
                  (null, l10n.followPhone),
                  for (final e in _languages.entries) (e.key, e.value),
                ])
                  _Choice(
                    label: name,
                    selected: prefs.languageCode == code,
                    onTap: () => notifier.setLanguage(code),
                  ),
              ],
            ),
            _Section(l10n.settingsAppearance),
            GroupedCard(
              indent: 20,
              children: [
                for (final (mode, name) in [
                  (ThemeMode.system, l10n.followPhone),
                  (ThemeMode.light, l10n.themeLight),
                  (ThemeMode.dark, l10n.themeDark),
                ])
                  _Choice(
                    label: name,
                    selected: prefs.themeMode == mode,
                    onTap: () => notifier.setThemeMode(mode),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            GroupedCard(
              children: [
                ListTile(
                  title: Text(l10n.settingsLicenses),
                  trailing: const HasinaIcon(HasinaIcons.chevronRight),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: l10n.appTitle,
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

/// One option of a single-choice list: a checkmark marks the selected row
/// (read as a radio button by screen readers).
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
                if (selected)
                  HasinaIcon(
                    HasinaIcons.check,
                    color: theme.colorScheme.primary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadingSize extends StatelessWidget {
  const _ReadingSize({required this.size, required this.onChanged});

  final double size;
  final ValueChanged<double> onChanged;

  static const _step = 2.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.extension<HasinaColors>()!;

    return Container(
      decoration: cardDecoration(theme),
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.readingPreviewRef,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.readingPreview,
                  style: TextStyle(
                    fontFamily: readingFontFamily,
                    fontSize: size,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: size > minReadingSize
                      ? () => onChanged(size - _step)
                      : null,
                  child: Text('A−', semanticsLabel: l10n.textSmaller),
                ),
              ),
              SizedBox(
                width: 64,
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    size.round().toString(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: size < maxReadingSize
                      ? () => onChanged(size + _step)
                      : null,
                  child: Text(
                    'A+',
                    semanticsLabel: l10n.textLarger,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
