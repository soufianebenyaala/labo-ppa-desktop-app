import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/history/data/history_repository_impl.dart';
import 'package:labo_ppa/features/import_export/data/excel_exporter.dart';
import 'package:labo_ppa/features/import_export/data/import_repository_impl.dart';
import 'package:labo_ppa/features/import_export/data/readers/xlsx_reader.dart';
import 'package:labo_ppa/features/import_export/data/report_renderer_impl.dart';
import 'package:labo_ppa/features/import_export/domain/entities/import_plan.dart';
import 'package:labo_ppa/features/import_export/domain/entities/report_data.dart';
import 'package:labo_ppa/features/import_export/domain/rules/header_detector.dart';
import 'package:labo_ppa/features/import_export/domain/rules/report_texts.dart';
import 'package:labo_ppa/features/import_export/domain/usecases/import_use_cases.dart';
import 'package:labo_ppa/features/import_export/domain/usecases/report_use_cases.dart';
import 'package:labo_ppa/features/jobs/data/job_repository_impl.dart';
import 'package:labo_ppa/features/jobs/domain/entities/arch_prosthesis.dart';
import 'package:labo_ppa/features/jobs/domain/usecases/job_use_cases.dart';
import 'package:labo_ppa/features/prosthesis_types/data/prosthesis_type_repository_impl.dart';
import 'package:labo_ppa/features/settings/data/settings_repository_impl.dart';
import 'package:labo_ppa/features/settings/domain/entities/operator.dart';
import 'package:labo_ppa/features/team/data/team_repository_impl.dart';

