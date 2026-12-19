import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/clock.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/usecases/backup_use_cases.dart';

final class BackupStatusState extends Equatable {
  const BackupStatusState({this.lastCopyAt, this.dailyCopyError});

  /// When the automatic copy was last written in this session (UTC).
  final DateTime? lastCopyAt;

  /// Why the last automatic copy failed; `null` when it worked.
  final String? dailyCopyError;

  @override
  List<Object?> get props => [lastCopyAt, dailyCopyError];
}

/// App-wide automatic copy (prototype L199). The copy is written at startup
/// and again a few seconds after data changes, so no manual "Sauvegarder"
/// is needed. A failure is shown but never blocks work.
class BackupStatusCubit extends Cubit<BackupStatusState> {
  BackupStatusCubit({
    required this._backups,
    required this._writeDailyCopy,
    required this._clock,
    this.debounce = const Duration(seconds: 5),
  }) : super(const BackupStatusState());

  final BackupRepository _backups;
  final WriteDailyCopy _writeDailyCopy;
  final Clock _clock;

  /// Quiet time after a change before the copy is rewritten.
  final Duration debounce;

  StreamSubscription<void>? _changesSub;
  Timer? _timer;
  Future<void>? _running;
  bool _copyAgain = false;

  void start() {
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
      emit(switch (result) {
        Success() => BackupStatusState(lastCopyAt: _clock.now()),
        Err(:final failure) => BackupStatusState(
          lastCopyAt: state.lastCopyAt,
          dailyCopyError: failureMessage(failure),
        ),
      });
    } while (_copyAgain);
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _changesSub?.cancel();
    return super.close();
  }
}
