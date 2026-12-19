import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/errors/result.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/history/data/history_repository_impl.dart';
import 'package:labo_ppa/features/history/domain/entities/history_entry_draft.dart';
import 'package:labo_ppa/features/history/domain/entities/history_query.dart';
import 'package:labo_ppa/features/jobs/data/job_repository_impl.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_filter.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_list_item.dart';
import 'package:labo_ppa/features/settings/domain/entities/operator.dart';
import 'package:labo_ppa/features/team/data/team_repository_impl.dart';

import '../../helpers/job_fixtures.dart';
import '../../helpers/test_database.dart';
import '../../helpers/test_logger.dart';

void main() {
  late AppDatabase db;
  late JobRepositoryImpl repo;
  late HistoryRepositoryImpl history;
  late TeamRepositoryImpl team;
  final clock = FixedClock(DateTime.utc(2027, 1, 10, 9));
  final today = LocalDate(2027, 1, 10);
  const actor = Operator(name: 'Chef de laboratoire');

  setUp(() {
    db = createTestDatabase();
    repo = JobRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator('j'),
    );
    history = HistoryRepositoryImpl(db, silentLogger);
    team = TeamRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator('m'),
    );
  });
  tearDown(() => db.close());

  Future<String> create(String number, {JobDraftOverrides? o}) async {
    final result = await repo.create(
      testDraft(
        number: number,
        patient: o?.patient ?? 'AB',
        practitionerId: o?.practitionerId,
        prosthetistId: o?.prosthetistId,
        status: o?.status ?? JobStatus.received,
        expected: o?.expected,
        received: o?.received,
        rework: o?.rework ?? false,
      ),
      creation: testCreation,
      actor: actor,
    );
    return result.valueOrNull!.id;
  }

  Future<List<JobListItem>> list(JobFilter filter) =>
      repo.watchJobs(filter, today: today).first;

  test('create stores the dossier and its creation entry together', () async {
    final id = await create('PPA-0001');
    final entries = await history.watchForJob(id).first;
    expect(entries.single.message, testCreation.message);
    expect(entries.single.actorName, 'Chef de laboratoire');
  });

  test('a failing history insert rolls the dossier back', () async {
    final result = await repo.create(
      testDraft(),
      creation: const HistoryEntryDraft(
        eventType: HistoryEventType.created,
        message: '  ', // violates the CHECK on message
      ),
      actor: actor,
    );
    expect(result.isSuccess, isFalse);
    expect(await db.select(db.jobs).get(), isEmpty);
    expect(await db.select(db.jobHistory).get(), isEmpty);
  });

  test('duplicate numbers fail, ignoring case', () async {
    await create('PPA-0001');
    final dup = await repo.create(
      testDraft(number: 'ppa-0001'),
      creation: testCreation,
      actor: actor,
    );
    expect((dup as Err).failure, isA<DuplicateDossierNumberFailure>());
    expect((await repo.dossierNumberExists('ppa-0001')).valueOrNull, isTrue);
    expect(
      (await repo.dossierNumberExists(
        'PPA-0001',
        excludingId: 'j-1',
      )).valueOrNull,
      isFalse,
    );
  });

  test('next number follows the counter and the highest PPA number', () async {
    expect((await repo.nextDossierNumber()).valueOrNull, 'PPA-0001');
    await create('PPA-0001');
    expect((await repo.nextDossierNumber()).valueOrNull, 'PPA-0002');
    // A manual number does not consume the sequence.
    await create('LABO-77');
    expect((await repo.nextDossierNumber()).valueOrNull, 'PPA-0002');
    await create('PPA-0010');
    expect((await repo.nextDossierNumber()).valueOrNull, 'PPA-0011');
    // Renumbering the highest dossier does not make its number reusable.
    final item = (await list(const JobFilter()))
        .firstWhere((i) => i.job.dossierNumber == 'PPA-0010');
    await repo.update(
      item.job.id,
      testDraft(number: 'X-1'),
      changes: const [
        HistoryEntryDraft(eventType: HistoryEventType.updated, message: 'm'),
      ],
      actor: actor,
    );
    expect((await repo.nextDossierNumber()).valueOrNull, 'PPA-0011');
  });

  test('update writes changes and history; unknown id is NotFound', () async {
    final id = await create('PPA-0001');
    final updated = await repo.update(
      id,
      testDraft(patient: 'CD'),
      changes: const [
        HistoryEntryDraft(
          eventType: HistoryEventType.patientChanged,
          message: 'Patient : AB → CD',
        ),
      ],
      actor: actor,
    );
    expect(updated.valueOrNull!.patientReference, 'CD');
    expect(
      (await history.watchForJob(id).first).first.message,
      'Patient : AB → CD',
    );

    final missing = await repo.update(
      'nope',
      testDraft(number: 'Z'),
      changes: const [testCreation],
      actor: actor,
    );
    expect((missing as Err).failure, isA<NotFoundFailure>());
  });

  test(
    'filters combine with AND and search ignores accents and case',
    () async {
      final a = (await team.create(
        fullName: 'Amine',
        role: TeamRole.prosthetist,
      )).valueOrNull!;
      final p = (await team.create(
        fullName: 'Dr Benali',
        role: TeamRole.practitioner,
      )).valueOrNull!;
      await create(
        'PPA-0001',
        o: JobDraftOverrides(
          patient: 'Hélène',
          prosthetistId: a.id,
          practitionerId: p.id,
        ),
      );
      await create(
        'PPA-0002',
        o: JobDraftOverrides(
          patient: 'Zoé',
          prosthetistId: a.id,
          status: JobStatus.completed,
          rework: true,
        ),
      );
      await create(
        'PPA-0003',
        o: JobDraftOverrides(patient: 'Marc', expected: LocalDate(2027, 1, 9)),
      );

      expect(
        (await list(const JobFilter(patientQuery: 'helene')))
            .single
            .job
            .dossierNumber,
        'PPA-0001',
      );
      expect(
        (await list(const JobFilter(numberQuery: '0003')))
            .single
            .job
            .patientReference,
        'Marc',
      );
      expect(await list(JobFilter(prosthetistId: a.id)), hasLength(2));
      expect(
        (await list(
          JobFilter(prosthetistId: a.id, status: JobStatus.completed),
        )).single.job.dossierNumber,
        'PPA-0002',
      );
      expect(
        (await list(const JobFilter(rework: ReworkFilter.only)))
            .single
            .job
            .dossierNumber,
        'PPA-0002',
      );
      expect(
        await list(const JobFilter(rework: ReworkFilter.excluded)),
        hasLength(2),
      );
      expect(
        (await list(const JobFilter(overdueOnly: true)))
            .single
            .job
            .dossierNumber,
        'PPA-0003',
      );
      expect(await list(JobFilter(memberId: p.id)), hasLength(1));

      final first = (await list(const JobFilter(patientQuery: 'helene')))
          .single;
      expect(first.prosthetistName, 'Amine');
      expect(first.practitionerName, 'Dr Benali');
    },
  );

  test('archived dossiers leave the active list and come back', () async {
    final id = await create('PPA-0001');
    await repo.setArchived(
      id,
      archived: true,
      entry: const HistoryEntryDraft(
        eventType: HistoryEventType.archived,
        message: 'Dossier archivé',
      ),
      actor: actor,
    );
    expect(await list(const JobFilter()), isEmpty);
    expect(
      await list(const JobFilter(archive: ArchiveFilter.archived)),
      hasLength(1),
    );
    expect((await repo.getById(id)).valueOrNull!.job.isArchived, isTrue);

    await repo.setArchived(
      id,
      archived: false,
      entry: const HistoryEntryDraft(
        eventType: HistoryEventType.unarchived,
        message: 'Dossier désarchivé',
      ),
      actor: actor,
    );
    expect(await list(const JobFilter()), hasLength(1));
    expect((await history.watchForJob(id).first).map((e) => e.eventType), [
      HistoryEventType.unarchived,
      HistoryEventType.archived,
      HistoryEventType.created,
    ]);
  });

  test('global history pages are newest first and filterable', () async {
    for (var i = 1; i <= 5; i++) {
      await create('PPA-000$i');
    }
    final page = (await history.loadPage(
      const HistoryQuery(),
      offset: 0,
      limit: 2,
    )).valueOrNull!;
    expect(page.total, 5);
    expect(page.entries, hasLength(2));
    expect(page.entries.first.dossierNumber, isNotNull);

    final filtered = (await history.loadPage(
      const HistoryQuery(dossierNumber: '0003'),
      offset: 0,
      limit: 10,
    )).valueOrNull!;
    expect(filtered.total, 1);
    expect(filtered.entries.single.dossierNumber, 'PPA-0003');

    final none = (await history.loadPage(
      HistoryQuery(from: LocalDate(2027, 2, 1)),
      offset: 0,
      limit: 10,
    )).valueOrNull!;
    expect(none.total, 0);
  });
}

class JobDraftOverrides {
  JobDraftOverrides({
    this.patient,
    this.practitionerId,
    this.prosthetistId,
    this.status,
    this.expected,
    this.received,
    this.rework,
  });

  final String? patient;
  final String? practitionerId;
  final String? prosthetistId;
  final JobStatus? status;
  final LocalDate? expected;
  final LocalDate? received;
  final bool? rework;
}
