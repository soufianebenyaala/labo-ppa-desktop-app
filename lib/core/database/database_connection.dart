import 'package:drift/native.dart';
import 'package:logger/logger.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../errors/failures.dart';
import '../errors/result.dart';
import 'app_database.dart';
import 'database_location.dart';
import 'database_preflight.dart';

/// Opens the database file on a background isolate, so queries never block
/// the UI, and checks that it is usable before the app starts.
///
/// The file is never deleted, renamed or overwritten here: on failure the
/// caller shows an error and the file stays as it is for recovery.
Future<Result<AppDatabase>> openAppDatabase(
  DatabaseLocation location, {
  required Logger logger,
}) async {
  final preflight = prepareDatabaseFile(
    location.file,
    targetVersion: AppDatabase.currentSchemaVersion,
    logger: logger,
  );
  if (preflight case Err(:final failure)) {
    return Result.failure(failure);
  }
  final database = AppDatabase(
    NativeDatabase.createInBackground(
      location.file,
      setup: configureSqliteConnection,
    ),
  );
  try {
    // Drift opens lazily: force the connection (and schema creation or
    // migration) now, so problems surface at startup.
    await database.customSelect('SELECT 1').get();
    logger.i('Database opened: ${location.file.path}');
    return Result.success(database);
  } on Object catch (error, stackTrace) {
    logger.e(
      'Could not open the database ${location.file.path}',
      error: error,
      stackTrace: stackTrace,
    );
    await _closeQuietly(database, logger);
    return Result.failure(
      DatabaseFailure(
        'Could not open ${location.file.path}: $error',
        cause: error,
        stackTrace: stackTrace,
      ),
    );
  }
}

/// SQLite settings applied to every new connection (runs on the database
/// isolate, so it must stay a top-level function).
void configureSqliteConnection(sqlite.Database database) {
  database
    // Readers never block the writer; crash-safe with synchronous=FULL
    // (the default), favouring durability over speed.
    ..execute('PRAGMA journal_mode = WAL')
    ..execute('PRAGMA foreign_keys = ON')
    // Wait up to 5 s instead of failing if the file is briefly locked.
    ..execute('PRAGMA busy_timeout = 5000');
}

Future<void> _closeQuietly(AppDatabase database, Logger logger) async {
  try {
    await database.close();
  } on Object catch (error, stackTrace) {
    logger.w(
      'Error while closing a database that failed to open',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
