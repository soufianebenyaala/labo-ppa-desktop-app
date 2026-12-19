import '../../../../core/errors/result.dart';
import '../entities/team_member.dart';
import '../entities/team_role.dart';

/// Persistence of team members. There is deliberately no delete.
abstract interface class TeamRepository {
  /// Members sorted by name, optionally filtered, then every change.
  Stream<List<TeamMember>> watchAll({TeamRole? role, bool? isActive});

  Future<Result<List<TeamMember>>> getAll({TeamRole? role, bool? isActive});

  Future<Result<TeamMember>> getById(String id);

  /// Number of dossiers (active and archived) assigned to each member.
  Stream<Map<String, int>> watchJobCounts();

  Future<Result<TeamMember>> create({
    required String fullName,
    required TeamRole role,
  });

  Future<Result<TeamMember>> rename(String id, String fullName);

  Future<Result<TeamMember>> setActive(String id, {required bool isActive});
}
