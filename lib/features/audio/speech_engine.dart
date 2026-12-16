import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Reads text aloud with the phone's own speech engine (offline once an
/// English voice is installed). An interface so tests can use a fake.
abstract interface class SpeechEngine {
  /// Whether an English voice that works without network is installed.
  Future<bool> hasEnglishVoice();

  /// Completes when the text has been read (`true`) or was stopped
  /// (`false`).
  Future<bool> speak(String text);

  Future<void> stop();

  /// Opens the Android text-to-speech settings to download a voice.
  Future<void> openSettings();
}

class SystemSpeechEngine implements SpeechEngine {
  SystemSpeechEngine() {
    _tts.awaitSpeakCompletion(true);
  }

  final _tts = FlutterTts();
  static const _system = MethodChannel('hasina/system');
  String? _locale;

  @override
  Future<bool> hasEnglishVoice() async {
    final voices = await _tts.getVoices as List<dynamic>? ?? const [];
    for (final v in voices.whereType<Map<dynamic, dynamic>>()) {
      final locale = '${v['locale']}';
      if (locale.startsWith('en') &&
          v['network_required'] != '1' &&
          !'${v['features']}'.contains('notInstalled')) {
        _locale = locale;
        await _tts.setLanguage(locale);
        return true;
      }
    }
    return false;
  }

  @override
  Future<bool> speak(String text) async {
    if (_locale == null && !await hasEnglishVoice()) return false;
    // 1 when the utterance finished, 0 when stop() cut it short.
    return await _tts.speak(text) == 1;
  }

  @override
  Future<void> stop() async => _tts.stop();

  @override
  Future<void> openSettings() => _system.invokeMethod('openTtsSettings');
}

final speechEngineProvider = Provider<SpeechEngine>((ref) {
  final engine = SystemSpeechEngine();
  ref.onDispose(engine.stop);
  return engine;
});
