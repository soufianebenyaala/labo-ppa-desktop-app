import 'dart:io';

import 'package:logger/logger.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_guard.dart';
import '../../../core/errors/failures.dart';
import '../../../core/errors/result.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/id_generator.dart';
import '../../settings/domain/entities/operator.dart';
import '../domain/entities/import_plan.dart';
import '../domain/entities/import_table.dart';
import '../domain/repositories/import_repository.dart';
import '../domain/rules/header_detector.dart';
import 'import_store.dart';
import 'readers/spreadsheet_reader.dart';

final class ImportRepositoryImpl implements ImportRepository {
  ImportRepositoryImpl(
    AppDatabase db,
    this._logger,
    Clock clock,
    IdGenerator ids,
  ) : _store = ImportStore(db, ids, clock);

  final Logger _logger;
  final ImportStore _store;

  @override
  Future<Result<ImportTable>> readFile(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final table = HeaderDetector.find(SpreadsheetReader.read(bytes));
      if (table == null) {
        return const Result.failure(
          ImportFormatFailure(
            'No Patient column',
            problem: ImportProblem.noPatientColumn,
          ),
        );
      }
      return Result.success(table);
    } on ImportFormatFailure catch (failure) {
      _logger.w('Import file refused: ${failure.details}');
      return Result.failure(failure);
    } on FileSystemException catch (error, stackTrace) {
      _logger.w('Cannot read $path', error: error, stackTrace: stackTrace);
      return Result.failure(
        FileAccessFailure(
          'Cannot read $path',
          path: path,
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Result<(int, int, int)>> apply(
    ImportPlan plan, {
    required Operator actor,
  }) => guardDatabase(_logger, 'apply import', () => _store.apply(plan, actor));
}
