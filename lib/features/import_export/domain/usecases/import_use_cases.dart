import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../../../backup/domain/entities/restore_report.dart';
import '../../../backup/domain/repositories/backup_repository.dart';
import '../../../backup/domain/usecases/backup_use_cases.dart';
import '../../../jobs/domain/entities/job_filter.dart';
import '../../../jobs/domain/repositories/job_repository.dart';
import '../../../prosthesis_types/domain/repositories/prosthesis_type_repository.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../../team/domain/repositories/team_repository.dart';
import '../entities/import_plan.dart';
import '../entities/import_report.dart';
import '../entities/import_table.dart';
import '../repositories/import_repository.dart';
import '../rules/import_planner.dart';

/// Reads a chosen file and finds its table.
final class ReadImportFile {
  const ReadImportFile(this._imports);

  final ImportRepository _imports;

  Future<Result<ImportTable>> call(String path) => _imports.readFile(path);
}

/// Loads the current data once and returns a planner, so the preview can
/// be recomputed instantly when the mode changes.
final class PrepareImportPlanner {
  const PrepareImportPlanner(
    this._jobs,
    this._team,
    this._types,
    this._settings,
    this._clock,
  );

  final JobRepository _jobs;
  final TeamRepository _team;
  final ProsthesisTypeRepository _types;
  final SettingsRepository _settings;
  final Clock _clock;

  Future<Result<ImportPlanner>> call() async {
    final today = LocalDate.today(_clock);
    final settings = await _settings.load();
    final members = await _team.getAll();
    final types = await _types.getAll();
    for (final r in <Result<Object?>>[settings, members, types]) {
      if (r case Err(:final failure)) {
        return Result.failure(failure);
      }
    }
    try {
      final items = await _jobs
          .watchJobs(const JobFilter(archive: ArchiveFilter.all), today: today)
          .first;
      return Result.success(
        ImportPlanner(
          jobs: [for (final i in items) i.job],
          members: members.valueOrNull!,
          types: types.valueOrNull!,
          today: today,
          defaultDeliveryDays: settings.valueOrNull!.defaultDeliveryDays,
        ),
      );
    } on Object catch (error) {
      return Result.failure(
        error is Failure ? error : UnexpectedFailure('$error', cause: error),
      );
    }
  }
}

/// Writes a safety backup, then applies the plan in one transaction.
final class ApplyImport {
  const ApplyImport(
    this._backups,
    this._imports,
    this._settings,
    this._folder,
    this._clock,
    this._safetyName,
  );

  final BackupRepository _backups;
  final ImportRepository _imports;
  final SettingsRepository _settings;
  final BackupFolderResolver _folder;
  final Clock _clock;
  final String Function(DateTime local) _safetyName;

  Future<Result<ImportReport>> call(ImportPlan plan) async {
    final folder = await _folder();
    final settings = await _settings.load();
    if (folder case Err(:final failure)) {
      return Result.failure(failure);
    }
    if (settings case Err(:final failure)) {
      return Result.failure(failure);
    }
    final safety = await _backups.createBackup(
      folder: folder.valueOrNull!,
      fileName: _safetyName(_clock.now().toLocal()),
    );
    if (safety case Err(:final failure)) {
      return Result.failure(failure);
    }
    final applied = await _imports.apply(
      plan,
      actor: settings.valueOrNull!.operator,
    );
    return switch (applied) {
      Success(value: (final added, final updated, final archived)) =>
        Result.success(
          ImportReport(
            added: added,
            updated: updated,
            archived: archived,
            safetyCopyPath: safety.valueOrNull!,
          ),
        ),
      Err(:final failure) => Result.failure(failure),
    };
  }
}

/// "Annuler l'import": restores the safety backup written before it.
final class UndoImport {
  const UndoImport(this._backups, this._folder);

  final BackupRepository _backups;
  final BackupFolderResolver _folder;

  Future<Result<RestoreReport>> call(String safetyCopyPath) async {
    final folder = await _folder();
    if (folder case Err(:final failure)) {
      return Result.failure(failure);
    }
    final preview = await _backups.inspect(safetyCopyPath);
    return switch (preview) {
      Success(:final value) => _backups.restoreReplace(
        value,
        safetyFolder: folder.valueOrNull!,
      ),
      Err(:final failure) => Result.failure(failure),
    };
  }
}
