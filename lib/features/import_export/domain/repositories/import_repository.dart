import '../../../../core/errors/result.dart';
import '../../../settings/domain/entities/operator.dart';
import '../entities/import_plan.dart';
import '../entities/import_table.dart';

/// Excel/CSV import from a local file.
abstract interface class ImportRepository {
  /// Reads [path] and finds its table. Fails with `ImportFormatFailure`
  /// (old/protected file, no Patient column, unreadable) or
  /// `FileAccessFailure`.
  Future<Result<ImportTable>> readFile(String path);

  /// Applies [plan] in one transaction: everything or nothing. Returns
  /// (added, updated, archived) counts.
  Future<Result<(int, int, int)>> apply(
    ImportPlan plan, {
    required Operator actor,
  });
}
