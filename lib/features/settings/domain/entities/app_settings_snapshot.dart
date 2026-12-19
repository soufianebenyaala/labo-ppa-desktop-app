import 'package:equatable/equatable.dart';

import 'operator.dart';

/// Business settings stored in the database (ADR-013).
final class AppSettingsSnapshot extends Equatable {
  const AppSettingsSnapshot({
    required this.operator,
    required this.defaultDeliveryDays,
    required this.backupRetentionDays,
    this.backupFolder,
    this.lastBackupAt,
  });

  /// Allowed range for [defaultDeliveryDays].
  static const int minDeliveryDays = 0;
  static const int maxDeliveryDays = 365;

  /// Allowed range for [backupRetentionDays].
  static const int minRetentionDays = 1;
  static const int maxRetentionDays = 3650;

  final Operator operator;

  /// Days between reception and expected delivery for new dossiers.
  final int defaultDeliveryDays;

  /// Number of automatic daily copies kept.
  final int backupRetentionDays;

  /// Folder chosen for backups, or `null` for the default
  /// (`Documents\Labo PPA\Sauvegardes`).
  final String? backupFolder;

  /// Time of the last backup (UTC), if any.
  final DateTime? lastBackupAt;

  @override
  List<Object?> get props => [
    operator,
    defaultDeliveryDays,
    backupRetentionDays,
    backupFolder,
    lastBackupAt,
  ];
}
