import '../../../../core/errors/result.dart';
import '../../../settings/domain/entities/operator.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../entities/team_member.dart';
import '../entities/team_role.dart';
import '../repositories/team_repository.dart';
import '../rules/team_member_name_rules.dart';

/// Lists team members and follows changes.
final class WatchTeamMembers {
  const WatchTeamMembers(this._repository);

  final TeamRepository _repository;

  Stream<List<TeamMember>> call({TeamRole? role, bool? isActive}) =>
      _repository.watchAll(role: role, isActive: isActive);
}

/// Number of dossiers per member, to warn before deactivation.
final class WatchTeamJobCounts {
  const WatchTeamJobCounts(this._repository);

  final TeamRepository _repository;

  Stream<Map<String, int>> call() => _repository.watchJobCounts();
}

/// Adds a practitioner or prosthetist.
final class CreateTeamMember {
  const CreateTeamMember(this._repository);

  final TeamRepository _repository;

  Future<Result<TeamMember>> call({
    required String fullName,
    required TeamRole role,
  }) async {
    final invalid = validateTeamMemberName(fullName);
    if (invalid != null) {
      return Result.failure(invalid);
    }
    return _repository.create(fullName: fullName.trim(), role: role);
  }
}

/// Renames a member. Existing history keeps the old name (snapshots); the
/// current operator name follows the rename.
final class RenameTeamMember {
  const RenameTeamMember(this._repository, this._settings);

  final TeamRepository _repository;
  final SettingsRepository _settings;

  Future<Result<TeamMember>> call(String id, String fullName) async {
    final invalid = validateTeamMemberName(fullName);
    if (invalid != null) {
      return Result.failure(invalid);
    }
    final renamed = await _repository.rename(id, fullName.trim());
    if (renamed case Success(value: final member)) {
      final settings = await _settings.load();
      if (settings.valueOrNull?.operator.memberId == member.id) {
        final updated = await _settings.setOperator(
          Operator(name: member.fullName, memberId: member.id),
        );
        if (updated case Err(:final failure)) {
          return Result.failure(failure);
        }
      }
    }
    return renamed;
  }
}

/// Activates or deactivates a member. Deactivating the current operator
/// switches the operator back to "Chef de laboratoire" (prototype L400).
final class SetTeamMemberActive {
  const SetTeamMemberActive(this._repository, this._settings);

  final TeamRepository _repository;
  final SettingsRepository _settings;

  Future<Result<TeamMember>> call(String id, {required bool isActive}) async {
    final result = await _repository.setActive(id, isActive: isActive);
    if (!isActive && result.isSuccess) {
      final settings = await _settings.load();
      if (settings.valueOrNull?.operator.memberId == id) {
        final reset = await _settings.setOperator(Operator.chief);
        if (reset case Err(:final failure)) {
          return Result.failure(failure);
        }
      }
    }
    return result;
  }
}
