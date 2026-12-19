import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/backup/data/backup_files.dart';
import 'package:labo_ppa/features/backup/data/backup_repository_impl.dart';
import 'package:labo_ppa/features/backup/domain/usecases/backup_use_cases.dart';
import 'package:labo_ppa/features/import_export/data/import_repository_impl.dart';
import 'package:labo_ppa/features/import_export/domain/entities/import_plan.dart';
import 'package:labo_ppa/features/import_export/domain/rules/header_detector.dart';
import 'package:labo_ppa/features/import_export/domain/rules/import_planner.dart';
import 'package:labo_ppa/features/import_export/domain/usecases/import_use_cases.dart';
import 'package:labo_ppa/features/jobs/data/job_repository_impl.dart';
import 'package:labo_ppa/features/jobs/domain/usecases/job_use_cases.dart';
import 'package:labo_ppa/features/prosthesis_types/data/prosthesis_type_repository_impl.dart';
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
  late JobRepositoryImpl jobs;
  late TeamRepositoryImpl team;
  late SettingsRepositoryImpl settings;
  late ProsthesisTypeRepositoryImpl types;
  late ImportRepositoryImpl imports;
  late BackupRepositoryImpl backups;
  late BackupFolderResolver folder;
  final clock = FixedClock(DateTime.utc(2027, 3, 15, 10));
  final today = LocalDate(2027, 3, 15);

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('labo_ppa_import_');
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
    types = ProsthesisTypeRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator('t'),
    );
    imports = ImportRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator('i'),
    );
    backups = BackupRepositoryImpl(
      db,
      AppPaths(supportDirectory: temp),
      silentLogger,
      clock,
      SequentialIdGenerator('b'),
    );
    folder = BackupFolderResolver(settings, temp.path);
  });
  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });

  Future<ImportPlanner> planner() async => (await PrepareImportPlanner(
    jobs,
    team,
    types,
    settings,
    clock,
  )()).valueOrNull!;

  ImportPlan planFor(
    ImportPlanner pl,
    List<List<String>> rows,
    ImportMode mode,
  ) => pl.plan(HeaderDetector.find([rows])!, mode);

  const header = [
    'N°',
    'Patient',
    'Praticien',
    'Prothésiste',
    'Prothèse supérieure',
    'Dents sup.',
    'Prothèse inférieure',
    'Statut',
    'Reçu le',
    'Livraison prévue',
    'À refaire',
    'Motif de la reprise',
  ];

  Future<void> seed() async {
    final amine = (await team.create(
      fullName: 'Amine',
      role: TeamRole.prosthetist,
    )).valueOrNull!;
    final old = (await team.create(
      fullName: 'Old',
      role: TeamRole.prosthetist,
    )).valueOrNull!;
    await team.setActive(old.id, isActive: false);
    final create = CreateJob(jobs, team, settings);
    await create(
      testDraft(number: 'PPA-0001', patient: 'AB', prosthetistId: amine.id),
    );
    await create(testDraft(number: 'PPA-0002', patient: 'CD'));
  }

  group('ImportPlanner', () {
    test(
      'adds, updates, unchanged, rejects and notes like the prototype',
      () async {
        await seed();
        final plan = planFor(await planner(), [
          header,
          // Unchanged existing dossier.
          [
            'PPA-0001',
            'AB',
            '',
            'amine',
            'PPA résine',
            '2',
            '',
            'Reçu',
            '2027-01-05',
            '',
            '',
            '',
          ],
          // Update: status and rework.
          [
            'ppa 0002',
            '',
            '',
            '',
            '',
            '',
            '',
            'en cours',
            '',
            '',
            'x',
            'Teinte',
          ],
          // Duplicate inside the file.
          ['PPA-0002', 'ZZ', '', '', '', '', '', '', '', '', '', ''],
          // Missing patient on a new row.
          ['A-9', '', '', '', '', '', '', '', '', '', '', ''],
          // New: unknown people and type, bad teeth, unknown status, bad date.
          [
            '',
            'Martin',
            'Dr Kamel',
            'Sami',
            'Gouttière',
            '20',
            'aucune',
            'perdu',
            '31/02/2027',
            '',
            '',
            '',
          ],
          // New with an inactive prosthetist.
          [
            'B-1',
            'Nour',
            '',
            'Old',
            'rebasage',
            '',
            '',
            'Terminé',
            '01/03/2027',
            '10/03/2027',
            'non',
            '',
          ],
          // Empty line.
          ['', '', '', '', '', '', '', '', '', '', '', ''],
        ], ImportMode.update);

        expect(plan.unchanged, 1);
        expect(plan.updates.single.after.status.name, 'inProgress');
        expect(plan.updates.single.after.needsRework, isTrue);
        expect(plan.updates.single.after.reworkReason, 'Teinte');
        expect(plan.rejected, [
          'Ligne 4 : n° PPA-0002 en double dans le fichier',
          'Ligne 5 : patient manquant',
        ]);
        expect(plan.adds, hasLength(2));
        final martin = plan.adds.first.draft;
        expect(martin.dossierNumber, isEmpty);
        expect(martin.upper.typeLabel, 'Gouttière');
        expect(martin.upper.teethCount, 0);
        expect(martin.lower.hasType, isFalse);
        expect(martin.receivedDate, today);
        expect(martin.expectedDeliveryDate, today.addDays(7));
        expect(plan.newPeople.map((x) => (x.name, x.role)), [
          ('Dr Kamel', TeamRole.practitioner),
          ('Sami', TeamRole.prosthetist),
        ]);
        expect(plan.newTypeLabels, ['Gouttière']);
        final nour = plan.adds.last.draft;
        expect(nour.prosthetistId, isNull);
        expect(nour.upper.typeLabel, 'Rebasage');
        expect(nour.expectedDeliveryDate, LocalDate(2027, 3, 10));
        expect(plan.notes, [
          'Ligne 6 : nombre de dents « 20 » ignoré',
          'Ligne 6 : statut « perdu » inconnu, mis à « Reçu »',
          'Ligne 6 : date « 31/02/2027 » illisible, remplacée par une date par défaut',
          'Ligne 7 : Old est inactif, prothésiste non affecté',
        ]);
      },
    );

    test(
      'skip mode leaves existing dossiers; replace archives the others',
      () async {
        await seed();
        final pl = await planner();
        final rows = [
          header,
          ['PPA-0001', 'AB', '', '', '', '', '', 'Terminé', '', '', '', ''],
          ['N-1', 'EF', '', '', 'Rebasage', '', '', '', '', '', '', ''],
        ];
        final skip = planFor(pl, rows, ImportMode.skip);
        expect(
          (skip.skipped, skip.updates.length, skip.adds.length),
          (1, 0, 1),
        );
        final replace = planFor(pl, rows, ImportMode.replace);
        expect(replace.updates, hasLength(1));
        expect(replace.toArchive.map((j) => j.dossierNumber), ['PPA-0002']);
      },
    );
  });

  group('apply and undo', () {
    test('creates people, types, dossiers and history in one go', () async {
      await seed();
      final plan = planFor(await planner(), [
        header,
        ['ppa 0002', '', '', 'Sami', '', '', '', 'en cours', '', '', '', ''],
        [
          '',
          'Martin',
          'Dr Kamel',
          'Sami',
          'Gouttière',
          '3',
          '',
          '',
          '2027-03-01',
          '',
          '',
          '',
        ],
        ['PPA-0009', 'Nour', '', '', 'PPA résine', '1', '', '', '', '', '', ''],
      ], ImportMode.replace);
      final apply = ApplyImport(
        backups,
        imports,
        settings,
        folder,
        clock,
        BackupFiles.importSafetyName,
      );
      final report = (await apply(plan)).valueOrNull!;
      expect((report.added, report.updated, report.archived), (2, 1, 1));
      expect(File(report.safetyCopyPath).existsSync(), isTrue);

      final rows = await db.select(db.jobs).get();
      final byNumber = {for (final r in rows) r.dossierNumber: r};
      // Automatic number above PPA-0009.
      expect(
        byNumber.keys,
        containsAll(['PPA-0001', 'PPA-0002', 'PPA-0009', 'PPA-0010']),
      );
      expect(byNumber['PPA-0001']!.archivedAt, isNotNull);
      final martin = byNumber['PPA-0010']!;
      expect(martin.upperTypeLabel, 'Gouttière');
      expect(martin.upperTypeId, isNotNull);
      expect(martin.prosthetistId, byNumber['PPA-0002']!.prosthetistId);
      final members = await db.select(db.teamMembers).get();
      expect(members.map((m) => m.fullName), containsAll(['Dr Kamel', 'Sami']));
      final history = await db.select(db.jobHistory).get();
      expect(
        history.map((h) => h.message),
        containsAll([
          'Dossier importé depuis Excel',
          'Import Excel – Statut : Reçu → En cours',
          'Import Excel – Prothésiste : – → Sami',
          'Archivé : absent du fichier importé (liste remplacée)',
        ]),
      );
      final next = (await GetNextDossierNumber(jobs)()).valueOrNull;
      expect(next, 'PPA-0011');

      // Undo restores the exact previous state.
      final restored = await UndoImport(backups, folder)(report.safetyCopyPath);
      expect(restored.isSuccess, isTrue);
      final after = await db.select(db.jobs).get();
      expect(
        after.map((r) => r.dossierNumber),
        unorderedEquals(['PPA-0001', 'PPA-0002']),
      );
      expect(after.every((r) => r.archivedAt == null), isTrue);
      expect((await db.select(db.teamMembers).get()), hasLength(2));
    });

    test('a failure in the middle changes nothing', () async {
      await seed();
      final pl = await planner();
      final plan = planFor(pl, [
        header,
        ['N-1', 'EF', '', 'Sami', 'Gouttière', '', '', '', '', '', '', ''],
        ['N-2', 'GH', '', '', '', '', '', '', '', '', '', ''],
      ], ImportMode.update);
      // Another dossier takes N-2 after the preview: the insert fails.
      await CreateJob(jobs, team, settings)(
        testDraft(number: 'N-2', patient: 'X'),
      );
      final before = await db.select(db.jobs).get();
      final membersBefore = await db.select(db.teamMembers).get();
      final typesBefore = await db.select(db.prosthesisTypes).get();

      final result = await imports.apply(
        plan,
        actor: const Operator(name: 'Chef'),
      );
      expect(result.isSuccess, isFalse);
      expect(await db.select(db.jobs).get(), before);
      expect(await db.select(db.teamMembers).get(), membersBefore);
      expect(await db.select(db.prosthesisTypes).get(), typesBefore);
    });

    test('reading files: no Patient column, missing file', () async {
      final csv = File(p.join(temp.path, 'a.csv'))
        ..writeAsStringSync('N°;Statut\n1;Reçu\n');
      expect((await imports.readFile(csv.path)).isSuccess, isFalse);
      expect(
        (await imports.readFile(p.join(temp.path, 'none.csv'))).isSuccess,
        isFalse,
      );
      final ok = File(p.join(temp.path, 'b.csv'))
        ..writeAsStringSync('Patient\nDurand\n');
      expect((await imports.readFile(ok.path)).valueOrNull!.rows, hasLength(2));
    });
  });
}
