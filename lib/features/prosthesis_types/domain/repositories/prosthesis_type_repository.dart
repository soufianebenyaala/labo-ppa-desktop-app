import '../../../../core/errors/result.dart';
import '../entities/prosthesis_type.dart';

/// Persistence of prosthesis types. There is deliberately no delete.
abstract interface class ProsthesisTypeRepository {
  /// Types in display order, then every change.
  Stream<List<ProsthesisType>> watchAll({bool? isActive});

  Future<Result<List<ProsthesisType>>> getAll({bool? isActive});

  /// Number of dossier arches (upper + lower) using each type id.
  Stream<Map<String, int>> watchUsageCounts();

  /// Fails with a duplicate [ValidationFailure] if a type with the same
  /// normalised label exists.
  Future<Result<ProsthesisType>> create(String label);

  /// Changes the label of the type only: existing dossiers keep theirs.
  Future<Result<ProsthesisType>> rename(String id, String label);

  Future<Result<ProsthesisType>> setActive(String id, {required bool isActive});

  /// Moves a type one position up (-1) or down (+1).
  Future<Result<void>> move(String id, int offset);
}
