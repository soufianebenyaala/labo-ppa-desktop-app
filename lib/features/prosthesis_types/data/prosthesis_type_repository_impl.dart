import 'package:drift/drift.dart';
import 'package:logger/logger.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_guard.dart';
import '../../../core/errors/failures.dart';
import '../../../core/errors/result.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/text_normalizer.dart';
import '../domain/entities/prosthesis_type.dart';
import '../domain/repositories/prosthesis_type_repository.dart';

/// [ProsthesisTypeRepository] backed by the `prosthesis_types` table.
final class ProsthesisTypeRepositoryImpl implements ProsthesisTypeRepository {
  ProsthesisTypeRepositoryImpl(this._db, this._logger, this._clock, this._ids);

  final AppDatabase _db;
  final Logger _logger;
  final Clock _clock;
  final IdGenerator _ids;

  static const _duplicate = ValidationFailure(
    field: 'label',
    code: ValidationCode.duplicate,
  );

  @override
  Stream<List<ProsthesisType>> watchAll({bool? isActive}) =>
      _query(isActive).watch().map(_toEntities);

  @override
  Future<Result<List<ProsthesisType>>> getAll({bool? isActive}) =>
      guardDatabase(
        _logger,
        'list prosthesis types',
        () async => _toEntities(await _query(isActive).get()),
      );

  @override
  Stream<Map<String, int>> watchUsageCounts() => _db
      .customSelect(
        'SELECT type_id, COUNT(*) AS n FROM ('
        ' SELECT upper_type_id AS type_id FROM jobs'
        ' WHERE upper_type_id IS NOT NULL'
        ' UNION ALL'
        ' SELECT lower_type_id FROM jobs WHERE lower_type_id IS NOT NULL'
        ') GROUP BY type_id',
        readsFrom: {_db.jobs},
      )
      .watch()
      .map(
        (rows) => {
          for (final r in rows) r.read<String>('type_id'): r.read<int>('n'),
        },
      );

  @override
  Future<Result<ProsthesisType>> create(String label) =>
      guardDatabase(_logger, 'create prosthesis type', () async {
        final normalized = TextNormalizer.normalize(label);
        await _ensureUnique(normalized);
        final now = _clock.now().toUtc();
        final maxOrder = _db.prosthesisTypes.sortOrder.max();
        final row = await (_db.selectOnly(
          _db.prosthesisTypes,
        )..addColumns([maxOrder])).getSingle();
        final id = _ids.newId();
        await _db
            .into(_db.prosthesisTypes)
            .insert(
              ProsthesisTypesCompanion.insert(
                id: id,
                label: label,
                normalizedLabel: normalized,
                sortOrder: Value((row.read(maxOrder) ?? -1) + 1),
                createdAt: now,
                updatedAt: now,
              ),
            );
        return _find(id);
      });

  @override
  Future<Result<ProsthesisType>> rename(String id, String label) =>
      guardDatabase(_logger, 'rename prosthesis type', () async {
        final normalized = TextNormalizer.normalize(label);
        await _ensureUnique(normalized, excludingId: id);
        await _write(
          id,
          ProsthesisTypesCompanion(
            label: Value(label),
            normalizedLabel: Value(normalized),
          ),
        );
        return _find(id);
      });

  @override
  Future<Result<ProsthesisType>> setActive(
    String id, {
    required bool isActive,
  }) => guardDatabase(_logger, 'set prosthesis type active', () async {
    await _write(id, ProsthesisTypesCompanion(isActive: Value(isActive)));
    return _find(id);
  });

  @override
  Future<Result<void>> move(String id, int offset) =>
      guardDatabase(_logger, 'move prosthesis type', () async {
        await _db.transaction(() async {
          final types = await _query(null).get();
          final index = types.indexWhere((t) => t.id == id);
          if (index < 0) {
            throw NotFoundFailure('Prosthesis type $id');
          }
          final target = index + offset;
          if (target < 0 || target >= types.length) {
            return;
          }
          final reordered = [...types]
            ..removeAt(index)
            ..insert(target, types[index]);
          for (final (order, type) in reordered.indexed) {
            if (type.sortOrder != order) {
              await _write(
                type.id,
                ProsthesisTypesCompanion(sortOrder: Value(order)),
              );
            }
          }
        });
      });

  Future<void> _ensureUnique(String normalized, {String? excludingId}) async {
    final query = _db.select(_db.prosthesisTypes)
      ..where((t) => t.normalizedLabel.equals(normalized));
    if (excludingId != null) {
      query.where((t) => t.id.equals(excludingId).not());
    }
    if (await query.getSingleOrNull() != null) {
      throw _duplicate;
    }
  }

  Future<void> _write(String id, ProsthesisTypesCompanion changes) async {
    final count =
        await (_db.update(_db.prosthesisTypes)..where((t) => t.id.equals(id)))
            .write(changes.copyWith(updatedAt: Value(_clock.now().toUtc())));
    if (count == 0) {
      throw NotFoundFailure('Prosthesis type $id');
    }
  }

  Future<ProsthesisType> _find(String id) async {
    final row = await (_db.select(
      _db.prosthesisTypes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw NotFoundFailure('Prosthesis type $id');
    }
    return _toEntity(row);
  }

  SimpleSelectStatement<$ProsthesisTypesTable, ProsthesisTypeRow> _query(
    bool? isActive,
  ) {
    final query = _db.select(_db.prosthesisTypes);
    if (isActive != null) {
      query.where((t) => t.isActive.equals(isActive));
    }
    return query..orderBy([
      (t) => OrderingTerm.asc(t.sortOrder),
      (t) => OrderingTerm.asc(t.label),
    ]);
  }

  static List<ProsthesisType> _toEntities(List<ProsthesisTypeRow> rows) =>
      rows.map(_toEntity).toList(growable: false);

  static ProsthesisType _toEntity(ProsthesisTypeRow row) => ProsthesisType(
    id: row.id,
    label: row.label,
    isActive: row.isActive,
    sortOrder: row.sortOrder,
  );
}
