import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/constants/app_constants.dart';
import 'package:labo_ppa/core/constants/settings_keys.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/errors/result.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/backup/data/backup_codec.dart';
import 'package:labo_ppa/features/backup/data/backup_files.dart';
import 'package:labo_ppa/features/backup/data/backup_repository_impl.dart';
import 'package:labo_ppa/features/backup/data/backup_store.dart';
import 'package:labo_ppa/features/backup/domain/entities/backup_data.dart';
import 'package:labo_ppa/features/backup/domain/entities/backup_preview.dart';
import 'package:labo_ppa/features/jobs/data/job_repository_impl.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_filter.dart';
import 'package:labo_ppa/features/jobs/domain/usecases/job_use_cases.dart';
import 'package:labo_ppa/features/settings/data/settings_repository_impl.dart';
import 'package:labo_ppa/features/settings/domain/entities/operator.dart';
import 'package:labo_ppa/features/team/data/team_repository_impl.dart';
import 'package:path/path.dart' as p;

import '../../helpers/job_fixtures.dart';
import '../../helpers/test_database.dart';
import '../../helpers/test_logger.dart';

void main() {
  late Directory temp;
  late AppDatabase db;
  late BackupRepositoryImpl backups;
  late JobRepositoryImpl jobs;
  late TeamRepositoryImpl team;
  late SettingsRepositoryImpl settings;
  late CreateJob createJob;
  final clock = FixedClock(DateTime.utc(2027, 1, 5, 17, 2));
  const actor = Operator(name: 'Chef de laboratoire');

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('labo_ppa_backup_');
    db = createTestDatabase();
    final ids = SequentialIdGenerator('b');
    backups = BackupRepositoryImpl(
      db,
      AppPaths(supportDirectory: temp),
      silentLogger,
      clock,
      ids,
    );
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
    createJob = CreateJob(jobs, team, settings);
  });
  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });

  Future<void> seedSomeData() async {
    final amine = (await team.create(
      fullName: 'Amine',
      role: TeamRole.prosthetist,
    )).valueOrNull!;
    await createJob(testDraft(prosthetistId: amine.id));
    await createJob(testDraft(number: 'PPA-0002', patient: 'CD'));
  }

  Future<String> backupFile(String name) async => (await backups.createBackup(
    folder: temp.path,
    fileName: name,
  )).valueOrNull!;

  group('codec', () {
    test('round trip and deterministic output', () async {
      await seedSomeData();
      final a = await File(await backupFile('a.json')).readAsString();
      final b = await File(await backupFile('b.json')).readAsString();
      expect(a, b);

      final preview = (await backups.inspect(p.join(temp.path, 'a.json')))
          .valueOrNull!;
      expect(preview.format, BackupFormat.v1);
      expect(preview.data.jobs, hasLength(2));
      expect(preview.data.historyCount, 2);
      expect(preview.appVersion, AppConstants.appVersion);
      expect(preview.mergePlan.skippedJobs, 2); // same data: nothing new
    });

    test('tampered, truncated and future files are refused', () async {
      await seedSomeData();
      final path = await backupFile('a.json');
      final json =
          jsonDecode(await File(path).readAsString()) as Map<String, Object?>;

      final tampered = Map.of(json);
      final firstJob =
          ((tampered['data']! as Map)['jobs']! as List).first as Map;
      firstJob['patient_reference'] = 'ZZ';
      await File(path).writeAsString(jsonEncode(tampered));
      final r1 = await backups.inspect(path);
      expect((r1 as Err).failure, isA<BackupFormatFailure>());

      await File(path).writeAsString('{"format": "labo-ppa-backup", "formatV');
      expect(
        ((await backups.inspect(path)) as Err).failure,
        isA<BackupFormatFailure>(),
      );

      final future = Map.of(json)..['formatVersion'] = 99;
      await File(path).writeAsString(jsonEncode(future));
      expect(
        ((await backups.inspect(path)) as Err).failure,
        isA<UnsupportedBackupVersionFailure>(),
      );

      expect(
        ((await backups.inspect(
          p.join(temp.path, 'missing.json'),
        )) as Err).failure,
        isA<FileAccessFailure>(),
      );
    });

    test('unknown references are refused with a precise reason', () {
      final meta = BackupMeta(
        formatVersion: 1,
        schemaVersion: 1,
        appVersion: '1.0.0',
        createdAt: DateTime.utc(2027),
      );
      BackupJob job({String? prosthetistId, String? typeId, String n = 'A'}) =>
          BackupJob(
            id: 'job-$n',
            dossierNumber: n,
            patientReference: 'P',
            status: JobStatus.received,
            receivedDate: LocalDate(2027, 1, 1),
            expectedDeliveryDate: LocalDate(2027, 1, 8),
            createdAt: DateTime.utc(2027),
            updatedAt: DateTime.utc(2027),
            prosthetistId: prosthetistId,
            upperTypeId: typeId,
            upperTypeLabel: typeId == null ? null : 'X',
            upperTeethCount: typeId == null ? 0 : 1,
          );
      Object? reasonFor(List<BackupJob> jobs) {
        final json = jsonDecode(
          BackupCodec.encode(
            BackupData(
              members: const [],
              types: const [],
              jobs: jobs,
              settings: const {},
            ),
            meta,
          ),
        ) as Map<String, Object?>;
        try {
          BackupCodec.decode(json);
          return null;
        } on BackupFormatFailure catch (f) {
          return f.reason;
        }
      }

      expect(reasonFor([job()]), isNull);
      expect(
        reasonFor([job(prosthetistId: 'ghost')]),
        contains('personne absente'),
      );
      expect(reasonFor([job(typeId: 'ghost')]), contains('type de prothèse'));
      expect(reasonFor([job(), job(n: 'a')]), contains('apparaît deux fois'));
    });
  });

  group('legacy prototype file', () {
    test('every dossier, person and log line is accounted for', () async {
      final path = p.join(temp.path, 'old.json');
      await File('test/fixtures/prototype_backup.json').copy(path);
      final preview = (await backups.inspect(path)).valueOrNull!;
      expect(preview.format, BackupFormat.legacyPrototype);
      final data = preview.data;

      // resp removed, empty name dropped, unknown role → prosthetist.
      expect(data.members.map((m) => (m.fullName, m.role)), [
        ('Amine', TeamRole.prosthetist),
        ('Dr Benali', TeamRole.practitioner),
        ('Karim', TeamRole.prosthetist),
      ]);
      expect(data.jobs, hasLength(3));
      final j1 = data.jobs[0];
      expect(j1.status, JobStatus.inProgress); // Essayage
      expect(j1.lowerTeethCount, 0); // no lower type
      expect(j1.history.first.actorName, 'Chef de laboratoire');
      expect(j1.history.first.message, 'Dossier créé et affecté à Amine');
      expect(
        j1.history.where((h) => h.eventType == HistoryEventType.legacy),
        hasLength(2),
      );

      final j2 = data.jobs[1];
      expect(j2.dossierNumber, isNot('PPA-0001')); // duplicate renumbered
      expect(j2.previousDossierNumber, 'PPA-0001');
      expect(j2.status, JobStatus.completed); // Livré
      expect(j2.upperTypeLabel, 'Valplast / flexible'); // old single type
      expect(j2.practitionerId, isNull); // unknown member
      expect(j2.expectedDeliveryDate, LocalDate(2026, 11, 29));

      final j3 = data.jobs[2];
      expect(j3.dossierNumber, startsWith('PPA-'));
      expect(j3.status, JobStatus.received);
      expect(j3.upperTeethCount, 2);
      expect(j3.receivedDate, LocalDate(2027, 1, 5)); // invalid → today

      // Type used by a dossier but missing from the list: inactive.
      final valplast = data.types.firstWhere(
        (t) => t.label == 'Valplast / flexible',
      );
      expect(valplast.isActive, isFalse);
      expect(data.settings[SettingsKeys.currentOperatorName], 'Amine');
      expect(preview.legacyNotes, hasLength(3));
    });

    test('restored into the database with a summary that matches', () async {
      final path = p.join(temp.path, 'old.json');
      await File('test/fixtures/prototype_backup.json').copy(path);
      final preview = (await backups.inspect(path)).valueOrNull!;
      final report = (await backups.restoreReplace(
        preview,
        safetyFolder: temp.path,
      )).valueOrNull!;
      expect(report.jobCount, 3);
      expect(await db.select(db.jobs).get(), hasLength(3));
      expect(await db.select(db.teamMembers).get(), hasLength(3));
      // 3 legacy log lines + 1 "imported" entry per dossier.
      expect(await db.select(db.jobHistory).get(), hasLength(6));
      expect((await settings.load()).valueOrNull!.operator.name, 'Amine');
      expect((await jobs.nextDossierNumber()).valueOrNull, isNot('PPA-0001'));
    });
  });

  group('replace', () {
    test('safety copies are written, then data is replaced', () async {
      await seedSomeData();
      final path = await backupFile('a.json');
      final preview = (await backups.inspect(path)).valueOrNull!;
      await createJob(testDraft(number: 'PPA-0003', patient: 'EF'));

      final report = (await backups.restoreReplace(
        preview,
        safetyFolder: temp.path,
      )).valueOrNull!;
      expect(File(report.safetyCopyPath).existsSync(), isTrue);
      expect(
        p.basename(report.safetyCopyPath),
        startsWith('labo-ppa-avant-restauration-'),
      );
      expect(File(report.databaseCopyPath!).existsSync(), isTrue);
      final numbers =
          (await jobs
                  .watchJobs(const JobFilter(), today: LocalDate(2027, 1, 5))
                  .first)
              .map((i) => i.job.dossierNumber);
      expect(numbers, unorderedEquals(['PPA-0001', 'PPA-0002']));

      // History is append-only again after the restore.
      await expectLater(
        db.customStatement('DELETE FROM job_history'),
        throwsA(anything),
      );
    });

    test(
      'a failure in the middle leaves the original data untouched',
      () async {
        await seedSomeData();
        final path = await backupFile('a.json');
        final valid = (await backups.inspect(path)).valueOrNull!;
        final first = valid.data.jobs.first;
        // Passes the file checks but violates a database CHECK (teeth <= 16),
        // so the insert fails after the old rows were already deleted.
        final broken = BackupJob(
          id: first.id,
          dossierNumber: first.dossierNumber,
          patientReference: first.patientReference,
          status: first.status,
          receivedDate: first.receivedDate,
          expectedDeliveryDate: first.expectedDeliveryDate,
          createdAt: first.createdAt,
          updatedAt: first.updatedAt,
          upperTypeLabel: 'PPA résine',
          upperTeethCount: 40,
        );
        final preview = BackupPreview(
          path: path,
          format: BackupFormat.v1,
          data: BackupData(
            members: valid.data.members,
            types: valid.data.types,
            jobs: [broken, ...valid.data.jobs.skip(1)],
            settings: valid.data.settings,
          ),
          mergePlan: valid.mergePlan,
        );
        await createJob(testDraft(number: 'PPA-0009', patient: 'GH'));
        final before = await db.select(db.jobs).get();
        final historyBefore = await db.select(db.jobHistory).get();

        final result = await backups.restoreReplace(
          preview,
          safetyFolder: temp.path,
        );
        expect(result.isSuccess, isFalse);
        expect(await db.select(db.jobs).get(), before);
        expect(await db.select(db.jobHistory).get(), historyBefore);
        // The append-only triggers are still in place.
        await expectLater(
          db.customStatement('DELETE FROM job_history'),
          throwsA(anything),
        );
      },
    );
  });

  group('merge', () {
    test(
      'adds new data, skips existing dossiers and renumbers collisions',
      () async {
        await seedSomeData();
        final path = await backupFile('a.json');

        // Another lab database: same Amine, one identical dossier, one with a
        // colliding number, one new person.
        await db.close();
        db = createTestDatabase();
        backups = BackupRepositoryImpl(
          db,
          AppPaths(supportDirectory: temp),
          silentLogger,
          clock,
          SequentialIdGenerator('c'),
        );
        jobs = JobRepositoryImpl(
          db,
          silentLogger,
          clock,
          SequentialIdGenerator('k'),
        );
        team = TeamRepositoryImpl(
          db,
          silentLogger,
          clock,
          SequentialIdGenerator('n'),
        );
        settings = SettingsRepositoryImpl(db, silentLogger, clock);
        createJob = CreateJob(jobs, team, settings);
        await team.create(fullName: 'amine', role: TeamRole.prosthetist);
        await createJob(
          testDraft(number: 'PPA-0001'),
        ); // same number + patient AB
        await createJob(
          testDraft(number: 'PPA-0002', patient: 'XY'),
        ); // collision

        final preview = (await backups.inspect(path)).valueOrNull!;
        final plan = preview.mergePlan;
        expect(plan.skippedJobs, 1);
        expect(plan.jobs.single.renumber, isTrue);
        expect(plan.newMembers, isEmpty); // Amine matched ignoring case
        expect(plan.summary, contains('1 dossier nouveau'));

        final report = (await backups.restoreMerge(
          preview,
          safetyFolder: temp.path,
          actor: actor,
        )).valueOrNull!;
        expect(report.jobCount, plan.jobs.length);
        final rows = await db.select(db.jobs).get();
        expect(rows, hasLength(3));
        final added = rows.firstWhere((j) => j.patientReference == 'CD');
        expect(added.dossierNumber, 'PPA-0003');
        expect(added.previousDossierNumber, 'PPA-0002');
        final history = await (db.select(
          db.jobHistory,
        )..where((h) => h.jobId.equals(added.id))).get();
        expect(
          history.map((h) => h.message),
          contains(
            'Ajouté depuis une ancienne sauvegarde (ancien n° PPA-0002)',
          ),
        );
      },
    );
  });

  group('daily copies', () {
    test('one copy per day, old copies pruned, other files kept', () async {
      final folder = Directory(p.join(temp.path, 'copies'))..createSync();
      for (final day in ['2026-12-01', '2027-01-01']) {
        File(p.join(folder.path, 'labo-ppa-copie-$day.json'))
            .writeAsStringSync('{}');
      }
      File(p.join(folder.path, 'sauvegarde-labo-ppa-2026-01-01-1000.json'))
          .writeAsStringSync('{}');

      final path = (await backups.writeDailyCopy(
        folder: folder.path,
        today: LocalDate(2027, 1, 5),
        keepDays: 30,
      )).valueOrNull!;
      expect(p.basename(path), 'labo-ppa-copie-2027-01-05.json');
      final names = folder.listSync().map((e) => p.basename(e.path)).toSet();
      expect(names, {
        'labo-ppa-copie-2027-01-01.json',
        'labo-ppa-copie-2027-01-05.json',
        'sauvegarde-labo-ppa-2026-01-01-1000.json',
      });
    });

    test('a folder that cannot be written gives FileAccessFailure', () async {
      final blocker = File(p.join(temp.path, 'not-a-folder'))
        ..writeAsStringSync('x');
      final result = await backups.writeDailyCopy(
        folder: p.join(blocker.path, 'sub'),
        today: LocalDate(2027, 1, 5),
        keepDays: 30,
      );
      expect((result as Err).failure, isA<FileAccessFailure>());
    });

    test('file names follow the prototype', () {
      final t = DateTime(2027, 1, 5, 7, 3);
      expect(
        BackupFiles.manualName(t),
        'sauvegarde-labo-ppa-2027-01-05-0703.json',
      );
      expect(
        BackupFiles.safetyName(merge: true, local: t),
        'labo-ppa-avant-ajout-2027-01-05-0703.json',
      );
    });
  });

  test('BackupStore.readAll is a full snapshot', () async {
    await seedSomeData();
    final data = await BackupStore(
      db,
      SequentialIdGenerator(),
      clock,
    ).readAll();
    expect(data.members, hasLength(1));
    expect(data.types, hasLength(6));
    expect(data.jobs, hasLength(2));
    expect(data.settings, contains(SettingsKeys.nextDossierSequence));
  });
}
