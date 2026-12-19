import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/di/injection.dart';
import 'package:labo_ppa/app/router/app_destination.dart';
import 'package:labo_ppa/core/utils/local_date.dart';
import 'package:labo_ppa/core/widgets/kpi_card.dart';
import 'package:labo_ppa/features/jobs/domain/entities/arch_prosthesis.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_list_item.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_status.dart';
import 'package:labo_ppa/features/jobs/domain/usecases/job_use_cases.dart';
import 'package:labo_ppa/features/prosthesis_types/domain/entities/prosthesis_type.dart';
import 'package:labo_ppa/features/statistics/domain/entities/statistics_query.dart';
import 'package:labo_ppa/features/statistics/domain/entities/statistics_report.dart';
import 'package:labo_ppa/features/statistics/domain/rules/statistics_calculator.dart';
import 'package:labo_ppa/features/team/domain/entities/team_member.dart';
import 'package:labo_ppa/features/team/domain/entities/team_role.dart';
import 'package:labo_ppa/features/team/domain/repositories/team_repository.dart';

import '../../helpers/job_fixtures.dart';
import '../../helpers/test_app.dart';

final _today = LocalDate(2027, 3, 15);

TeamMember _member(String id, TeamRole role, {bool active = true}) =>
    TeamMember(
      id: id,
      fullName: id,
      role: role,
      isActive: active,
      createdAt: DateTime.utc(2027),
      updatedAt: DateTime.utc(2027),
    );

JobListItem _job(
  String number, {
  JobStatus status = JobStatus.received,
  String? proth,
  String? prat,
  String? upper,
  String? lower,
  bool rework = false,
  String? reason,
  LocalDate? received,
  int dueInDays = 5,
  bool archived = false,
}) => JobListItem(
  job: Job(
    id: number,
    dossierNumber: number,
    patientReference: 'P',
    prosthetistId: proth,
    practitionerId: prat,
    upper: upper == null
        ? ArchProsthesis.none
        : ArchProsthesis(typeLabel: upper, teethCount: 1),
    lower: lower == null
        ? ArchProsthesis.none
        : ArchProsthesis(typeLabel: lower, teethCount: 1),
    status: status,
    receivedDate: received ?? _today,
    expectedDeliveryDate: _today.addDays(dueInDays),
    needsRework: rework,
    reworkReason: reason,
    createdAt: DateTime.utc(2027),
    updatedAt: DateTime.utc(2027),
    archivedAt: archived ? DateTime.utc(2027) : null,
  ),
);

