import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/files/file_dialogs.dart';
import '../../../../core/files/folder_opener.dart';
import '../../../../shared/models/load_status.dart';
import '../../../../shared/models/ui_notice.dart';
import '../../domain/entities/app_settings_snapshot.dart';
import '../../domain/repositories/database_info_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import 'settings_state.dart';

/// State of the "Paramètres" page. Settings without business logic are
/// written through the repository directly (ADR-026).
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required this._settings,
    required this._databaseInfo,
    required this._dialogs,
    required this._folders,
    required String defaultBackupFolder,
  }) : super(SettingsState(defaultBackupFolder: defaultBackupFolder));

  final SettingsRepository _settings;
  final DatabaseInfoRepository _databaseInfo;
  final FileDialogs _dialogs;
  final FolderOpener _folders;

  StreamSubscription<AppSettingsSnapshot>? _sub;
  int _noticeId = 0;

  void start() {
    _sub = _settings.watch().listen(
      (settings) =>
          emit(state.copyWith(status: LoadStatus.ready, settings: settings)),
      onError: (Object _) => emit(
        state.copyWith(
          status: LoadStatus.failure,
          errorMessage: 'Impossible de charger les paramètres.',
        ),
      ),
    );
    unawaited(refreshDatabaseInfo());
  }

  Future<void> refreshDatabaseInfo() async {
    final info = await _databaseInfo.load();
    switch (info) {
      case Success(:final value):
        emit(state.copyWith(databaseInfo: value));
      case Err(:final failure):
        _notify(Result<void>.failure(failure), '');
    }
  }

  Future<bool> setDefaultDeliveryDays(int days) async => _notify(
    await _settings.setDefaultDeliveryDays(days),
    'Délai de livraison par défaut : $days jour(s).',
  );

  Future<bool> setBackupRetentionDays(int days) async => _notify(
    await _settings.setBackupRetentionDays(days),
    'Copies automatiques conservées : $days jour(s).',
  );

  Future<void> chooseBackupFolder() async {
    final path = await _dialogs.pickDirectory(
      title: 'Dossier des sauvegardes',
      initial: state.backupFolder,
    );
    if (path != null) {
      _notify(
        await _settings.setBackupFolder(path),
        'Les sauvegardes seront enregistrées dans « $path ».',
      );
    }
  }

  Future<void> resetBackupFolder() async => _notify(
    await _settings.setBackupFolder(null),
    'Dossier des sauvegardes par défaut rétabli.',
  );

  Future<void> openDatabaseFolder() async {
    final folder = state.databaseInfo?.folderPath;
    if (folder != null) {
      _notify(await _folders.open(folder), null);
    }
  }

  Future<void> openBackupFolder() async =>
      _notify(await _folders.open(state.backupFolder), null);

  bool _notify(Result<void> result, String? successMessage) {
    switch (result) {
      case Success():
        if (successMessage != null && successMessage.isNotEmpty) {
          emit(
            state.copyWith(notice: UiNotice(successMessage, id: ++_noticeId)),
          );
        }
        return true;
      case Err(:final failure):
        emit(
          state.copyWith(
            notice: UiNotice(
              failureMessage(failure),
              id: ++_noticeId,
              isError: true,
            ),
          ),
        );
        return false;
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
