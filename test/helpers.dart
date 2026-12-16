import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hasina/app/app.dart';
import 'package:hasina/app/preferences.dart';
import 'package:hasina/data/providers.dart';
import 'package:hasina/data/user_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pumps the whole app with the given system [locale] and stored prefs.
Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  Locale locale = const Locale('fr'),
  Map<String, Object> stored = const {},
  List<Override> overrides = const [],
}) async {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        // In-memory user data; synchronous stream close avoids pending
        // timers when the test tears the app down.
        userDatabaseProvider.overrideWith((ref) {
          final db = UserDatabase(
            DatabaseConnection(
              NativeDatabase.memory(),
              closeStreamsSynchronously: true,
            ),
          );
          ref.onDispose(db.close);
          return db;
        }),
        ...overrides,
      ],
      child: const HasinaApp(),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

Finder inNavBar(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

/// Scrolls the visible list until [finder] is built, then brings it to the
/// top so the translucent tab bar does not cover it.
Future<void> scrollToTop(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find.byType(Scrollable).hitTestable().first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}
