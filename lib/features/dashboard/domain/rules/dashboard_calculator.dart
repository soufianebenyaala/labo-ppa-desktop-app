import '../../../../core/utils/local_date.dart';
import '../../../jobs/domain/entities/job_list_item.dart';
import '../../../jobs/domain/entities/job_status.dart';
import '../../../jobs/domain/rules/overdue_rule.dart';
import '../../../team/domain/entities/team_member.dart';
import '../entities/dashboard_summary.dart';

/// Computes the dashboard from the non-archived dossiers (ADR-027), with
/// the same overdue rule as the dossier list.
abstract final class DashboardCalculator {
  static DashboardSummary compute(
    List<JobListItem> activeJobs,
    List<TeamMember> activeProsthetists,
    LocalDate today,
  ) {
    final jobs = [
      for (final item in activeJobs)
        if (!item.job.isArchived) item,
    ];
    int count(bool Function(JobListItem) test) => jobs.where(test).length;
    final horizon = today.addDays(DashboardSummary.upcomingDays);

    final recent = [...jobs]
      ..sort((a, b) => b.job.createdAt.compareTo(a.job.createdAt));
    final upcoming =
        [
          for (final item in jobs)
            if (item.job.status != JobStatus.completed &&
                !item.job.expectedDeliveryDate.isBefore(today) &&
                !item.job.expectedDeliveryDate.isAfter(horizon))
              item,
        ]..sort(
          (a, b) =>
              a.job.expectedDeliveryDate.compareTo(b.job.expectedDeliveryDate),
        );

    final open = <String, int>{};
    for (final item in jobs) {
      final id = item.job.prosthetistId;
      if (id != null && item.job.status != JobStatus.completed) {
        open[id] = (open[id] ?? 0) + 1;
      }
    }
    final workload = [
      for (final member in activeProsthetists)
        ProsthetistWorkload(
          memberId: member.id,
          name: member.fullName,
          openCount: open[member.id] ?? 0,
        ),
    ]..sort((a, b) => b.openCount.compareTo(a.openCount));

    return DashboardSummary(
      total: jobs.length,
      received: count((i) => i.job.status == JobStatus.received),
      inProgress: count((i) => i.job.status == JobStatus.inProgress),
      completed: count((i) => i.job.status == JobStatus.completed),
      overdue: count((i) => OverdueRule.isOverdue(i.job, today)),
      rework: count((i) => i.job.needsRework),
      recent: recent.take(DashboardSummary.recentCount).toList(),
      upcoming: upcoming,
      workload: workload,
    );
  }
}
