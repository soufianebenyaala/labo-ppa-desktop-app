import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/result.dart';
import '../../../team/domain/entities/team_member.dart';
import '../../../team/domain/usecases/team_use_cases.dart';
import '../../domain/entities/operator.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/usecases/select_operator.dart';

final class OperatorState extends Equatable {
  const OperatorState({
    this.current = Operator.chief,
    this.activeMembers = const [],
    this.errorMessage,
  });

  final Operator current;

  /// Members that can be chosen (active only, decision Q4).
  final List<TeamMember> activeMembers;
  final String? errorMessage;

  OperatorState copyWith({
    Operator? current,
    List<TeamMember>? activeMembers,
    String? errorMessage,
  }) => OperatorState(
    current: current ?? this.current,
    activeMembers: activeMembers ?? this.activeMembers,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [current, activeMembers, errorMessage];
}

/// "Connecté en tant que" selector in the sidebar footer.
class OperatorCubit extends Cubit<OperatorState> {
  OperatorCubit({
    required this._settings,
    required this._watchMembers,
    required this._selectOperator,
  }) : super(const OperatorState());

  final SettingsRepository _settings;
  final WatchTeamMembers _watchMembers;
  final SelectOperator _selectOperator;

  StreamSubscription<Object?>? _settingsSub;
  StreamSubscription<Object?>? _membersSub;

  void start() {
    _settingsSub = _settings.watch().listen(
      (s) => emit(state.copyWith(current: s.operator)),
      onError: _onError,
    );
    _membersSub = _watchMembers(isActive: true).listen(
      (members) => emit(state.copyWith(activeMembers: members)),
      onError: _onError,
    );
  }

  /// `null` selects "Chef de laboratoire".
  Future<void> select(String? memberId) async {
    final result = await _selectOperator(memberId);
    if (result case Err(:final failure)) {
      emit(state.copyWith(errorMessage: failureMessage(failure)));
    }
  }

  void _onError(Object error) => emit(
    state.copyWith(errorMessage: 'Impossible de lire l’opérateur actuel.'),
  );

  @override
  Future<void> close() async {
    await _settingsSub?.cancel();
    await _membersSub?.cancel();
    return super.close();
  }
}
