/// Keys of the `app_settings` table (business settings that travel with
/// backups, ADR-013).
abstract final class SettingsKeys {
  /// Next sequence number for automatic dossier numbers (`PPA-NNNN`).
  static const String nextDossierSequence = 'next_dossier_sequence';

  /// Name of the operator recorded in history entries.
  static const String currentOperatorName = 'current_operator_name';

  /// Team member id of the operator, empty for "Chef de laboratoire".
  static const String currentOperatorMemberId = 'current_operator_member_id';

  /// ISO 8601 UTC time of the last backup.
  static const String lastBackupAt = 'last_backup_at';

  /// Folder for automatic daily copies and safety backups.
  static const String backupFolder = 'backup_folder';

  /// Default delay between reception and delivery, in days (prototype: 7).
  static const String defaultDeliveryDays = 'default_delivery_days';

  /// Number of daily automatic copies to keep.
  static const String backupRetentionDays = 'backup_retention_days';
}
