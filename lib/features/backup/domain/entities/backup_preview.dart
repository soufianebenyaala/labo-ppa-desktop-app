import 'package:equatable/equatable.dart';

import 'backup_data.dart';
import 'merge_plan.dart';

/// Kind of file read by "Restaurer".
enum BackupFormat {
  /// Labo PPA desktop backup (`labo-ppa-backup`, version 1).
  v1,

  /// Data saved by the HTML prototype (`team` / `jobs` arrays).
  legacyPrototype,
}

/// A validated backup file, ready to be merged or restored.
final class BackupPreview extends Equatable {
  const BackupPreview({
    required this.path,
    required this.format,
    required this.data,
    required this.mergePlan,
    this.createdAt,
    this.appVersion,
    this.legacyNotes = const [],
  });

  final String path;
  final BackupFormat format;
  final BackupData data;

  /// What "Ajouter à mes données" would do with the current data.
  final MergePlan mergePlan;

  /// When the backup was made, if the file says so.
  final DateTime? createdAt;
  final String? appVersion;

  /// Corrections made while reading a legacy file (renumbered dossiers,
  /// unknown statuses…), shown before applying.
  final List<String> legacyNotes;

  @override
  List<Object?> get props => [path, format, createdAt, appVersion, mergePlan];
}
