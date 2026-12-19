import 'package:equatable/equatable.dart';

import 'team_role.dart';

/// A practitioner or prosthetist. Never deleted, only deactivated, so
/// that historical assignments stay visible.
final class TeamMember extends Equatable {
  const TeamMember({
    required this.id,
    required this.fullName,
    required this.role,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Maximum length of a name.
  static const int maxNameLength = 120;

  final String id;
  final String fullName;
  final TeamRole role;

  /// Inactive members cannot receive new assignments.
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
    id,
    fullName,
    role,
    isActive,
    createdAt,
    updatedAt,
  ];
}
