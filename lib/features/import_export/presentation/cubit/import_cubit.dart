import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/files/file_dialogs.dart';
import '../../../../shared/models/ui_notice.dart';
import '../../domain/entities/import_plan.dart';
import '../../domain/entities/import_report.dart';
import '../../domain/entities/import_table.dart';
import '../../domain/repositories/report_renderer.dart';
import '../../domain/rules/import_planner.dart';
import '../../domain/usecases/import_use_cases.dart';

enum ImportStep { choose, reading, preview, applying, done }

final class ImportState extends Equatable {
  const ImportState({
    this.step = ImportStep.choose,
    this.fileName,
    this.mode = ImportMode.update,
    this.plan,
    this.report,
    this.undone = false,
    this.errorMessage,
    this.notice,
  });

  final ImportStep step;
  final String? fileName;
  final ImportMode mode;
  final ImportPlan? plan;
  final ImportReport? report;

  /// "Annuler l'import" was used.
  final bool undone;
  final String? errorMessage;
  final UiNotice? notice;

  ImportState copyWith({
    ImportStep? step,
    ImportMode? mode,
    ImportPlan? plan,
    ImportReport? report,
    bool? undone,
    String? Function()? errorMessage,
    UiNotice? notice,
  }) => ImportState(
    step: step ?? this.step,
    fileName: fileName,
    mode: mode ?? this.mode,
    plan: plan ?? this.plan,
    report: report ?? this.report,
    undone: undone ?? this.undone,
    errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
    notice: notice ?? this.notice,
  );

  @override
  List<Object?> get props => [
    step,
    fileName,
    mode,
    plan,
    report,
    undone,
    errorMessage,
    notice,
  ];
}

/// "Importer depuis Excel" wizard (prototype L640–666): choose a file,
/// preview with a mode, confirm, then keep or undo.
class ImportCubit extends Cubit<ImportState> {
  ImportCubit({
    required this._dialogs,
    required this._read,
    required this._prepare,
    required this._apply,
    required this._undo,
    required this._renderer,
  }) : super(const ImportState());

  final FileDialogs _dialogs;
  final ReadImportFile _read;
  final PrepareImportPlanner _prepare;
  final ApplyImport _apply;
  final UndoImport _undo;
  final ReportRenderer _renderer;

  ImportTable? _table;
  ImportPlanner? _planner;
  int _noticeId = 0;

  Future<void> chooseFile() async {
    final path = await _dialogs.pickFile(
      title: 'Importer depuis Excel',
      extensions: const ['xlsx', 'xlsm', 'csv'],
    );
    if (path == null || isClosed) {
      return;
    }
    emit(ImportState(step: ImportStep.reading, fileName: p.basename(path)));
    final table = await _read(path);
    if (table case Err(:final failure)) {
      return _back(failureMessage(failure));
    }
    final planner = await _prepare();
    if (planner case Err(:final failure)) {
      return _back(failureMessage(failure));
    }
    if (isClosed) {
      return;
    }
    _table = table.valueOrNull;
    _planner = planner.valueOrNull;
    emit(
      ImportState(
        step: ImportStep.preview,
        fileName: p.basename(path),
        plan: _planner!.plan(_table!, ImportMode.update),
      ),
    );
  }

  void setMode(ImportMode mode) {
    final table = _table;
    final planner = _planner;
    if (table == null || planner == null || state.step != ImportStep.preview) {
      return;
    }
    emit(state.copyWith(mode: mode, plan: planner.plan(table, mode)));
  }

  Future<void> apply() async {
    final plan = state.plan;
    if (plan == null || !plan.hasChanges || state.step != ImportStep.preview) {
      return;
    }
    emit(state.copyWith(step: ImportStep.applying, errorMessage: () => null));
    final result = await _apply(plan);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      Success(:final value) => state.copyWith(
        step: ImportStep.done,
        report: value,
      ),
      Err(:final failure) => state.copyWith(
        step: ImportStep.preview,
        errorMessage: () => failureMessage(failure),
      ),
    });
  }

  /// "Annuler l'import": restores the safety copy written just before.
  Future<void> undo() async {
    final report = state.report;
    if (report == null || state.undone) {
      return;
    }
    emit(state.copyWith(step: ImportStep.applying));
    final result = await _undo(report.safetyCopyPath);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      Success() => state.copyWith(step: ImportStep.done, undone: true),
      Err(:final failure) => state.copyWith(
        step: ImportStep.done,
        errorMessage: () => failureMessage(failure),
      ),
    });
  }

  /// "Télécharger un modèle".
  Future<void> saveTemplate() async {
    final path = await _dialogs.saveFile(
      title: 'Modèle d’import',
      suggestedName: 'modele-import-labo-ppa.xlsx',
      extensions: const ['xlsx'],
      bytes: await _renderer.importTemplate(),
    );
    if (path != null && !isClosed) {
      emit(
        state.copyWith(
          notice: UiNotice('Modèle enregistré : $path', id: ++_noticeId),
        ),
      );
    }
  }

  void restart() {
    _table = null;
    _planner = null;
    emit(const ImportState());
  }

  void _back(String message) {
    if (!isClosed) {
      emit(ImportState(errorMessage: message));
    }
  }
}
