import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hasina/features/audio/speech_engine.dart';

import '../helpers.dart';

class FakeSpeech implements SpeechEngine {
  FakeSpeech({this.voice = true});

  bool voice;
  final spoken = <String>[];
  int settingsOpened = 0;
  int stops = 0;
  Completer<bool>? _current;

  /// Finishes the verse being read.
  void finish() => _current?.complete(true);

  @override
  Future<bool> hasEnglishVoice() async => voice;

  @override
  Future<bool> speak(String text) {
    spoken.add(text);
    return (_current = Completer<bool>()).future;
  }

  @override
  Future<void> stop() async {
    stops++;
    final c = _current;
    if (c != null && !c.isCompleted) c.complete(false);
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

void main() {
  Future<FakeSpeech> open(WidgetTester tester, FakeSpeech fake) async {
    await pumpApp(
      tester,
      overrides: [speechEngineProvider.overrideWithValue(fake)],
    );
    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/bible/19/23');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Écouter en anglais'));
    await tester.pumpAndSettle();
    return fake;
  }

  testWidgets('without an English voice, explains and opens the settings', (
    tester,
  ) async {
    final fake = await open(tester, FakeSpeech(voice: false));

    expect(find.textContaining('Aucune voix anglaise'), findsOneWidget);
    expect(find.byTooltip('Lecture'), findsNothing);
    await tester.tap(find.text('Ouvrir les réglages vocaux'));
    expect(fake.settingsOpened, 1);

    // Back from the settings with a voice installed: the player appears.
    fake.voice = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Lecture'), findsOneWidget);
  });

  testWidgets('reads verse by verse, pauses and skips', (tester) async {
    final fake = await open(tester, FakeSpeech());
    expect(find.text('Verset 1 sur 6'), findsOneWidget);

    await tester.tap(find.byTooltip('Lecture'));
    await tester.pump();
    expect(fake.spoken.single, startsWith('A Psalm by David.'));

    fake.finish();
    await tester.pumpAndSettle();
    expect(find.text('Verset 2 sur 6'), findsOneWidget);
    expect(fake.spoken, hasLength(2));

    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Lecture'), findsOneWidget);
    expect(find.text('Verset 2 sur 6'), findsOneWidget);

    await tester.tap(find.byTooltip('Verset suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Verset 3 sur 6'), findsOneWidget);
    expect(fake.spoken, hasLength(2)); // paused: skipping does not speak

    // Going back to the reader closes the player and stops the voice.
    await tester.tap(find.byTooltip('Lecture'));
    await tester.pump();
    final stops = fake.stops;
    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/bible/19/23');
    await tester.pumpAndSettle();
    expect(fake.stops, greaterThan(stops));
    expect(find.byTooltip('Lecture'), findsNothing);
  });

  testWidgets('chapters without English text say so', (tester) async {
    await pumpApp(
      tester,
      overrides: [speechEngineProvider.overrideWithValue(FakeSpeech())],
    );
    GoRouter.of(tester.element(find.byType(NavigationBar)))
        .go('/bible/19/24/audio');
    await tester.pumpAndSettle();
    expect(find.text('Ouvrir le Psaume 23'), findsOneWidget);
    expect(find.byTooltip('Lecture'), findsNothing);
  });
}
