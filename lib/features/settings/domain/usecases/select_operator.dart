import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../../team/domain/repositories/team_repository.dart';
import '../entities/operator.dart';
import '../repositories/settings_repository.dart';

/// Sets the operator recorded in history: "Chef de laboratoire" (`null`)
/// or an active team member (decision Q4).
final class SelectOperator {
  const SelectOperator(this._settings, this._team);

  final SettingsRepository _settings;
  final TeamRepository _team;

  Future<Result<Operator>> call(String? memberId) async {
    if (memberId == null) {
      return _save(Operator.chief);
    }
    final found = await _team.getById(memberId);
    switch (found) {
      case Err(:final failure):
        return Result.failure(failure);
      case Success(value: final member) when !member.isActive:
        return const Result.failure(
          ValidationFailure(
            field: 'operator',
            code: ValidationCode.inactiveReference,
          ),
        );
      case Success(value: final member):
        return _save(Operator(name: member.fullName, memberId: member.id));
    }
  }

  Future<Result<Operator>> _save(Operator operator) async {
    final saved = await _settings.setOperator(operator);
    return switch (saved) {
      Success() => Result.success(operator),
      Err(:final failure) => Result.failure(failure),
    };
  }
}
