import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reading text size bounds in logical pixels (sp), from the product spec.
const minReadingSize = 18.0;
const maxReadingSize = 32.0;
const defaultReadingSize = 20.0;

@immutable
class Preferences {
  const Preferences({
    this.themeMode = ThemeMode.system,
    this.languageCode,
    this.readingSize = defaultReadingSize,
    this.largeMode = false,
  });

  final ThemeMode themeMode;

  /// `null` follows the system language.
  final String? languageCode;
  final double readingSize;
  final bool largeMode;

  Preferences copyWith({
    ThemeMode? themeMode,
    String? Function()? languageCode,
    double? readingSize,
    bool? largeMode,
  }) => Preferences(
    themeMode: themeMode ?? this.themeMode,
    languageCode: languageCode == null ? this.languageCode : languageCode(),
    readingSize: readingSize ?? this.readingSize,
    largeMode: largeMode ?? this.largeMode,
  );
}

/// Overridden in `main()` with the instance loaded before the first frame,
/// so the app never flashes the wrong theme or language.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in main()'),
);

final preferencesProvider = NotifierProvider<PreferencesNotifier, Preferences>(
  PreferencesNotifier.new,
);

class PreferencesNotifier extends Notifier<Preferences> {
  static const _theme = 'themeMode';
  static const _language = 'languageCode';
  static const _readingSize = 'readingSize';
  static const _largeMode = 'largeMode';

  SharedPreferences get _store => ref.read(sharedPreferencesProvider);

  @override
  Preferences build() {
    final s = _store;
    return Preferences(
      themeMode:
          ThemeMode.values.asNameMap()[s.getString(_theme)] ?? ThemeMode.system,
      languageCode: s.getString(_language),
      readingSize: (s.getDouble(_readingSize) ?? defaultReadingSize).clamp(
        minReadingSize,
        maxReadingSize,
      ),
      largeMode: s.getBool(_largeMode) ?? false,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _store.setString(_theme, mode.name);
  }

  Future<void> setLanguage(String? code) async {
    state = state.copyWith(languageCode: () => code);
    code == null
        ? await _store.remove(_language)
        : await _store.setString(_language, code);
  }

  Future<void> setReadingSize(double size) async {
    final clamped = size.clamp(minReadingSize, maxReadingSize);
    state = state.copyWith(readingSize: clamped);
    await _store.setDouble(_readingSize, clamped);
  }

  Future<void> setLargeMode(bool on) async {
    state = state.copyWith(largeMode: on);
    await _store.setBool(_largeMode, on);
  }
}
