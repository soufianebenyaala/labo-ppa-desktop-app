import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';

/// Fresh in-memory database with the production schema.
AppDatabase createTestDatabase() => AppDatabase(NativeDatabase.memory());

/// Matches an SQLite constraint violation (SQLITE_CONSTRAINT = 19).
final Matcher throwsConstraintViolation = throwsA(
  isA<SqliteException>().having((e) => e.resultCode, 'resultCode', 19),
);
