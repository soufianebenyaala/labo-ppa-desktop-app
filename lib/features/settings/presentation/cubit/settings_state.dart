import 'package:equatable/equatable.dart';

import '../../../../shared/models/load_status.dart';
import '../../../../shared/models/ui_notice.dart';
import '../../domain/entities/app_settings_snapshot.dart';
import '../../domain/entities/database_info.dart';

final class SettingsState extends Equatable {
  const SettingsState({
    required this.defaultBackupFolder,
    this.status = LoadStatus.loading,
    this.settings,
    this.databaseInfo,
    this.errorMessage,
    this.notice,
  });

  final LoadStatus status;
  final AppSettingsSnapshot? settings;
  final DatabaseInfo? databaseInfo;

  /// Folder used when no backup folder was chosen.
  final String defaultBackupFolder;
  final String? errorMessage;
  final UiNotice? notice;

  /// Folder backups are written to.
  String get backupFolder => settings?.backupFolder ?? defaultBackupFolder;

  SettingsState copyWith({
    LoadStatus? status,
    AppSettingsSnapshot? settings,
    DatabaseInfo? databaseInfo,
    String? errorMessage,
    UiNotice? notice,
  }) => SettingsState(
    defaultBackupFolder: defaultBackupFolder,
    status: status ?? this.status,
    settings: settings ?? this.settings,
    databaseInfo: databaseInfo ?? this.databaseInfo,
    errorMessage: errorMessage ?? this.errorMessage,
    notice: notice ?? this.notice,
  );

  @override
  List<Object?> get props => [
    status,
    settings,
    databaseInfo,
    defaultBackupFolder,
    errorMessage,
    notice,
  ];
}
