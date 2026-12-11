import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'content_database.dart';
import 'user_database.dart';

final contentDatabaseProvider = Provider<ContentDatabase>((ref) {
  final db = ContentDatabase(driftDatabase(name: 'content'));
  ref.onDispose(db.close);
  return db;
});

final userDatabaseProvider = Provider<UserDatabase>((ref) {
  final db = UserDatabase(driftDatabase(name: 'user'));
  ref.onDispose(db.close);
  return db;
});
