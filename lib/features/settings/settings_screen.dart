import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/preferences.dart';
import '../../app/theme.dart';
import '../../core/widgets/hasina_icon.dart';
import '../../l10n/app_localizations.dart';

/// Languages are shown in their own language so anyone can find theirs.
const _languages = {'mg': 'Malagasy', 'fr': 'Français', 'en': 'English'};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(preferencesProvider);
    final notifier = ref.read(preferencesProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        padding: EdgeInsets.only(
          bottom: 32 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          _Section(l10n.settingsReadingSize),
          _ReadingSize(
            size: prefs.readingSize,
            onChanged: notifier.setReadingSize,
          ),
          SwitchListTile(
            title: Text(l10n.largeMode),
            subtitle: Text(l10n.largeModeHint),
            value: prefs.largeMode,
            onChanged: notifier.setLargeMode,
          ),
          _Section(l10n.settingsLanguage),
          RadioGroup<String?>(
            groupValue: prefs.languageCode,
            onChanged: notifier.setLanguage,
            child: Column(
              children: [
                RadioListTile<String?>(
                  value: null,
                  title: Text(l10n.followPhone),
                ),
                for (final MapEntry(key: code, value: name)
                    in _languages.entries)
                  RadioListTile<String?>(value: code, title: Text(name)),
              ],
            ),
          ),
          _Section(l10n.settingsAppearance),
          RadioGroup<ThemeMode>(
            groupValue: prefs.themeMode,
            onChanged: (mode) => notifier.setThemeMode(mode!),
            child: Column(
              children: [
                RadioListTile(
                  value: ThemeMode.system,
                  title: Text(l10n.followPhone),
                ),
                RadioListTile(
                  value: ThemeMode.light,
                  title: Text(l10n.themeLight),
                ),
                RadioListTile(
                  value: ThemeMode.dark,
                  title: Text(l10n.themeDark),
                ),
              ],
            ),
          ),
          const Divider(height: 32),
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
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 8),
      child: Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 56),
                  ),
                  onPressed: size > minReadingSize
                      ? () => onChanged(size - _step)
                      : null,
                  child: Text('A−', semanticsLabel: l10n.textSmaller),
                ),
              ),
              SizedBox(
                width: 72,
                child: Text(
                  size.round().toString(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 56),
                  ),
                  onPressed: size < maxReadingSize
                      ? () => onChanged(size + _step)
                      : null,
                  child: Text(
                    'A+',
                    semanticsLabel: l10n.textLarger,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border.all(color: colors.border),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.readingPreviewRef,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.accent,
                  ),
                ),
                const SizedBox(height: 8),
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
        ],
      ),
    );
  }
}
