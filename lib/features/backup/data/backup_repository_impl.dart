import 'dart:convert';
import 'dart:io';

import 'package:logger/logger.dart';
import 'package:path/path.dart' as p;

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_guard.dart';
import '../../../core/errors/failures.dart';
import '../../../core/errors/result.dart';
import '../../../core/utils/app_paths.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/id_generator.dart';
import '../../settings/domain/entities/operator.dart';
import '../domain/entities/backup_preview.dart';
import '../domain/entities/restore_report.dart';
import '../domain/repositories/backup_repository.dart';
import '../domain/rules/merge_planner.dart';
import 'backup_codec.dart';
import 'backup_files.dart';
import 'backup_store.dart';
import 'legacy_prototype_mapper.dart';

/// [BackupRepository] writing JSON files and restoring into SQLite.
final class BackupRepositoryImpl implements BackupRepository {
  BackupRepositoryImpl(
    this._db,
    this._paths,
    this._logger,
    this._clock,
    IdGenerator ids,
  ) : _store = BackupStore(_db, ids, _clock),
      _legacy = LegacyPrototypeMapper(ids, _clock);

  final AppDatabase _db;
  final AppPaths _paths;
  final Logger _logger;
  final Clock _clock;
  final BackupStore _store;
  final LegacyPrototypeMapper _legacy;

  @override
  Future<Result<String>> createBackup({
    required String folder,
    required String fileName,
  }) => _guard('create backup', () => _writeBackup(p.join(folder, fileName)));

  @override
  Future<Result<BackupPreview>> inspect(
    String path,
  ) => _guard('inspect backup', () async {
    final Object? json;
    try {
      final text = await File(path).readAsString();
      json = jsonDecode(text.replaceFirst('\uFEFF', ''));
    } on FileSystemException catch (e) {
      throw FileAccessFailure(e.message, path: path, cause: e);
    } on FormatException catch (e) {
      throw BackupFormatFailure(
        'Not JSON',
        reason: 'le fichier n’est pas au format JSON.',
        cause: e,
      );
    }
    if (BackupCodec.isEnvelope(json)) {
      final (data, meta) = BackupCodec.decode(json! as Map<String, Object?>);
      return BackupPreview(
        path: path,
        format: BackupFormat.v1,
        data: data,
        mergePlan: MergePlanner.plan(data, await _store.currentKeys()),
        createdAt: meta.createdAt,
        appVersion: meta.appVersion,
      );
    }
    if (LegacyPrototypeMapper.looksLikePrototype(json)) {
      final imported = _legacy.map(json! as Map<String, Object?>);
      return BackupPreview(
        path: path,
        format: BackupFormat.legacyPrototype,
        data: imported.data,
        mergePlan: MergePlanner.plan(imported.data, await _store.currentKeys()),
        legacyNotes: imported.notes,
      );
    }
    throw const BackupFormatFailure(
      'Unknown JSON',
      reason: 'ni sauvegarde Labo PPA, ni données de l’ancienne version.',
    );
  });

  @override
  Future<Result<RestoreReport>> restoreReplace(
    BackupPreview preview, {
    required String safetyFolder,
  }) => _guard('restore (replace)', () async {
    final safety = await _safetyCopy(safetyFolder, merge: false);
    final dbCopy = await _databaseCopy();
    await _store.replaceAll(preview.data);
    _logger.i('Restored ${preview.path} (replace); safety copy $safety');
    return RestoreReport(
      jobCount: preview.data.jobs.length,
      safetyCopyPath: safety,
      databaseCopyPath: dbCopy,
    );
  });

  @override
  Future<Result<RestoreReport>> restoreMerge(
    BackupPreview preview, {
    required String safetyFolder,
    required Operator actor,
  }) => _guard('restore (merge)', () async {
    final safety = await _safetyCopy(safetyFolder, merge: true);
    // Plan again against the data as it is now, inside the same call.
    final plan = MergePlanner.plan(preview.data, await _store.currentKeys());
    final added = await _store.applyMerge(plan, actor);
    _logger.i('Merged ${preview.path}: $added dossier(s); safety $safety');
    return RestoreReport(jobCount: added, safetyCopyPath: safety);
  });

  @override
  Future<Result<String>> writeDailyCopy({
    required String folder,
    required LocalDate today,
    required int keepDays,
  }) => _guard('daily copy', () async {
    final path = await _writeBackup(
      p.join(folder, BackupFiles.dailyName(today)),
    );
    await BackupFiles.pruneDailyCopies(
      Directory(folder),
      today: today,
      keepDays: keepDays,
    );
    return path;
  });

  @override
  Stream<void> watchDataChanges() => _db.tableUpdates().map((_) {});

  Future<String> _writeBackup(String path) async {
    final data = await _store.readAll();
    final content = BackupCodec.encode(
      data,
      BackupMeta(
        formatVersion: BackupCodec.currentFormatVersion,
        schemaVersion: _db.schemaVersion,
        appVersion: AppConstants.appVersion,
        createdAt: _clock.now(),
      ),
    );
    try {
      return (await BackupFiles.writeAtomically(path, content)).path;
    } on FileSystemException catch (e) {
      throw FileAccessFailure(e.message, path: path, cause: e);
    }
  }

  Future<String> _safetyCopy(String folder, {required bool merge}) =>
      _writeBackup(
        p.join(
          folder,
          BackupFiles.safetyName(merge: merge, local: _clock.now().toLocal()),
        ),
      );

  /// Copy of the whole database file before a replace (`VACUUM INTO`).
  Future<String> _databaseCopy() async {
    final stamp = _clock
        .now()
        .toUtc()
        .toIso8601String()
        .replaceAll(RegExp('[^0-9]'), '')
        .substring(0, 14);
    final path = p.join(
      _paths.supportDirectory.path,
      'labo_ppa.before-restore-$stamp.sqlite',
    );
    final escaped = path.replaceAll("'", "''");
    await _db.customStatement("VACUUM INTO '$escaped'");
    return path;
  }

  Future<Result<T>> _guard<T>(String description, Future<T> Function() op) =>
      guardDatabase(_logger, description, op);
}
