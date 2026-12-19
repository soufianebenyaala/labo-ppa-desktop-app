import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/files/file_dialogs.dart';
import '../../domain/entities/backup_preview.dart';
import '../../domain/entities/restore_report.dart';
import '../../domain/usecases/backup_use_cases.dart';

enum RestoreStep { choose, reading, preview, applying, done }

final class RestoreState extends Equatable {
  const RestoreState({
    this.step = RestoreStep.choose,
    this.preview,
    this.report,
    this.replaced = false,
    this.errorMessage,
  });

  final RestoreStep step;
  final BackupPreview? preview;
  final RestoreReport? report;

  /// Whether the applied restore replaced all data (vs. merge).
  final bool replaced;
  final String? errorMessage;

  @override
  List<Object?> get props => [step, preview, report, replaced, errorMessage];
}

/// "Restaurer une sauvegarde": choose a file, preview it, then merge or
/// replace (prototype restore dialogs, L443–463).
class RestoreCubit extends Cubit<RestoreState> {
  RestoreCubit({
    required this._dialogs,
    required this._inspect,
    required this._apply,
    required this._folder,
  }) : super(const RestoreState());

  final FileDialogs _dialogs;
  final InspectBackupFile _inspect;
  final ApplyBackup _apply;
  final BackupFolderResolver _folder;

  Future<void> chooseFile() async {
    final folder = (await _folder()).valueOrNull;
    final path = await _dialogs.pickFile(
      title: 'Choisir une sauvegarde',
      extensions: const ['json'],
      initialDirectory: folder,
    );
    if (path == null || isClosed) {
      return;
    }
    emit(const RestoreState(step: RestoreStep.reading));
    final result = await _inspect(path);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      Success(value: final preview) => RestoreState(
        step: RestoreStep.preview,
        preview: preview,
      ),
      Err(:final failure) => RestoreState(
        errorMessage: failureMessage(failure),
      ),
    });
  }

  /// Applies the previewed file. The page asks for confirmation first.
  Future<void> apply({required bool replace}) async {
    final preview = state.preview;
    if (preview == null || state.step != RestoreStep.preview) {
      return;
    }
    emit(RestoreState(step: RestoreStep.applying, preview: preview));
    final result = await _apply(preview, replace: replace);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      Success(value: final report) => RestoreState(
        step: RestoreStep.done,
        preview: preview,
        report: report,
        replaced: replace,
      ),
      Err(:final failure) => RestoreState(
        step: RestoreStep.preview,
        preview: preview,
        errorMessage: failureMessage(failure),
      ),
    });
  }

  void restart() => emit(const RestoreState());
}
