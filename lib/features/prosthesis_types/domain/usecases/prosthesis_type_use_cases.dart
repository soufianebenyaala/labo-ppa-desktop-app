import '../../../../core/errors/result.dart';
import '../entities/prosthesis_type.dart';
import '../repositories/prosthesis_type_repository.dart';
import '../rules/prosthesis_type_rules.dart';

final class WatchProsthesisTypes {
  const WatchProsthesisTypes(this._repository);

  final ProsthesisTypeRepository _repository;

  Stream<List<ProsthesisType>> call({bool? isActive}) =>
      _repository.watchAll(isActive: isActive);
}

final class WatchProsthesisTypeUsage {
  const WatchProsthesisTypeUsage(this._repository);

  final ProsthesisTypeRepository _repository;

  Stream<Map<String, int>> call() => _repository.watchUsageCounts();
}

final class CreateProsthesisType {
  const CreateProsthesisType(this._repository);

  final ProsthesisTypeRepository _repository;

  Future<Result<ProsthesisType>> call(String label) async {
    final invalid = validateProsthesisTypeLabel(label);
    if (invalid != null) {
      return Result.failure(invalid);
    }
    return _repository.create(label.trim());
  }
}

final class RenameProsthesisType {
  const RenameProsthesisType(this._repository);

  final ProsthesisTypeRepository _repository;

  Future<Result<ProsthesisType>> call(String id, String label) async {
    final invalid = validateProsthesisTypeLabel(label);
    if (invalid != null) {
      return Result.failure(invalid);
    }
    return _repository.rename(id, label.trim());
  }
}

final class SetProsthesisTypeActive {
  const SetProsthesisTypeActive(this._repository);

  final ProsthesisTypeRepository _repository;

  Future<Result<ProsthesisType>> call(String id, {required bool isActive}) =>
      _repository.setActive(id, isActive: isActive);
}

final class MoveProsthesisType {
  const MoveProsthesisType(this._repository);

  final ProsthesisTypeRepository _repository;

  Future<Result<void>> call(String id, int offset) =>
      _repository.move(id, offset);
}
