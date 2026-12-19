import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../../../shared/models/load_status.dart';
import '../../../../shared/models/ui_notice.dart';
import '../../domain/entities/prosthesis_type.dart';
import '../../domain/usecases/prosthesis_type_use_cases.dart';
import 'prosthesis_types_state.dart';

/// State of the "Types de prothèses" page.
class ProsthesisTypesCubit extends Cubit<ProsthesisTypesState> {
  ProsthesisTypesCubit({
    required this._watchTypes,
    required this._watchUsage,
    required this._createType,
    required this._renameType,
    required this._setTypeActive,
    required this._moveType,
  }) : super(const ProsthesisTypesState());

  final WatchProsthesisTypes _watchTypes;
  final WatchProsthesisTypeUsage _watchUsage;
  final CreateProsthesisType _createType;
  final RenameProsthesisType _renameType;
  final SetProsthesisTypeActive _setTypeActive;
  final MoveProsthesisType _moveType;

  StreamSubscription<List<ProsthesisType>>? _typesSub;
  StreamSubscription<Map<String, int>>? _usageSub;
  int _noticeId = 0;

  void start() {
    emit(state.copyWith(status: LoadStatus.loading));
    _typesSub = _watchTypes().listen(
      (types) => emit(state.copyWith(status: LoadStatus.ready, types: types)),
      onError: (Object _) => emit(
        state.copyWith(
          status: LoadStatus.failure,
          errorMessage: 'Impossible de charger les types de prothèses.',
        ),
      ),
    );
    _usageSub = _watchUsage().listen(
      (usage) => emit(state.copyWith(usage: usage)),
    );
  }

  void retry() {
    unawaited(_typesSub?.cancel());
    unawaited(_usageSub?.cancel());
    start();
  }

  Future<bool> add(String label) async =>
      _report(await _createType(label), 'Type ajouté : ${label.trim()}');

  Future<bool> rename(ProsthesisType type, String label) async => _report(
    await _renameType(type.id, label),
    'Type renommé. Les dossiers existants gardent l’ancien libellé.',
  );

  Future<bool> setActive(
    ProsthesisType type, {
    required bool isActive,
  }) async => _report(
    await _setTypeActive(type.id, isActive: isActive),
    isActive
        ? '« ${type.label} » est de nouveau proposé.'
        : '« ${type.label} » n’est plus proposé pour les nouveaux dossiers.',
  );

  Future<bool> move(ProsthesisType type, int offset) async =>
      _report(await _moveType(type.id, offset), null);

  bool _report(Result<Object?> result, String? successMessage) {
    switch (result) {
      case Success():
        if (successMessage != null) {
          emit(
            state.copyWith(notice: UiNotice(successMessage, id: ++_noticeId)),
          );
        }
      case Err(:final failure):
        final message =
            failure is ValidationFailure &&
                failure.code == ValidationCode.duplicate
            ? 'Ce type de prothèse existe déjà.'
            : failureMessage(failure);
        emit(
          state.copyWith(
            notice: UiNotice(message, id: ++_noticeId, isError: true),
          ),
        );
    }
    return result.isSuccess;
  }

  @override
  Future<void> close() async {
    await _typesSub?.cancel();
    await _usageSub?.cancel();
    return super.close();
  }
}
