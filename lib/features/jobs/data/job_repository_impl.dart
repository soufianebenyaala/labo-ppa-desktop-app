import 'package:drift/drift.dart';
import 'package:logger/logger.dart';

import '../../../core/constants/settings_keys.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/converters/converters.dart';
import '../../../core/database/database_guard.dart';
import '../../../core/errors/failures.dart';
import '../../../core/errors/result.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/text_normalizer.dart';
import '../../history/data/history_writer.dart';
import '../../history/domain/entities/history_entry_draft.dart';
import '../../settings/domain/entities/operator.dart';
import '../domain/entities/job.dart';
import '../domain/entities/job_draft.dart';
import '../domain/entities/job_filter.dart';
import '../domain/entities/job_list_item.dart';
import '../domain/repositories/job_repository.dart';
import '../domain/rules/dossier_number_policy.dart';
import 'job_mapper.dart';

/// [JobRepository] backed by the `jobs` and `job_history` tables.
final class JobRepositoryImpl implements JobRepository {
  JobRepositoryImpl(this._db, this._logger, this._clock, this._ids)
    : _history = HistoryWriter(_db, _ids);

  final AppDatabase _db;
  final Logger _logger;
  final Clock _clock;
  final IdGenerator _ids;
  final HistoryWriter _history;

  late final $TeamMembersTable _practitioner = _db.teamMembers.createAlias(
    'practitioner',
  );
  late final $TeamMembersTable _prosthetist = _db.teamMembers.createAlias(
    'prosthetist',
  );

