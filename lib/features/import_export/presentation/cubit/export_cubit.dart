import 'dart:async';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/files/document_printer.dart';
import '../../../../core/files/file_dialogs.dart';
import '../../../../shared/models/ui_notice.dart';
import '../../../team/domain/entities/team_member.dart';
import '../../../team/domain/entities/team_role.dart';
import '../../../team/domain/repositories/team_repository.dart';
import '../../domain/entities/report_data.dart';
import '../../domain/repositories/report_renderer.dart';
import '../../domain/rules/report_texts.dart';
import '../../domain/usecases/report_use_cases.dart';

final class ExportState extends Equatable {
  const ExportState({
    this.practitioners = const [],
    this.practitionerId,
    this.includeArchived = false,
    this.busy = false,
    this.notice,
  });

  /// All practitioners (inactive ones keep their dossiers).
  final List<TeamMember> practitioners;

  /// `null` = all practitioners.
  final String? practitionerId;
  final bool includeArchived;
  final bool busy;
  final UiNotice? notice;

  ExportState copyWith({
    List<TeamMember>? practitioners,
    String? Function()? practitionerId,
    bool? includeArchived,
    bool? busy,
    UiNotice? notice,
  }) => ExportState(
    practitioners: practitioners ?? this.practitioners,
    practitionerId: practitionerId == null
        ? this.practitionerId
        : practitionerId(),
    includeArchived: includeArchived ?? this.includeArchived,
    busy: busy ?? this.busy,
    notice: notice ?? this.notice,
  );

  @override
  List<Object?> get props => [
    practitioners,
    practitionerId,
    includeArchived,
    busy,
    notice,
  ];
}

/// "Exporter / imprimer" dialog: Excel, PDF and print, for all dossiers or
/// one practitioner (prototype export dialog, L524–530).
class ExportCubit extends Cubit<ExportState> {
  ExportCubit({
    required this._team,
    required this._load,
    required this._renderer,
    required this._dialogs,
    required this._printer,
  }) : super(const ExportState());

  final TeamRepository _team;
  final LoadReportData _load;
  final ReportRenderer _renderer;
  final FileDialogs _dialogs;
  final DocumentPrinter _printer;
  int _noticeId = 0;

  Future<void> start() async {
    final members = await _team.getAll(role: TeamRole.practitioner);
    if (isClosed) {
      return;
    }
    switch (members) {
      case Success(:final value):
        emit(state.copyWith(practitioners: value));
      case Err(:final failure):
        _error(failure);
    }
  }

  void selectPractitioner(String? id) =>
      emit(state.copyWith(practitionerId: () => id));

  void setIncludeArchived(bool value) =>
      emit(state.copyWith(includeArchived: value));

  Future<void> exportExcel() => _run((data, name) async {
    final path = await _dialogs.saveFile(
      title: 'Exporter vers Excel',
      suggestedName: '$name.xlsx',
      extensions: const ['xlsx'],
      bytes: await _renderer.excel(data),
    );
    return path == null ? null : 'Fichier Excel enregistré : $path';
  });

  Future<void> exportPdf() => _run((data, name) async {
    final path = await _dialogs.saveFile(
      title: 'Enregistrer en PDF',
      suggestedName: '$name.pdf',
      extensions: const ['pdf'],
      bytes: await _renderer.pdf(data),
    );
    return path == null ? null : 'PDF enregistré : $path';
  });

  Future<void> printReport() => _run((data, name) async {
    final Uint8List bytes = await _renderer.pdf(data);
    final printed = await _printer.printPdf(bytes, name: name);
    return switch (printed) {
      Success(value: true) => 'Rapport envoyé à l’imprimante.',
      Success() => null,
      Err(:final failure) => throw failure,
    };
  });

  ExportScope get _scope {
    final id = state.practitionerId;
    final name = state.practitioners
        .where((m) => m.id == id)
        .map((m) => m.fullName)
        .firstOrNull;
    return ExportScope(
      practitionerId: id,
      practitionerName: name,
      includeArchived: state.includeArchived,
    );
  }

  Future<void> _run(
    Future<String?> Function(ReportData data, String fileName) action,
  ) async {
    if (state.busy) {
      return;
    }
    emit(state.copyWith(busy: true));
    try {
      final scope = _scope;
      final data = await _load(scope);
      switch (data) {
        case Err(:final failure):
          _error(failure);
        case Success(:final value):
          final message = await action(
            value,
            ReportTexts.fileBaseName(scope, value.today),
          );
          if (message != null && !isClosed) {
            emit(state.copyWith(notice: UiNotice(message, id: ++_noticeId)));
          }
      }
    } on Failure catch (failure) {
      _error(failure);
    } on Object catch (error, stackTrace) {
      _error(
        UnexpectedFailure(
          'Export failed: $error',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    } finally {
      if (!isClosed) {
        emit(state.copyWith(busy: false));
      }
    }
  }

  void _error(Failure failure) {
    if (!isClosed) {
      emit(
        state.copyWith(
          notice: UiNotice(
            failureMessage(failure),
            id: ++_noticeId,
            isError: true,
          ),
        ),
      );
    }
  }
}
