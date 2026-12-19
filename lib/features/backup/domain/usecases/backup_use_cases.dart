import '../../../../core/errors/result.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../entities/backup_preview.dart';
import '../entities/restore_report.dart';
import '../repositories/backup_repository.dart';

/// Folder where backups go: the chosen one, or the default.
final class BackupFolderResolver {
  const BackupFolderResolver(this._settings, this._defaultFolder);

  final SettingsRepository _settings;
  final String _defaultFolder;

  Future<Result<String>> call() async {
    final loaded = await _settings.load();
    return switch (loaded) {
      Success(value: final s) => Result.success(
        s.backupFolder ?? _defaultFolder,
      ),
      Err(:final failure) => Result.failure(failure),
    };
  }
}

/// "Sauvegarder": writes `sauvegarde-labo-ppa-<date>-<hhmm>.json` and
/// records the time shown as "Dernière sauvegarde".
final class CreateManualBackup {
  const CreateManualBackup(
    this._backups,
    this._settings,
    this._folder,
    this._clock,
    this._fileName,
  );

  final BackupRepository _backups;
  final SettingsRepository _settings;
  final BackupFolderResolver _folder;
  final Clock _clock;
  final String Function(DateTime local) _fileName;

  Future<Result<String>> call() async {
    final folder = await _folder();
    if (folder case Err(:final failure)) {
      return Result.failure(failure);
    }
    final now = _clock.now();
    final written = await _backups.createBackup(
      folder: folder.valueOrNull!,
      fileName: _fileName(now.toLocal()),
    );
    if (written case Success()) {
      final recorded = await _settings.recordBackup(now);
      if (recorded case Err(:final failure)) {
        return Result.failure(failure);
      }
    }
    return written;
  }
}

/// Automatic daily copy (prototype L199), kept for the configured days.
final class WriteDailyCopy {
  const WriteDailyCopy(
    this._backups,
    this._settings,
    this._folder,
    this._clock,
  );

  final BackupRepository _backups;
  final SettingsRepository _settings;
  final BackupFolderResolver _folder;
  final Clock _clock;

  Future<Result<String>> call() async {
    final folder = await _folder();
    final settings = await _settings.load();
    if (folder case Err(:final failure)) {
      return Result.failure(failure);
    }
    if (settings case Err(:final failure)) {
      return Result.failure(failure);
    }
    return _backups.writeDailyCopy(
      folder: folder.valueOrNull!,
      today: LocalDate.today(_clock),
      keepDays: settings.valueOrNull!.backupRetentionDays,
    );
  }
}

/// Reads a file chosen in "Restaurer".
final class InspectBackupFile {
  const InspectBackupFile(this._backups);

  final BackupRepository _backups;

  Future<Result<BackupPreview>> call(String path) => _backups.inspect(path);
}

/// Applies a previewed backup: merge ("Ajouter à mes données") or replace
/// ("Remplacer toutes mes données"). A safety copy is always written first.
final class ApplyBackup {
  const ApplyBackup(this._backups, this._settings, this._folder);

  final BackupRepository _backups;
  final SettingsRepository _settings;
  final BackupFolderResolver _folder;

  Future<Result<RestoreReport>> call(
    BackupPreview preview, {
    required bool replace,
  }) async {
    final folder = await _folder();
    final settings = await _settings.load();
    if (folder case Err(:final failure)) {
      return Result.failure(failure);
    }
    if (settings case Err(:final failure)) {
      return Result.failure(failure);
    }
    return replace
        ? _backups.restoreReplace(preview, safetyFolder: folder.valueOrNull!)
        : _backups.restoreMerge(
            preview,
            safetyFolder: folder.valueOrNull!,
            actor: settings.valueOrNull!.operator,
          );
  }
}
