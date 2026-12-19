import 'package:equatable/equatable.dart';

import '../../../../shared/models/load_status.dart';
import '../../../../shared/models/ui_notice.dart';
import '../../domain/entities/team_member.dart';
import '../../domain/entities/team_role.dart';

final class TeamState extends Equatable {
  const TeamState({
    this.status = LoadStatus.loading,
    this.members = const [],
    this.jobCounts = const {},
    this.showInactive = false,
    this.errorMessage,
    this.notice,
  });

  final LoadStatus status;

  /// All members, active and inactive, sorted by name.
  final List<TeamMember> members;

  /// Dossiers per member id.
  final Map<String, int> jobCounts;
  final bool showInactive;
  final String? errorMessage;
  final UiNotice? notice;

  /// Members of [role] to display, according to [showInactive].
  List<TeamMember> visible(TeamRole role) => [
    for (final m in members)
      if (m.role == role && (showInactive || m.isActive)) m,
  ];

  int inactiveCount(TeamRole role) =>
      members.where((m) => m.role == role && !m.isActive).length;

  int jobCount(String memberId) => jobCounts[memberId] ?? 0;

  TeamState copyWith({
    LoadStatus? status,
    List<TeamMember>? members,
    Map<String, int>? jobCounts,
    bool? showInactive,
    String? errorMessage,
    UiNotice? notice,
  }) => TeamState(
    status: status ?? this.status,
    members: members ?? this.members,
    jobCounts: jobCounts ?? this.jobCounts,
    showInactive: showInactive ?? this.showInactive,
    errorMessage: errorMessage ?? this.errorMessage,
    notice: notice ?? this.notice,
  );

  @override
  List<Object?> get props => [
    status,
    members,
    jobCounts,
    showInactive,
    errorMessage,
    notice,
  ];
}
