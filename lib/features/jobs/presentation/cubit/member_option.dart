import 'package:equatable/equatable.dart';

import '../../../team/domain/entities/team_member.dart';

/// A choice in a member drop-down.
final class MemberOption extends Equatable {
  const MemberOption({
    required this.id,
    required this.name,
    required this.isActive,
  });

  factory MemberOption.of(TeamMember member) => MemberOption(
    id: member.id,
    name: member.fullName,
    isActive: member.isActive,
  );

  final String id;
  final String name;
  final bool isActive;

  /// Label with "(inactif)" for a deactivated member kept on a dossier.
  String get label => isActive ? name : '$name (inactif)';

  @override
  List<Object?> get props => [id, name, isActive];
}

/// Active members of a role, plus [currentId] if it is inactive, so that
/// editing never silently drops an existing assignment.
List<MemberOption> assignableMembers(
  Iterable<TeamMember> members, {
  String? currentId,
}) => [
  for (final m in members)
    if (m.isActive || m.id == currentId) MemberOption.of(m),
];
