import '../../../../core/errors/result.dart';
import '../../../../core/utils/local_date.dart';
import '../../../settings/domain/entities/operator.dart';
import '../entities/backup_preview.dart';
import '../entities/restore_report.dart';

/// Local backups: JSON files in a folder of this computer. Nothing is ever
/// sent over the network.
abstract interface class BackupRepository {
  /// Writes a complete backup; returns its path.
  Future<Result<String>> createBackup({
    required String folder,
    required String fileName,
  });

  /// Reads and validates a file (v1 or prototype format).
  Future<Result<BackupPreview>> inspect(String path);

  /// Replaces all data by the backup's (after a safety copy).
  Future<Result<RestoreReport>> restoreReplace(
    BackupPreview preview, {
    required String safetyFolder,
  });

  /// Adds the backup's new people, types and dossiers (after a safety copy).
  Future<Result<RestoreReport>> restoreMerge(
    BackupPreview preview, {
    required String safetyFolder,
    required Operator actor,
  });

  /// Writes today's automatic copy and removes copies older than
  /// [keepDays] days. Returns the copy's path.
  Future<Result<String>> writeDailyCopy({
    required String folder,
    required LocalDate today,
    required int keepDays,
  });

  /// Emits after any change to the data (to schedule the daily copy).
  Stream<void> watchDataChanges();
}
