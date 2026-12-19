import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/di/injection.dart';
import 'package:labo_ppa/app/router/app_destination.dart';
import 'package:labo_ppa/core/utils/local_date.dart';
import 'package:labo_ppa/core/widgets/kpi_card.dart';
import 'package:labo_ppa/features/dashboard/domain/rules/dashboard_calculator.dart';
import 'package:labo_ppa/features/jobs/domain/entities/arch_prosthesis.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_list_item.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_status.dart';
import 'package:labo_ppa/features/jobs/domain/usecases/job_use_cases.dart';
import 'package:labo_ppa/features/team/domain/entities/team_member.dart';
import 'package:labo_ppa/features/team/domain/entities/team_role.dart';

import '../../helpers/job_fixtures.dart';
import '../../helpers/test_app.dart';

final _today = LocalDate(2027, 1, 10);

JobListItem _item(
  String id, {
  JobStatus status = JobStatus.received,
  int dueInDays = 3,
  bool rework = false,
  String? prosthetistId,
  int createdMinute = 0,
  bool archived = false,
}) => JobListItem(
  job: Job(
    id: id,
    dossierNumber: id,
    patientReference: 'P',
    prosthetistId: prosthetistId,
    upper: const ArchProsthesis(typeLabel: 'T'),
    status: status,
    receivedDate: _today,
    expectedDeliveryDate: _today.addDays(dueInDays),
    needsRework: rework,
    createdAt: DateTime.utc(2027, 1, 1, 0, createdMinute),
    updatedAt: DateTime.utc(2027),
    archivedAt: archived ? DateTime.utc(2027) : null,
  ),
);

TeamMember _member(String id, String name) => TeamMember(
  id: id,
  fullName: name,
  role: TeamRole.prosthetist,
  isActive: true,
  createdAt: DateTime.utc(2027),
  updatedAt: DateTime.utc(2027),
);

void main() {
  test('counts, overdue, upcoming window and workload', () {
    final summary = DashboardCalculator.compute(
      [
        _item('a', dueInDays: -1, prosthetistId: 'm1', createdMinute: 1),
        _item(
          'b',
          status: JobStatus.inProgress,
          dueInDays: 0,
          prosthetistId: 'm1',
          createdMinute: 2,
        ),
        _item(
          'c',
          status: JobStatus.completed,
          dueInDays: -5,
          rework: true,
          prosthetistId: 'm2',
          createdMinute: 3,
        ),
        _item('d', dueInDays: 7, createdMinute: 4),
        _item('e', dueInDays: 8, createdMinute: 5),
        _item('z', dueInDays: -9, archived: true),
      ],
      [_member('m1', 'Amine'), _member('m2', 'Karim')],
      _today,
    );
    expect(summary.total, 5);
    expect(summary.received, 3);
    expect(summary.inProgress, 1);
    expect(summary.completed, 1);
    expect(summary.overdue, 1); // a only: c is completed, z archived
    expect(summary.rework, 1);
    // Today and today + 7 included, completed excluded.
    expect(summary.upcoming.map((i) => i.job.id), ['b', 'd']);
    expect(summary.recent.first.job.id, 'e');
    expect(summary.workload.map((w) => (w.name, w.openCount)), [
      ('Amine', 2),
      ('Karim', 0),
    ]);
  });

  testWidgets('KPI counts match the lists they open', (tester) async {
    Future<void> seed() async {
      final create = sl<CreateJob>();
      await create(testDraft(expected: LocalDate(2027, 1, 1)));
      await create(testDraft(number: 'PPA-0002', status: JobStatus.inProgress));
      await create(
        testDraft(
          number: 'PPA-0003',
          status: JobStatus.completed,
          rework: true,
        ),
      );
    }

    await pumpFullApp(
      tester,
      location: AppDestination.dashboard.path,
      seed: seed,
      now: DateTime(2027, 1, 10),
    );

    Finder kpi(String label) => find
        .ancestor(of: find.text(label).first, matching: find.byType(KpiCard))
        .first;
    expect(
      find.descendant(of: kpi('Dossiers actifs'), matching: find.text('3')),
      findsOneWidget,
    );

    for (final (label, count) in [
      ('En retard', 1),
      ('À refaire', 1),
      ('En cours', 1),
    ]) {
      await tester.tap(find.text('Tableau de bord').first);
      await tester.pumpAndSettle();
      await tester.tap(kpi(label));
      await tester.pumpAndSettle();
      expect(find.text('$count dossier(s)'), findsOneWidget, reason: label);
    }
  });
}