void main() {
  final members = [
    _member('Amine', TeamRole.prosthetist),
    _member('Karim', TeamRole.prosthetist),
    _member('Old', TeamRole.prosthetist, active: false),
    _member('Unused', TeamRole.prosthetist, active: false),
    _member('Dr B', TeamRole.practitioner),
  ];
  const types = [
    ProsthesisType(id: 't1', label: 'PPA résine', isActive: true, sortOrder: 1),
    ProsthesisType(id: 't2', label: 'Rebasage', isActive: true, sortOrder: 2),
  ];
  final items = [
    _job(
      '1',
      proth: 'Amine',
      prat: 'Dr B',
      upper: 'PPA résine',
      lower: 'PPA résine',
    ),
    _job(
      '2',
      proth: 'Amine',
      status: JobStatus.inProgress,
      upper: 'ppa resine',
      rework: true,
      reason: 'Teinte',
      dueInDays: -1,
    ),
    _job('3', proth: 'Old', status: JobStatus.completed, upper: 'Gouttière'),
    _job('4', proth: 'Karim', rework: true, dueInDays: -3, prat: 'Dr B'),
    _job('5', proth: 'Karim', archived: true, upper: 'Rebasage'),
    _job('6', received: LocalDate(2027, 1, 31)),
  ];

  StatisticsReport compute([StatisticsQuery query = const StatisticsQuery()]) =>
      StatisticsCalculator.compute(
        items: items,
        members: members,
        types: types,
        query: query,
        today: _today,
      );

  group('StatisticsCalculator', () {
    test('KPIs as in the prototype; archived excluded by default', () {
      final r = compute();
      expect(r.total, 5);
      expect(r.received, 3);
      expect(r.inProgress, 1);
      expect(r.completed, 1);
      expect(r.rework, 2);
      expect(r.reworkPercent, 40);
      expect(r.overdue, 2);
      expect(compute(const StatisticsQuery(includeArchived: true)).total, 6);
    });

    test('per member: active always, inactive only with dossiers', () {
      final r = compute();
      expect(r.byProsthetist, const [
        NamedCount('Amine', 2),
        NamedCount('Karim', 1),
        NamedCount('Old', 1, isInactive: true),
      ]);
      expect(r.reworkByProsthetist.first, const NamedCount('Amine', 1));
      expect(r.overdueByProsthetist.take(2), const [
        NamedCount('Amine', 1),
        NamedCount('Karim', 1),
      ]);
      expect(r.byPractitioner, const [NamedCount('Dr B', 2)]);
      expect(r.reworkByPractitioner, const [NamedCount('Dr B', 1)]);
    });

    test('types: upper and lower counted, labels merged, history kept', () {
      final r = compute();
      expect(r.byType, const [
        NamedCount('PPA résine', 3),
        NamedCount('Gouttière', 1),
        NamedCount('Rebasage', 0),
      ]);
      expect(r.matrix.types, ['PPA résine', 'Rebasage', 'Gouttière']);
      expect(r.matrix.prosthetists, ['Amine', 'Karim', 'Old']);
      expect(r.matrix.cells, [
        [3, 0, 0],
        [0, 0, 0],
        [0, 0, 1],
      ]);
    });

    test('status distribution and rework reasons', () {
      final r = compute();
      expect(r.byStatus.map((c) => c.count), [3, 1, 1]);
      expect(r.reworkReasons, hasLength(2));
      expect(r.reworkReasons.first.reason, 'Teinte');
      expect(r.reworkReasons.first.prosthetistName, 'Amine');
    });

    test('range bounds are inclusive on the reception date', () {
      final onlyJan31 = StatisticsQuery(
        period: StatisticsPeriod.custom,
        from: LocalDate(2027, 1, 31),
        to: LocalDate(2027, 1, 31),
      );
      expect(compute(onlyJan31).total, 1);
      final march = StatisticsQuery.preset(StatisticsPeriod.thisMonth, _today);
      expect(march.from, LocalDate(2027, 3, 1));
      expect(march.to, LocalDate(2027, 3, 31));
      expect(compute(march).total, 4);
    });

    test('presets', () {
      final q = StatisticsQuery.preset(StatisticsPeriod.thisQuarter, _today);
      expect((q.from, q.to), (LocalDate(2027, 1, 1), LocalDate(2027, 3, 31)));
      final feb = StatisticsQuery.preset(
        StatisticsPeriod.thisMonth,
        LocalDate(2028, 2, 10),
      );
      expect(feb.to, LocalDate(2028, 2, 29));
      final dec = StatisticsQuery.preset(
        StatisticsPeriod.thisQuarter,
        LocalDate(2027, 12, 1),
      );
      expect(
        (dec.from, dec.to),
        (LocalDate(2027, 10, 1), LocalDate(2027, 12, 31)),
      );
      final y = StatisticsQuery.preset(StatisticsPeriod.thisYear, _today);
      expect((y.from, y.to), (LocalDate(2027, 1, 1), LocalDate(2027, 12, 31)));
    });

    test('empty data', () {
      final r = StatisticsCalculator.compute(
        items: const [],
        members: const [],
        types: const [],
        query: const StatisticsQuery(),
        today: _today,
      );
      expect(r.total, 0);
      expect(r.reworkPercent, 0);
      expect(r.matrix.isEmpty, isTrue);
    });
  });

  testWidgets('statistics page shows live figures and changes period', (
    tester,
  ) async {
    Future<void> seed() async {
      final team = sl<TeamRepository>();
      final amine = (await team.create(
        fullName: 'Amine',
        role: TeamRole.prosthetist,
      )).valueOrNull!;
      final create = sl<CreateJob>();
      await create(testDraft(prosthetistId: amine.id));
      await create(
        testDraft(
          number: 'PPA-0002',
          rework: true,
          reason: 'Teinte',
          received: LocalDate(2026, 12, 1),
          expected: LocalDate(2026, 12, 8),
        ),
      );
    }

    await pumpFullApp(
      tester,
      location: AppDestination.statistics.path,
      seed: seed,
      now: DateTime(2027, 1, 10),
    );
    Finder kpi(String label) => find
        .ancestor(of: find.text(label).first, matching: find.byType(KpiCard))
        .first;
    expect(
      find.descendant(of: kpi('Dossiers au total'), matching: find.text('2')),
      findsOneWidget,
    );
    expect(find.text('50 %'), findsOneWidget);
    expect(find.textContaining('PPA-0002 – Teinte'), findsOneWidget);

    await tester.tap(find.text('Ce mois'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: kpi('Dossiers au total'), matching: find.text('1')),
      findsOneWidget,
    );
    expect(find.text('Aucun travail à refaire.'), findsOneWidget);
  });
}
