import 'dart:io';

import 'package:logger/logger.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../errors/failures.dart';
import '../errors/result.dart';

/// Checks an existing database file before Drift opens it.
///
/// - A file written by a newer version of the application is refused
///   (never downgraded).
/// - Before an upgrade, a consistent copy `labo_ppa.before-v<N>.sqlite`
///   is written next to the file, so a failed migration is recoverable.
///
/// A missing file is fine: it will be created.
Result<void> prepareDatabaseFile(
  File file, {
  required int targetVersion,
  required Logger logger,
}) {
  if (!file.existsSync()) {
    return const Result.success(null);
  }
  Database? raw;
  try {
    raw = sqlite3.open(file.path);
    final version = raw.userVersion;
    if (version > targetVersion) {
      logger.e(
        'Database ${file.path} has schema v$version, newer than '
        'v$targetVersion',
      );
      return Result.failure(
        IncompatibleDatabaseVersionFailure(
          foundVersion: version,
          supportedVersion: targetVersion,
        ),
      );
    }
    if (version > 0 && version < targetVersion) {
      final copy = File(beforeUpgradeCopyPath(file, targetVersion));
      if (copy.existsSync()) {
        copy.deleteSync();
      }
      // VACUUM INTO produces a consistent single-file copy, including
      // changes still in the WAL file.
      raw.execute('VACUUM INTO ?', [copy.path]);
      logger.i('Database copied before upgrade v$version → v$targetVersion');
    }
    return const Result.success(null);
  } on Object catch (error, stackTrace) {
    logger.e(
      'Database preflight failed for ${file.path}',
      error: error,
      stackTrace: stackTrace,
    );
    return Result.failure(
      DatabaseFailure(
        'Preflight failed for ${file.path}: $error',
        cause: error,
        stackTrace: stackTrace,
      ),
    );
  } finally {
    raw?.close();
  }
}

/// `labo_ppa.before-v<targetVersion>.sqlite` next to [file].
String beforeUpgradeCopyPath(File file, int targetVersion) => p.join(
  file.parent.path,
  '${p.basenameWithoutExtension(file.path)}.before-v$targetVersion.sqlite',
);