import '../../helpers/job_fixtures.dart';
import '../../helpers/test_database.dart';
import '../../helpers/test_logger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late JobRepositoryImpl jobs;
  late TeamRepositoryImpl team;
  late SettingsRepositoryImpl settings;
  late LoadReportData load;
  final clock = FixedClock(DateTime.utc(2027, 3, 15, 10));

  setUp(() async {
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
    load = LoadReportData(jobs, HistoryRepositoryImpl(db, silentLogger), clock);
    final doctor = (await team.create(
      fullName: 'Dr Benali',
      role: TeamRole.practitioner,
    )).valueOrNull!;
    final amine = (await team.create(
      fullName: 'Amine',
      role: TeamRole.prosthetist,
    )).valueOrNull!;
    final create = CreateJob(jobs, team, settings);
    await create(
      testDraft(
        patient: 'Élodie Durand',
        practitionerId: doctor.id,
        prosthetistId: amine.id,
        lower: const ArchProsthesis(typeLabel: 'Rebasage', teethCount: 0),
        rework: true,
        reason: 'Teinte à revoir',
        expected: LocalDate(2027, 3, 1),
      ),
    );
    await create(
      testDraft(
        number: 'PPA-0002',
        patient: 'Karim',
        status: JobStatus.completed,
        received: LocalDate(2027, 3, 10),
        expected: LocalDate(2027, 3, 17),
      ),
    );
  });
  tearDown(() => db.close());

  test('report texts and file name follow the prototype', () async {
    final data = (await load(const ExportScope())).valueOrNull!;
    expect(data.items.map((i) => i.job.dossierNumber), [
      'PPA-0002',
      'PPA-0001',
    ]);
    expect(data.history.values.expand((e) => e), hasLength(2));
    expect(
      ReportTexts.subtitle(data),
      'Situation au 15/03/2027 : 2 dossiers – 1 reçu(s), 0 en cours, '
      '1 terminé(s) – 1 en retard, 1 à refaire',
    );
    expect(
      ReportTexts.fileBaseName(
        const ExportScope(practitionerId: 'x', practitionerName: 'Dr B/ü'),
        LocalDate(2027, 3, 15),
      ),
      'dossiers Dr Bü 2027-03-15',
    );
  });

  test('Excel export can be re-imported without losing data', () async {
    final data = (await load(const ExportScope())).valueOrNull!;
    final sheets = XlsxReader.read(ExcelExporter.export(data));
    expect(sheets, hasLength(2)); // Dossiers + Historique
    final dossiers = sheets.first;
    expect(dossiers[0].first, ReportTexts.labTitle);
    final table = HeaderDetector.find(sheets)!;
    expect(table.unknownHeaders, isEmpty);
    expect(table.rows.first.cells.take(2), ['PPA-0002', 'Karim']);
    expect(table.rows.last.cells, contains('2027-03-01'));

    // Re-importing the export into the same data changes nothing.
    final planner = (await PrepareImportPlanner(
      jobs,
      team,
      ProsthesisTypeRepositoryImpl(
        db,
        silentLogger,
        clock,
        SequentialIdGenerator('t'),
      ),
      settings,
      clock,
    )()).valueOrNull!;
    final plan = planner.plan(table, ImportMode.update);
    expect(plan.rejected, isEmpty);
    expect(plan.notes, isEmpty);
    expect((plan.adds.length, plan.updates.length, plan.unchanged), (0, 0, 2));

    // Into an empty database, every value comes back.
    final empty = createTestDatabase();
    addTearDown(empty.close);
    final emptyJobs = JobRepositoryImpl(
      empty,
      silentLogger,
      clock,
      SequentialIdGenerator('e'),
    );
    final emptyTeam = TeamRepositoryImpl(
      empty,
      silentLogger,
      clock,
      SequentialIdGenerator('f'),
    );
    final emptySettings = SettingsRepositoryImpl(empty, silentLogger, clock);
    final fresh = (await PrepareImportPlanner(
      emptyJobs,
      emptyTeam,
      ProsthesisTypeRepositoryImpl(
        empty,
        silentLogger,
        clock,
        SequentialIdGenerator('g'),
      ),
      emptySettings,
      clock,
    )()).valueOrNull!.plan(table, ImportMode.update);
    await ImportRepositoryImpl(
      empty,
      silentLogger,
      clock,
      SequentialIdGenerator('h'),
    ).apply(fresh, actor: const Operator(name: 'Chef'));
    String key(JobRow r) => [
      r.dossierNumber,
      r.patientReference,
      r.upperTypeLabel,
      r.upperTeethCount,
      r.lowerTypeLabel,
      r.status.name,
      r.receivedDate,
      r.expectedDeliveryDate,
      r.needsRework,
      r.reworkReason,
    ].join('|');
    final original = (await db.select(db.jobs).get()).map(key).toSet();
    final copy = (await empty.select(empty.jobs).get()).map(key).toSet();
    expect(copy, original);
    final names = (await empty.select(empty.teamMembers).get()).map(
      (m) => m.fullName,
    );
    expect(names, unorderedEquals(['Dr Benali', 'Amine']));
  });

  test('single-practitioner export drops the column and the history', () async {
    final doctor = (await team.getAll(role: TeamRole.practitioner))
        .valueOrNull!
        .single;
    final data = (await load(
      ExportScope(practitionerId: doctor.id, practitionerName: doctor.fullName),
    )).valueOrNull!;
    expect(data.items, hasLength(1));
    final sheets = XlsxReader.read(ExcelExporter.export(data));
    expect(sheets, hasLength(1));
    expect(sheets.first[3], isNot(contains('Praticien')));
  });

  test('template has the import columns from row 4', () {
    final sheets = XlsxReader.read(ExcelExporter.template());
    final table = HeaderDetector.find(sheets)!;
    expect(table.columns, hasLength(ExcelExporter.columns.length));
    expect(table.rows, isEmpty);
  });

  test('PDF builds offline with the bundled font and accents', () async {
    final data = (await load(const ExportScope())).valueOrNull!;
    final bytes = await ReportRendererImpl(rootBundle).pdf(data);
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(bytes.length, greaterThan(2000));
    // Write it once for a manual look when debugging.
    if (Platform.environment['LABO_PPA_KEEP_PDF'] == '1') {
      File('${Directory.systemTemp.path}/labo_ppa_report.pdf')
          .writeAsBytesSync(bytes);
    }
  });
}
