import 'package:logger/logger.dart';
import 'package:sqlite3/common.dart';

import '../errors/failures.dart';
import '../errors/result.dart';

/// Runs a database operation and converts errors into typed failures.
///
/// Every error is logged with its stack trace; none is swallowed. A
/// [Failure] thrown by [operation] (e.g. inside a transaction, to roll it
/// back) is returned as is.
Future<Result<T>> guardDatabase<T>(
  Logger logger,
  String description,
  Future<T> Function() operation,
) async {
  try {
    return Result.success(await operation());
  } on Failure catch (failure) {
    return Result.failure(failure);
  } on Object catch (error, stackTrace) {
    logger.e(
      'Database operation failed: $description',
      error: error,
      stackTrace: stackTrace,
    );
    return Result.failure(
      DatabaseFailure(
        '$description: ${_describe(error)}',
        cause: error,
        stackTrace: stackTrace,
      ),
    );
  }
}

/// Whether [error] (possibly wrapped by Drift's isolate layer) is a UNIQUE
/// constraint violation.
bool isUniqueConstraintError(Object error) {
  if (error is SqliteException) {
    return error.extendedResultCode == 2067; // SQLITE_CONSTRAINT_UNIQUE
  }
  return error.toString().contains('UNIQUE constraint failed');
}

String _describe(Object error) {
  if (error is SqliteException) {
    return '${error.message} (code ${error.extendedResultCode})';
  }
  return error.toString();
}
