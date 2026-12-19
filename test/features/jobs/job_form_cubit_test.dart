import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/jobs/data/job_repository_impl.dart';
import 'package:labo_ppa/features/jobs/domain/rules/job_draft_validator.dart';
import 'package:labo_ppa/features/jobs/domain/usecases/job_use_cases.dart';
import 'package:labo_ppa/features/jobs/presentation/cubit/job_form_cubit.dart';
import 'package:labo_ppa/features/prosthesis_types/data/prosthesis_type_repository_impl.dart';
import 'package:labo_ppa/features/settings/data/settings_repository_impl.dart';
import 'package:labo_ppa/features/team/data/team_repository_impl.dart';
import 'package:labo_ppa/shared/models/load_status.dart';

import '../../helpers/job_fixtures.dart';
import '../../helpers/test_database.dart';
import '../../helpers/test_logger.dart';

void main() {
  late AppDatabase db;
  late JobRepositoryImpl jobs;
  late TeamRepositoryImpl team;
  late SettingsRepositoryImpl settings;
  final clock = FixedClock(DateTime(2027, 1, 10, 9));

  setUp(() {
    db = createTestDatabase();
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
  });
  tearDown(() => db.close());

  JobFormCubit build({String? jobId}) => JobFormCubit(
    jobs: jobs,
    team: team,
    types: ProsthesisTypeRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator('t'),
    ),
    settings: settings,
    nextNumber: GetNextDossierNumber(jobs),
    createJob: CreateJob(jobs, team, settings),
    updateJob: UpdateJob(jobs, team, settings),
    clock: clock,
    jobId: jobId,
  );

  test('new form uses the configured delivery delay', () async {
    await settings.setDefaultDeliveryDays(10);
    final cubit = build();
    await cubit.load();
    final draft = cubit.state.draft!;
    expect(cubit.state.status, LoadStatus.ready);
    expect(draft.dossierNumber, 'PPA-0001');
    expect(draft.receivedDate, LocalDate(2027, 1, 10));
    expect(draft.expectedDeliveryDate, LocalDate(2027, 1, 20));
    expect(draft.upper.typeLabel, 'PPA résine');
    expect(cubit.state.isDirty, isFalse);
    await cubit.close();
  });

  test('editing keeps an inactive member in the options', () async {
    final karim = (await team.create(
      fullName: 'Karim',
      role: TeamRole.prosthetist,
    )).valueOrNull!;
    final job = (await CreateJob(jobs, team, settings)(
      testDraft(prosthetistId: karim.id),
    )).valueOrNull!;
    await team.setActive(karim.id, isActive: false);

    final cubit = build(jobId: job.id);
    await cubit.load();
    expect(cubit.state.prosthetists.single.label, 'Karim (inactif)');

    final fresh = build();
    await fresh.load();
    expect(fresh.state.prosthetists, isEmpty);
    expect(fresh.state.draft!.prosthetistId, isNull);
    await cubit.close();
    await fresh.close();
  });

  test('a duplicate number is shown on the number field', () async {
    await CreateJob(jobs, team, settings)(testDraft(number: 'PPA-0005'));
    final cubit = build();
    await cubit.load();
    cubit
      ..setNumber('ppa-0005')
      ..setPatient('AB');
    await cubit.save();
    expect(
      cubit.state.errors[JobFields.dossierNumber],
      'Ce numéro de dossier existe déjà.',
    );
    expect(cubit.state.savedJobId, isNull);

    cubit.setNumber('PPA-0006');
    expect(cubit.state.errors, isEmpty);
    await cubit.save();
    expect(cubit.state.savedJobId, isNotNull);
    await cubit.close();
  });
}
