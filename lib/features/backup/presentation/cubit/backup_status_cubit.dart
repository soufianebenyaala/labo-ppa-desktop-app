import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/result.dart';
import '../../../../shared/models/ui_notice.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/usecases/backup_use_cases.dart';

final class BackupStatusState extends Equatable {
  const BackupStatusState({
    this.lastBackupAt,
    this.isBackingUp = false,
    this.dailyCopyError,
    this.notice,
  });

  /// Last manual backup (UTC), shown as "Dernière sauvegarde".
  final DateTime? lastBackupAt;
  final bool isBackingUp;

  /// Why the last automatic daily copy failed; `null` when it worked.
  final String? dailyCopyError;
  final UiNotice? notice;

  BackupStatusState copyWith({
    DateTime? lastBackupAt,
    bool? isBackingUp,
    String? Function()? dailyCopyError,
    UiNotice? notice,
  }) => BackupStatusState(
    lastBackupAt: lastBackupAt ?? this.lastBackupAt,
    isBackingUp: isBackingUp ?? this.isBackingUp,
    dailyCopyError: dailyCopyError == null
        ? this.dailyCopyError
        : dailyCopyError(),
    notice: notice ?? this.notice,
  );

  @override
  List<Object?> get props => [
    lastBackupAt,
    isBackingUp,
    dailyCopyError,
    notice,
  ];
}

/// App-wide backup state: the "Sauvegarder" button and the automatic daily
/// copy (prototype L199). The copy is written at startup and again a few
/// seconds after data changes. A failure is shown but never blocks work.
class BackupStatusCubit extends Cubit<BackupStatusState> {
  BackupStatusCubit({
    required this._settings,
    required this._backups,
    required this._createBackup,
    required this._writeDailyCopy,
    this.debounce = const Duration(seconds: 5),
  }) : super(const BackupStatusState());

  final SettingsRepository _settings;
  final BackupRepository _backups;
  final CreateManualBackup _createBackup;
  final WriteDailyCopy _writeDailyCopy;

  /// Quiet time after a change before the daily copy is rewritten.
  final Duration debounce;

  StreamSubscription<Object?>? _settingsSub;
  StreamSubscription<void>? _changesSub;
  Timer? _timer;
  Future<void>? _running;
  bool _copyAgain = false;
  int _noticeId = 0;

  void start() {
    _settingsSub = _settings.watch().listen(
      (s) => emit(
        BackupStatusState(
          lastBackupAt: s.lastBackupAt,
          isBackingUp: state.isBackingUp,
          dailyCopyError: state.dailyCopyError,
          notice: state.notice,
        ),
      ),
      onError: (Object _) => emit(
        state.copyWith(
          notice: UiNotice(
            'Impossible de lire la date de la dernière sauvegarde.',
            id: ++_noticeId,
            isError: true,
          ),
        ),
      ),
    );
    _changesSub = _backups.watchDataChanges().listen((_) {
      _timer?.cancel();
      _timer = Timer(debounce, () => unawaited(writeDailyCopy()));
    });
    unawaited(writeDailyCopy());
  }

  /// Writes today's automatic copy now. A call during a copy schedules one
  /// more copy and completes when it is written.
  Future<void> writeDailyCopy() {
    final running = _running;
    if (running != null) {
      _copyAgain = true;
      return running;
    }
    return _running = _copyLoop().whenComplete(() => _running = null);
  }

  Future<void> _copyLoop() async {
    do {
      _copyAgain = false;
      final result = await _writeDailyCopy();
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          dailyCopyError: () => switch (result) {
            Success() => null,
            Err(:final failure) => failureMessage(failure),
          },
        ),
      );
    } while (_copyAgain);
  }

  /// "Sauvegarder": writes a complete backup file.
  Future<void> backupNow() async {
    if (state.isBackingUp) {
      return;
    }
    emit(state.copyWith(isBackingUp: true));
    final result = await _createBackup();
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        isBackingUp: false,
        notice: switch (result) {
          Success(value: final path) => UiNotice(
            'Sauvegarde enregistrée : $path',
            id: ++_noticeId,
          ),
          Err(:final failure) => UiNotice(
            failureMessage(failure),
            id: ++_noticeId,
            isError: true,
          ),
        },
      ),
    );
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _settingsSub?.cancel();
    await _changesSub?.cancel();
    return super.close();
  }
}
