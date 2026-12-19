import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/database/database_connection.dart';
import 'package:labo_ppa/core/database/database_location.dart';
import 'package:labo_ppa/core/errors/result.dart';
import 'package:labo_ppa/core/utils/app_logger.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/backup/data/backup_repository_impl.dart';
import 'package:labo_ppa/features/jobs/data/job_repository_impl.dart';
import 'package:labo_ppa/features/jobs/domain/usecases/job_use_cases.dart';
import 'package:labo_ppa/features/prosthesis_types/data/prosthesis_type_repository_impl.dart';
import 'package:labo_ppa/features/settings/data/settings_repository_impl.dart';
import 'package:labo_ppa/features/settings/domain/entities/operator.dart';
import 'package:labo_ppa/features/team/data/team_repository_impl.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart' as p;

import '../helpers/job_fixtures.dart';

/// TEST-02: everything written through the repositories is still there,
/// unchanged, after the database file is closed and opened again — also
/// after a restore.
void main() {
  late Directory temp;
  late DatabaseLocation location;
  final logger = createAppLogger(level: Level.off);
  final clock = FixedClock(DateTime.utc(2027, 1, 5, 9));
  const tables = [
    'team_members',
    'prosthesis_types',
    'jobs',
    'job_history',
    'app_settings',
  ];

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('labo_ppa_persist_');
    location = (DatabaseLocation.resolve(
      AppPaths(supportDirectory: temp),
      forbiddenDirectories: const [],
    ) as Success<DatabaseLocation>).value;
  });
  tearDown(() => temp.delete(recursive: true));

  Future<AppDatabase> open() async =>
      (await openAppDatabase(location, logger: logger)).valueOrNull!;

  Future<Map<String, List<Map<String, Object?>>>> dump(
    AppDatabase db,
  ) async => {
    for (final table in tables)
      table: (await db.customSelect('SELECT * FROM $table ORDER BY 1').get())
          .map((row) => row.data)
          .toList(),
  };

  test('all tables survive a restart, also after a restore', () async {
    var db = await open();
    final team = TeamRepositoryImpl(
      db,
      logger,
      clock,
      SequentialIdGenerator('m'),
    );
    final types = ProsthesisTypeRepositoryImpl(
      db,
      logger,
      clock,
      SequentialIdGenerator('t'),
    );
    final settings = SettingsRepositoryImpl(db, logger, clock);
    final jobs = JobRepositoryImpl(
      db,
      logger,
      clock,
      SequentialIdGenerator('j'),
    );

    final amine = (await team.create(
      fullName: 'Amine',
      role: TeamRole.prosthetist,
    )).valueOrNull!;
    final doctor = (await team.create(
      fullName: 'Dr Benali',
      role: TeamRole.practitioner,
    )).valueOrNull!;
    await types.create('Gouttière');
    await settings.setOperator(
      Operator(name: amine.fullName, memberId: amine.id),
    );
    await settings.setDefaultDeliveryDays(10);
    final created = (await CreateJob(jobs, team, settings)(
      testDraft(prosthetistId: amine.id, practitionerId: doctor.id),
    )).valueOrNull!;
    await CreateJob(jobs, team, settings)(
      testDraft(number: 'PPA-0002', patient: 'CD'),
    );
    await UpdateJob(jobs, team, settings)(
      created.id,
      created.toDraft().copyWith(
        status: JobStatus.inProgress,
        expectedDeliveryDate: LocalDate(2027, 1, 20),
      ),
    );
    await SetJobArchived(jobs, settings)(created.id, archived: true);
    await team.setActive(doctor.id, isActive: false);

    final before = await dump(db);
    expect(before['jobs'], hasLength(2));
    expect(before['job_history']!.length, greaterThanOrEqualTo(5));
    await db.close();

    db = await open();
    expect(await dump(db), before);

    // Restore a prototype backup, then restart again.
    final backups = BackupRepositoryImpl(
      db,
      AppPaths(supportDirectory: temp),
      logger,
      clock,
      SequentialIdGenerator('b'),
    );
    final file = p.join(temp.path, 'old.json');
    await File('test/fixtures/prototype_backup.json').copy(file);
    final preview = (await backups.inspect(file)).valueOrNull!;
    final restored = await backups.restoreReplace(
      preview,
      safetyFolder: temp.path,
    );
    expect(restored.isSuccess, isTrue);
    final afterRestore = await dump(db);
    expect(afterRestore['jobs'], hasLength(preview.data.jobs.length));
    await db.close();

    db = await open();
    expect(await dump(db), afterRestore);
    // History is still append-only after the restart.
    await expectLater(
      db.customStatement('DELETE FROM job_history'),
      throwsA(anything),
    );
    await db.close();
  });
}