  @override
  Stream<List<JobListItem>> watchJobs(
    JobFilter filter, {
    required LocalDate today,
  }) {
    final query = _joined()
      ..orderBy([
        OrderingTerm.desc(_db.jobs.receivedDate),
        OrderingTerm.desc(_db.jobs.createdAt),
      ]);
    final jobs = _db.jobs;
    switch (filter.archive) {
      case ArchiveFilter.active:
        query.where(jobs.archivedAt.isNull());
      case ArchiveFilter.archived:
        query.where(jobs.archivedAt.isNotNull());
      case ArchiveFilter.all:
        break;
    }
    if (filter.status case final status?) {
      query.where(jobs.status.equalsValue(status));
    }
    if (filter.practitionerId case final id?) {
      query.where(jobs.practitionerId.equals(id));
    }
    if (filter.prosthetistId case final id?) {
      query.where(jobs.prosthetistId.equals(id));
    }
    if (filter.memberId case final id?) {
      query.where(
        jobs.practitionerId.equals(id) | jobs.prosthetistId.equals(id),
      );
    }
    switch (filter.rework) {
      case ReworkFilter.only:
        query.where(jobs.needsRework.equals(true));
      case ReworkFilter.excluded:
        query.where(jobs.needsRework.equals(false));
      case ReworkFilter.all:
        break;
    }
    if (filter.overdueOnly) {
      // Same rule as OverdueRule: ISO dates compare as text.
      query.where(
        jobs.archivedAt.isNull() &
            jobs.status.equalsValue(JobStatus.completed).not() &
            jobs.expectedDeliveryDate.isSmallerThanValue(
              const LocalDateConverter().toSql(today),
            ),
      );
    }
    final number = TextNormalizer.normalize(filter.numberQuery);
    final patient = TextNormalizer.normalize(filter.patientQuery);
    // Accent-insensitive search is done here: SQLite has no accent folding.
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          if (_contains(row.readTable(jobs).dossierNumber, number) &&
              _contains(row.readTable(jobs).patientReference, patient))
            _toItem(row),
      ],
    );
  }

  @override
  Stream<JobListItem?> watchById(String id) {
    final query = _joined()..where(_db.jobs.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toItem(row),
    );
  }

  @override
  Future<Result<JobListItem>> getById(String id) =>
      guardDatabase(_logger, 'get dossier', () async {
        final row = await (_joined()..where(_db.jobs.id.equals(id)))
            .getSingleOrNull();
        if (row == null) {
          throw NotFoundFailure('Dossier $id');
        }
        return _toItem(row);
      });

  @override
  Future<Result<String>> nextDossierNumber() => guardDatabase(
    _logger,
    'next dossier number',
    () async => DossierNumberPolicy.format(await _nextSequence()),
  );

  @override
  Future<Result<bool>> dossierNumberExists(
    String number, {
    String? excludingId,
  }) => guardDatabase(_logger, 'check dossier number', () async {
    final query = _db.select(_db.jobs)
      ..where((j) => j.dossierNumber.equals(number.trim()));
    if (excludingId != null) {
      query.where((j) => j.id.equals(excludingId).not());
    }
    return (await query.get()).isNotEmpty;
  });

  @override
  Future<Result<Job>> create(
    JobDraft draft, {
    required HistoryEntryDraft creation,
    required Operator actor,
  }) => _write('create dossier', draft.dossierNumber, () async {
    final now = _clock.now().toUtc();
    final id = _ids.newId();
    await _db
        .into(_db.jobs)
        .insert(
          JobMapper.toCompanion(draft).copyWith(
            id: Value(id),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    await _history.insert(id, [creation], actor: actor, at: now);
    await _advanceCounter();
    return _find(id);
  });

  @override
  Future<Result<Job>> update(
    String id,
    JobDraft draft, {
    required List<HistoryEntryDraft> changes,
    required Operator actor,
  }) => _write('update dossier', draft.dossierNumber, () async {
    final now = _clock.now().toUtc();
    final count = await (_db.update(_db.jobs)..where((j) => j.id.equals(id)))
        .write(JobMapper.toCompanion(draft).copyWith(updatedAt: Value(now)));
    if (count == 0) {
      throw NotFoundFailure('Dossier $id');
    }
    await _history.insert(id, changes, actor: actor, at: now);
    await _advanceCounter();
    return _find(id);
  });

  @override
  Future<Result<Job>> setArchived(
    String id, {
    required bool archived,
    required HistoryEntryDraft entry,
    required Operator actor,
  }) => guardDatabase(
    _logger,
    archived ? 'archive dossier' : 'unarchive dossier',
    () => _db.transaction(() async {
      final now = _clock.now().toUtc();
      final count = await (_db.update(_db.jobs)..where((j) => j.id.equals(id)))
          .write(
            JobsCompanion(
              archivedAt: Value(archived ? now : null),
              updatedAt: Value(now),
            ),
          );
      if (count == 0) {
        throw NotFoundFailure('Dossier $id');
      }
      await _history.insert(id, [entry], actor: actor, at: now);
      return _find(id);
    }),
  );

  /// Runs [body] in a transaction; a UNIQUE violation on the number becomes
  /// [DuplicateDossierNumberFailure].
  Future<Result<Job>> _write(
    String description,
    String dossierNumber,
    Future<Job> Function() body,
  ) => guardDatabase(_logger, description, () async {
    try {
      return await _db.transaction(body);
    } on Object catch (e) {
      if (isUniqueConstraintError(e) &&
          e.toString().contains('jobs.dossier_number')) {
        throw DuplicateDossierNumberFailure(dossierNumber, cause: e);
      }
      rethrow;
    }
  });

  Future<int> _nextSequence() async {
    final counter =
        await (_db.select(_db.appSettings)
              ..where((s) => s.key.equals(SettingsKeys.nextDossierSequence)))
            .getSingleOrNull();
    final numbers =
        await (_db.selectOnly(_db.jobs)
              ..addColumns([_db.jobs.dossierNumber])
              ..where(_db.jobs.dossierNumber.like('PPA-%')))
            .map((row) => row.read(_db.jobs.dossierNumber)!)
            .get();
    return DossierNumberPolicy.nextSequence(
      int.tryParse(counter?.value ?? '') ?? 1,
      numbers,
    );
  }

  /// Keeps the stored counter at "highest used number + 1", so a number is
  /// never proposed twice (the counter only moves when a number is used).
  Future<void> _advanceCounter() async {
    final next = await _nextSequence();
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: SettingsKeys.nextDossierSequence,
            value: '$next',
            updatedAt: _clock.now().toUtc(),
          ),
        );
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joined() =>
      _db.select(_db.jobs).join([
        leftOuterJoin(
          _practitioner,
          _practitioner.id.equalsExp(_db.jobs.practitionerId),
        ),
        leftOuterJoin(
          _prosthetist,
          _prosthetist.id.equalsExp(_db.jobs.prosthetistId),
        ),
      ]);

  JobListItem _toItem(TypedResult row) => JobListItem(
    job: JobMapper.toEntity(row.readTable(_db.jobs)),
    practitionerName: row.readTableOrNull(_practitioner)?.fullName,
    prosthetistName: row.readTableOrNull(_prosthetist)?.fullName,
  );

  Future<Job> _find(String id) async {
    final row = await (_db.select(
      _db.jobs,
    )..where((j) => j.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw NotFoundFailure('Dossier $id');
    }
    return JobMapper.toEntity(row);
  }

  static bool _contains(String value, String normalizedQuery) =>
      normalizedQuery.isEmpty ||
      TextNormalizer.normalize(value).contains(normalizedQuery);
}
