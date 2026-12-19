import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/result.dart';
import '../../../../shared/models/load_status.dart';
import '../../../../shared/models/ui_notice.dart';
import '../../domain/entities/team_member.dart';
import '../../domain/entities/team_role.dart';
import '../../domain/rules/team_member_name_rules.dart';
import '../../domain/usecases/team_use_cases.dart';
import '../team_labels.dart';
import 'team_state.dart';

/// State of the "Équipe" page.
class TeamCubit extends Cubit<TeamState> {
  TeamCubit({
    required this._watchMembers,
    required this._watchJobCounts,
    required this._createMember,
    required this._renameMember,
    required this._setMemberActive,
  }) : super(const TeamState());

  final WatchTeamMembers _watchMembers;
  final WatchTeamJobCounts _watchJobCounts;
  final CreateTeamMember _createMember;
  final RenameTeamMember _renameMember;
  final SetTeamMemberActive _setMemberActive;

  StreamSubscription<List<TeamMember>>? _membersSub;
  StreamSubscription<Map<String, int>>? _countsSub;
  int _noticeId = 0;

  /// Starts following members and dossier counts.
  void start() {
    emit(state.copyWith(status: LoadStatus.loading));
    _membersSub = _watchMembers().listen(
      (members) =>
          emit(state.copyWith(status: LoadStatus.ready, members: members)),
      onError: (Object _) => emit(
        state.copyWith(
          status: LoadStatus.failure,
          errorMessage: 'Impossible de charger l’équipe.',
        ),
      ),
    );
    _countsSub = _watchJobCounts().listen(
      (counts) => emit(state.copyWith(jobCounts: counts)),
    );
  }

  void retry() {
    _cancel();
    start();
  }

  void toggleShowInactive() =>
      emit(state.copyWith(showInactive: !state.showInactive));

  /// Members with the same name (to ask for confirmation before adding).
  List<TeamMember> similarMembers(
    String fullName,
    TeamRole role, {
    String? excludingId,
  }) => findSimilarMembers(
    state.members,
    fullName,
    role,
    excludingId: excludingId,
  );

  Future<bool> add(String fullName, TeamRole role) async {
    final result = await _createMember(fullName: fullName, role: role);
    return _report(result, '${role.label} ajouté : ${fullName.trim()}');
  }

  Future<bool> rename(TeamMember member, String fullName) async {
    final result = await _renameMember(member.id, fullName);
    return _report(result, 'Nom modifié : ${fullName.trim()}');
  }

  Future<bool> setActive(TeamMember member, {required bool isActive}) async {
    final result = await _setMemberActive(member.id, isActive: isActive);
    return _report(
      result,
      isActive
          ? '${member.fullName} est de nouveau actif.'
          : '${member.fullName} est désactivé. Ses dossiers restent visibles.',
    );
  }

  bool _report(Result<Object?> result, String successMessage) {
    final notice = switch (result) {
      Success() => UiNotice(successMessage, id: ++_noticeId),
      Err(:final failure) => UiNotice(
        failureMessage(failure),
        id: ++_noticeId,
        isError: true,
      ),
    };
    emit(state.copyWith(notice: notice));
    return result.isSuccess;
  }

  void _cancel() {
    unawaited(_membersSub?.cancel());
    unawaited(_countsSub?.cancel());
  }

  @override
  Future<void> close() async {
    await _membersSub?.cancel();
    await _countsSub?.cancel();
    return super.close();
  }
}
