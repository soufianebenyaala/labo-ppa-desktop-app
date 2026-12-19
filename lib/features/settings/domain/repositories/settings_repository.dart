import '../../../../core/errors/result.dart';
import '../entities/app_settings_snapshot.dart';
import '../entities/operator.dart';

/// Access to the business settings.
abstract interface class SettingsRepository {
  /// Current settings, then every change.
  Stream<AppSettingsSnapshot> watch();

  Future<Result<AppSettingsSnapshot>> load();

  Future<Result<void>> setOperator(Operator operator);

  Future<Result<void>> setDefaultDeliveryDays(int days);

  Future<Result<void>> setBackupRetentionDays(int days);

  /// `null` restores the default folder.
  Future<Result<void>> setBackupFolder(String? path);

  Future<Result<void>> recordBackup(DateTime at);
}
