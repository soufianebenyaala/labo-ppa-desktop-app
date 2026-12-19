import 'package:drift/drift.dart';
import 'package:logger/logger.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_guard.dart';
import '../../../core/errors/failures.dart';
import '../../../core/errors/result.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/id_generator.dart';
import '../domain/entities/team_member.dart';
import '../domain/repositories/team_repository.dart';

/// [TeamRepository] backed by the `team_members` table.
final class TeamRepositoryImpl implements TeamRepository {
  TeamRepositoryImpl(this._db, this._logger, this._clock, this._ids);

  final AppDatabase _db;
  final Logger _logger;
  final Clock _clock;
  final IdGenerator _ids;

  @override
  Stream<List<TeamMember>> watchAll({TeamRole? role, bool? isActive}) =>
      _query(role, isActive).watch().map(_toEntities);

  @override
  Future<Result<List<TeamMember>>> getAll({TeamRole? role, bool? isActive}) =>
      guardDatabase(
        _logger,
        'list team members',
        () async => _toEntities(await _query(role, isActive).get()),
      );

  @override
  Future<Result<TeamMember>> getById(String id) =>
      guardDatabase(_logger, 'get team member', () => _find(id));

  @override
  Stream<Map<String, int>> watchJobCounts() {
    final query = _db.customSelect(
      'SELECT member_id, COUNT(*) AS n FROM ('
      ' SELECT practitioner_id AS member_id FROM jobs'
      ' WHERE practitioner_id IS NOT NULL'
      ' UNION ALL'
      ' SELECT prosthetist_id FROM jobs WHERE prosthetist_id IS NOT NULL'
      ') GROUP BY member_id',
      readsFrom: {_db.jobs},
    );
    return query.watch().map(
      (rows) => {
        for (final row in rows)
          row.read<String>('member_id'): row.read<int>('n'),
      },
    );
  }

  @override
  Future<Result<TeamMember>> create({
    required String fullName,
    required TeamRole role,
  }) => guardDatabase(_logger, 'create team member', () async {
    final now = _clock.now().toUtc();
    final id = _ids.newId();
    await _db
        .into(_db.teamMembers)
        .insert(
          TeamMembersCompanion.insert(
            id: id,
            fullName: fullName,
            role: role,
            createdAt: now,
            updatedAt: now,
          ),
        );
    return _find(id);
  });

  @override
  Future<Result<TeamMember>> rename(String id, String fullName) => _update(
    id,
    'rename team member',
    TeamMembersCompanion(fullName: Value(fullName)),
  );

  @override
  Future<Result<TeamMember>> setActive(String id, {required bool isActive}) =>
      _update(
        id,
        'set team member active',
        TeamMembersCompanion(isActive: Value(isActive)),
      );

  Future<Result<TeamMember>> _update(
    String id,
    String description,
    TeamMembersCompanion changes,
  ) => guardDatabase(_logger, description, () async {
    final count =
        await (_db.update(_db.teamMembers)..where((t) => t.id.equals(id)))
            .write(changes.copyWith(updatedAt: Value(_clock.now().toUtc())));
    if (count == 0) {
      throw NotFoundFailure('Team member $id');
    }
    return _find(id);
  });

  Future<TeamMember> _find(String id) async {
    final row = await (_db.select(
      _db.teamMembers,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw NotFoundFailure('Team member $id');
    }
    return _toEntity(row);
  }

  SimpleSelectStatement<$TeamMembersTable, TeamMemberRow> _query(
    TeamRole? role,
    bool? isActive,
  ) {
    final query = _db.select(_db.teamMembers);
    if (role != null) {
      query.where((t) => t.role.equalsValue(role));
    }
    if (isActive != null) {
      query.where((t) => t.isActive.equals(isActive));
    }
    return query
      ..orderBy([(t) => OrderingTerm.asc(t.fullName.collate(Collate.noCase))]);
  }

  static List<TeamMember> _toEntities(List<TeamMemberRow> rows) =>
      rows.map(_toEntity).toList(growable: false);

  static TeamMember _toEntity(TeamMemberRow row) => TeamMember(
    id: row.id,
    fullName: row.fullName,
    role: row.role,
    isActive: row.isActive,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
