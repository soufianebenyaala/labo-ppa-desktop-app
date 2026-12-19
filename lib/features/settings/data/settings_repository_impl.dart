import 'package:logger/logger.dart';

import '../../../core/constants/settings_keys.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_guard.dart';
import '../../../core/database/seed.dart';
import '../../../core/errors/failures.dart';
import '../../../core/errors/result.dart';
import '../../../core/utils/clock.dart';
import '../domain/entities/app_settings_snapshot.dart';
import '../domain/entities/operator.dart';
import '../domain/repositories/settings_repository.dart';

/// [SettingsRepository] backed by the `app_settings` table.
final class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._db, this._logger, this._clock);

  final AppDatabase _db;
  final Logger _logger;
  final Clock _clock;

  @override
  Stream<AppSettingsSnapshot> watch() =>
      _db.select(_db.appSettings).watch().map(_toSnapshot);

  @override
  Future<Result<AppSettingsSnapshot>> load() => guardDatabase(
    _logger,
    'load settings',
    () async => _toSnapshot(await _db.select(_db.appSettings).get()),
  );

  @override
  Future<Result<void>> setOperator(Operator operator) {
    if (operator.name.trim().isEmpty) {
      return Future.value(
        const Result.failure(
          ValidationFailure(field: 'operator', code: ValidationCode.required),
        ),
      );
    }
    return guardDatabase(_logger, 'set operator', () async {
      await _db.transaction(() async {
        await _put(SettingsKeys.currentOperatorName, operator.name.trim());
        await _put(
          SettingsKeys.currentOperatorMemberId,
          operator.memberId ?? '',
        );
      });
    });
  }

  @override
  Future<Result<void>> setDefaultDeliveryDays(int days) => _putInt(
    SettingsKeys.defaultDeliveryDays,
    days,
    AppSettingsSnapshot.minDeliveryDays,
    AppSettingsSnapshot.maxDeliveryDays,
    'defaultDeliveryDays',
  );

  @override
  Future<Result<void>> setBackupRetentionDays(int days) => _putInt(
    SettingsKeys.backupRetentionDays,
    days,
    AppSettingsSnapshot.minRetentionDays,
    AppSettingsSnapshot.maxRetentionDays,
    'backupRetentionDays',
  );

  @override
  Future<Result<void>> setBackupFolder(String? path) => guardDatabase(
    _logger,
    'set backup folder',
    () => _put(SettingsKeys.backupFolder, path?.trim() ?? ''),
  );

  @override
  Future<Result<void>> recordBackup(DateTime at) => guardDatabase(
    _logger,
    'record backup',
    () => _put(SettingsKeys.lastBackupAt, at.toUtc().toIso8601String()),
  );

  Future<Result<void>> _putInt(
    String key,
    int value,
    int min,
    int max,
    String field,
  ) {
    if (value < min || value > max) {
      return Future.value(
        Result.failure(
          ValidationFailure(field: field, code: ValidationCode.outOfRange),
        ),
      );
    }
    return guardDatabase(_logger, 'set $key', () => _put(key, '$value'));
  }

  Future<void> _put(String key, String value) => _db
      .into(_db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(
          key: key,
          value: value,
          updatedAt: _clock.now().toUtc(),
        ),
      );

  AppSettingsSnapshot _toSnapshot(List<AppSettingRow> rows) {
    final values = {for (final row in rows) row.key: row.value};
    String? text(String key) {
      final value = values[key]?.trim();
      return value == null || value.isEmpty ? null : value;
    }

    final operatorName = text(SettingsKeys.currentOperatorName);
    return AppSettingsSnapshot(
      operator: operatorName == null
          ? Operator.chief
          : Operator(
              name: operatorName,
              memberId: text(SettingsKeys.currentOperatorMemberId),
            ),
      defaultDeliveryDays:
          int.tryParse(text(SettingsKeys.defaultDeliveryDays) ?? '') ??
          defaultDeliveryDays,
      backupRetentionDays:
          int.tryParse(text(SettingsKeys.backupRetentionDays) ?? '') ??
          defaultBackupRetentionDays,
      backupFolder: text(SettingsKeys.backupFolder),
      lastBackupAt: DateTime.tryParse(text(SettingsKeys.lastBackupAt) ?? ''),
    );
  }
}
