import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/backup/data/backup_files.dart';
import 'package:labo_ppa/features/backup/data/backup_repository_impl.dart';
import 'package:labo_ppa/features/backup/domain/usecases/backup_use_cases.dart';
import 'package:labo_ppa/features/history/data/history_repository_impl.dart';
import 'package:labo_ppa/features/import_export/data/import_repository_impl.dart';
import 'package:labo_ppa/features/import_export/data/report_renderer_impl.dart';
import 'package:labo_ppa/features/import_export/domain/entities/import_plan.dart';
import 'package:labo_ppa/features/import_export/domain/usecases/import_use_cases.dart';
import 'package:labo_ppa/features/import_export/domain/usecases/report_use_cases.dart';
import 'package:labo_ppa/features/import_export/presentation/cubit/export_cubit.dart';
import 'package:labo_ppa/features/import_export/presentation/cubit/import_cubit.dart';
import 'package:labo_ppa/features/jobs/data/job_repository_impl.dart';
import 'package:labo_ppa/features/jobs/domain/usecases/job_use_cases.dart';
import 'package:labo_ppa/features/prosthesis_types/data/prosthesis_type_repository_impl.dart';
import 'package:labo_ppa/features/settings/data/settings_repository_impl.dart';
import 'package:labo_ppa/features/team/data/team_repository_impl.dart';
import 'package:path/path.dart' as p;

import '../../helpers/fake_files.dart';
import '../../helpers/job_fixtures.dart';
import '../../helpers/test_database.dart';
import '../../helpers/test_logger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  late AppDatabase db;
  late FakeFileDialogs dialogs;
  late ImportCubit importCubit;
  late ExportCubit exportCubit;
  late FakeDocumentPrinter printer;
  late JobRepositoryImpl jobs;
  late TeamRepositoryImpl team;
  late SettingsRepositoryImpl settings;
  final clock = FixedClock(DateTime.utc(2027, 3, 15, 10));

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('labo_ppa_ie_');
    db = createTestDatabase();
    dialogs = FakeFileDialogs();
    printer = FakeDocumentPrinter();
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
    final types = ProsthesisTypeRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator('t'),
    );
    final backups = BackupRepositoryImpl(
      db,
      AppPaths(supportDirectory: temp),
      silentLogger,
      clock,
      SequentialIdGenerator('b'),
    );
    final folder = BackupFolderResolver(settings, temp.path);
    final imports = ImportRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator('i'),
    );
    final renderer = ReportRendererImpl(rootBundle);
    importCubit = ImportCubit(
      dialogs: dialogs,
      read: ReadImportFile(imports),
      prepare: PrepareImportPlanner(jobs, team, types, settings, clock),
      apply: ApplyImport(
        backups,
        imports,
        settings,
        folder,
        clock,
        BackupFiles.importSafetyName,
      ),
      undo: UndoImport(backups, folder),
      renderer: renderer,
    );
    exportCubit = ExportCubit(
      team: team,
      load: LoadReportData(
        jobs,
        HistoryRepositoryImpl(db, silentLogger),
        clock,
      ),
      renderer: renderer,
      dialogs: dialogs,
      printer: printer,
    );
    await CreateJob(jobs, team, settings)(testDraft());
  });
  tearDown(() async {
    await importCubit.close();
    await exportCubit.close();
    await db.close();
    await temp.delete(recursive: true);
  });

  group('ImportCubit', () {
    test('choose → preview → mode → import → undo', () async {
      final csv = File(p.join(temp.path, 'travaux.csv'))
        ..writeAsStringSync(
          'N°;Patient;Statut;Prothèse supérieure\n'
          'PPA-0001;AB;Terminé;PPA résine\n'
          ';Martin;;Rebasage\n',
        );
      dialogs.fileToPick = csv.path;
      await importCubit.chooseFile();
      expect(importCubit.state.step, ImportStep.preview);
      expect(importCubit.state.fileName, 'travaux.csv');
      expect(importCubit.state.plan!.adds, hasLength(1));
      expect(importCubit.state.plan!.updates, hasLength(1));

      importCubit.setMode(ImportMode.skip);
      expect(importCubit.state.plan!.updates, isEmpty);
      expect(importCubit.state.plan!.skipped, 1);
      importCubit.setMode(ImportMode.update);

      await importCubit.apply();
      expect(importCubit.state.step, ImportStep.done);
      expect(importCubit.state.report!.added, 1);
      expect(await db.select(db.jobs).get(), hasLength(2));

      await importCubit.undo();
      expect(importCubit.state.undone, isTrue);
      expect(await db.select(db.jobs).get(), hasLength(1));
    });

    test('a file without Patient column gives the prototype message', () async {
      final csv = File(p.join(temp.path, 'x.csv'))
        ..writeAsStringSync('N°\n1\n');
      dialogs.fileToPick = csv.path;
      await importCubit.chooseFile();
      expect(importCubit.state.step, ImportStep.choose);
      expect(
        importCubit.state.errorMessage,
        contains('Colonne « Patient » introuvable'),
      );
    });

    test('template is saved where the user chooses', () async {
      dialogs.saveTarget = p.join(temp.path, 'modele.xlsx');
      await importCubit.saveTemplate();
      expect(dialogs.saved.keys.single, endsWith('modele.xlsx'));
      expect(importCubit.state.notice!.message, contains('Modèle enregistré'));
    });
  });

  group('ExportCubit', () {
    test('Excel, PDF and print with the prototype file name', () async {
      await exportCubit.start();
      dialogs.saveTarget = p.join(temp.path, 'out');
      await exportCubit.exportExcel();
      expect(
        exportCubit.state.notice!.message,
        startsWith('Fichier Excel enregistré'),
      );
      await exportCubit.exportPdf();
      expect(exportCubit.state.notice!.message, startsWith('PDF enregistré'));
      await exportCubit.printReport();
      expect(printer.printed.single, 'dossiers labo PPA 2027-03-15');
      expect(exportCubit.state.busy, isFalse);

      dialogs.saveTarget = null; // cancelled: no message
      final before = exportCubit.state.notice;
      await exportCubit.exportExcel();
      expect(exportCubit.state.notice, before);
    });
  });
}
