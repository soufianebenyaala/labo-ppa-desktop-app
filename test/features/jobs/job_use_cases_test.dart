import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/errors/result.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/history/data/history_repository_impl.dart';
import 'package:labo_ppa/features/jobs/data/job_repository_impl.dart';
import 'package:labo_ppa/features/jobs/domain/entities/arch_prosthesis.dart';
import 'package:labo_ppa/features/jobs/domain/rules/job_draft_validator.dart';
import 'package:labo_ppa/features/jobs/domain/usecases/job_use_cases.dart';
import 'package:labo_ppa/features/settings/data/settings_repository_impl.dart';
import 'package:labo_ppa/features/settings/domain/entities/operator.dart';
import 'package:labo_ppa/features/team/data/team_repository_impl.dart';
import 'package:labo_ppa/features/team/domain/entities/team_member.dart';

import '../../helpers/job_fixtures.dart';
import '../../helpers/test_database.dart';
import '../../helpers/test_logger.dart';

void main() {
  late AppDatabase db;
  late JobRepositoryImpl jobs;
  late TeamRepositoryImpl team;
  late SettingsRepositoryImpl settings;
  late HistoryRepositoryImpl history;
  late CreateJob createJob;
  late UpdateJob updateJob;
  late TeamMember amine;
  late TeamMember karim;
  late TeamMember benali;

  setUp(() async {
    db = createTestDatabase();
    final clock = FixedClock(DateTime.utc(2027, 1, 10, 9));
    jobs = JobRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator('j'),
    );
    team = TeamRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator('m'),
    );
    settings = SettingsRepositoryImpl(db, silentLogger, clock);
    history = HistoryRepositoryImpl(db, silentLogger);
    createJob = CreateJob(jobs, team, settings);
    updateJob = UpdateJob(jobs, team, settings);
    amine = (await team.create(
      fullName: 'Amine',
      role: TeamRole.prosthetist,
    )).valueOrNull!;
    karim = (await team.create(
      fullName: 'Karim',
      role: TeamRole.prosthetist,
    )).valueOrNull!;
    benali = (await team.create(
      fullName: 'Dr Benali',
      role: TeamRole.practitioner,
    )).valueOrNull!;
    await settings.setOperator(Operator(name: 'Amine', memberId: amine.id));
  });
  tearDown(() => db.close());

  ValidationFailure validation(Result<Object?> r) =>
      (r as Err).failure as ValidationFailure;

  group('validation', () {
    test('number and patient are required', () async {
      expect(
        validation(await createJob(testDraft(number: '  '))).field,
        JobFields.dossierNumber,
      );
      expect(
        validation(await createJob(testDraft(patient: ''))).field,
        JobFields.patientReference,
      );
    });

    test('at least one prosthesis type', () async {
      final r = await createJob(testDraft(upper: ArchProsthesis.none));
      expect(validation(r).field, JobFields.prosthesis);
    });

    test('teeth between 0 and 16', () async {
      final r = await createJob(
        testDraft(upper: const ArchProsthesis(typeLabel: 'X', teethCount: 17)),
      );
      expect(validation(r).field, JobFields.upperTeeth);
      expect(validation(r).code, ValidationCode.outOfRange);
    });

    test('teeth forced to 0 on an arch without type', () async {
      final r = await createJob(
        testDraft(lower: const ArchProsthesis(teethCount: 5)),
      );
      expect(r.valueOrNull!.lower, ArchProsthesis.none);
    });

    test('duplicate number is refused before writing', () async {
      await createJob(testDraft());
      final r = await createJob(testDraft(number: ' ppa-0001 '));
      expect((r as Err).failure, isA<DuplicateDossierNumberFailure>());
    });

    test('inactive members cannot receive new dossiers', () async {
      await team.setActive(karim.id, isActive: false);
      final r = await createJob(testDraft(prosthetistId: karim.id));
      expect(validation(r).field, JobFields.prosthetist);
      expect(validation(r).code, ValidationCode.inactiveReference);
    });

    test('rework reason is optional', () async {
      final r = await createJob(testDraft(rework: true));
      expect(r.valueOrNull!.needsRework, isTrue);
      expect(r.valueOrNull!.reworkReason, isNull);
    });
  });

  test('creation records the operator and the prosthetist', () async {
    final job = (await createJob(
      testDraft(prosthetistId: amine.id, practitionerId: benali.id),
    )).valueOrNull!;
    final entry = (await history.watchForJob(job.id).first).single;
    expect(entry.message, 'Dossier créé et affecté à Amine');
    expect(entry.actorName, 'Amine');
    expect(entry.actorMemberId, amine.id);
  });

  test('update records one entry per change, in prototype wording', () async {
    final job = (await createJob(testDraft(prosthetistId: amine.id)))
        .valueOrNull!;
    final r = await updateJob(
      job.id,
      testDraft(
        prosthetistId: karim.id,
        status: JobStatus.inProgress,
        rework: true,
        reason: 'Teinte',
      ),
    );
    expect(r.isSuccess, isTrue);
    final messages = (await history.watchForJob(job.id).first)
        .map((e) => e.message)
        .toList();
    expect(
      messages,
      containsAll([
        'Statut : Reçu → En cours',
        'Prothésiste : Amine → Karim',
        'Marqué à refaire : Teinte',
      ]),
    );
    expect(messages, hasLength(4));
  });

  test('saving without change logs "Dossier modifié"', () async {
    final job = (await createJob(testDraft())).valueOrNull!;
    await updateJob(job.id, testDraft());
    expect(
      (await history.watchForJob(job.id).first).first.message,
      'Dossier modifié',
    );
  });

  test('an existing assignment to a deactivated member may stay', () async {
    final job = (await createJob(testDraft(prosthetistId: karim.id)))
        .valueOrNull!;
    await team.setActive(karim.id, isActive: false);
    final kept = await updateJob(
      job.id,
      testDraft(prosthetistId: karim.id, patient: 'CD'),
    );
    expect(kept.isSuccess, isTrue);
    expect(kept.valueOrNull!.prosthetistId, karim.id);
  });

  test('editing keeps its own number (not a duplicate)', () async {
    final job = (await createJob(testDraft())).valueOrNull!;
    final r = await updateJob(
      job.id,
      testDraft(number: 'PPA-0001', patient: 'X'),
    );
    expect(r.isSuccess, isTrue);
  });

  test('archive and unarchive write history; nothing is deleted', () async {
    final job = (await createJob(testDraft())).valueOrNull!;
    final archive = SetJobArchived(jobs, settings);
    expect(
      (await archive(job.id, archived: true)).valueOrNull!.isArchived,
      isTrue,
    );
    expect(
      (await archive(job.id, archived: false)).valueOrNull!.isArchived,
      isFalse,
    );
    expect(await db.select(db.jobs).get(), hasLength(1));
    expect(
      (await history.watchForJob(job.id).first).take(2).map((e) => e.message),
      ['Dossier désarchivé', 'Dossier archivé'],
    );
  });

  test('next number', () async {
    expect((await GetNextDossierNumber(jobs)()).valueOrNull, 'PPA-0001');
    await createJob(testDraft());
    expect((await GetNextDossierNumber(jobs)()).valueOrNull, 'PPA-0002');
  });
}
