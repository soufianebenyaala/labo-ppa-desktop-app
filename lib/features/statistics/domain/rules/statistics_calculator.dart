import '../../../../core/utils/local_date.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../../../jobs/domain/entities/job.dart';
import '../../../jobs/domain/entities/job_list_item.dart';
import '../../../jobs/domain/entities/job_status.dart';
import '../../../jobs/domain/entities/job_status_labels.dart';
import '../../../jobs/domain/rules/overdue_rule.dart';
import '../../../prosthesis_types/domain/entities/prosthesis_type.dart';
import '../../../team/domain/entities/team_member.dart';
import '../../../team/domain/entities/team_role.dart';
import '../entities/statistics_query.dart';
import '../entities/statistics_report.dart';

/// Port of the prototype's `statsView` (L327–354), with two changes from
/// the plan: a reception-date range (STAT-03) and inactive members kept
/// (P12: the prototype silently dropped removed members). Active members
/// are always listed; inactive ones only when they have dossiers.
abstract final class StatisticsCalculator {
  static StatisticsReport compute({
    required List<JobListItem> items,
    required List<TeamMember> members,
    required List<ProsthesisType> types,
    required StatisticsQuery query,
    required LocalDate today,
  }) {
    final jobs = [
      for (final item in items)
        if ((query.includeArchived || !item.job.isArchived) &&
            query.contains(item.job.receivedDate))
          item,
    ];
    final names = {for (final m in members) m.id: m.fullName};
    int count(bool Function(Job) test) => jobs.where((i) => test(i.job)).length;
    bool overdue(Job j) => OverdueRule.isOverdue(j, today);

    List<NamedCount> perMember(
      TeamRole role,
      String? Function(Job) memberOf, [
      bool Function(Job)? test,
    ]) {
      final result = <NamedCount>[];
      for (final m in members.where((m) => m.role == role)) {
        final n = jobs
            .where(
              (i) => memberOf(i.job) == m.id && (test?.call(i.job) ?? true),
            )
            .length;
        final assigned = jobs.any((i) => memberOf(i.job) == m.id);
        if (m.isActive || assigned) {
          result.add(NamedCount(m.fullName, n, isInactive: !m.isActive));
        }
      }
      return _sorted(result);
    }

    String? proth(Job j) => j.prosthetistId;
    String? prat(Job j) => j.practitionerId;

    // Types: the list's labels plus any historical label used by a
    // dossier, merged without accents/case (prototype `TY`).
    final typeLabels = <String>[];
    final seen = <String>{};
    void addType(String? label) {
      if (label == null || label.trim().isEmpty) {
        return;
      }
      if (seen.add(TextNormalizer.normalize(label))) {
        typeLabels.add(label.trim());
      }
    }

    for (final t in types) {
      addType(t.label);
    }
    for (final i in jobs) {
      addType(i.job.upper.typeLabel);
      addType(i.job.lower.typeLabel);
    }
    int typeUses(Job j, String label) {
      final key = TextNormalizer.normalize(label);
      bool same(String? l) => l != null && TextNormalizer.normalize(l) == key;
      return (same(j.upper.typeLabel) ? 1 : 0) +
          (same(j.lower.typeLabel) ? 1 : 0);
    }

    final byType = _sorted([
      for (final t in typeLabels)
        NamedCount(t, jobs.fold(0, (s, i) => s + typeUses(i.job, t))),
    ]);
    final matrixMembers = [
      for (final m in members.where((m) => m.role == TeamRole.prosthetist))
        if (m.isActive || jobs.any((i) => i.job.prosthetistId == m.id)) m,
    ];
    final matrix = TypeMatrix(
      types: typeLabels,
      prosthetists: [for (final m in matrixMembers) m.fullName],
      cells: [
        for (final m in matrixMembers)
          [
            for (final t in typeLabels)
              jobs
                  .where((i) => i.job.prosthetistId == m.id)
                  .fold(0, (s, i) => s + typeUses(i.job, t)),
          ],
      ],
    );

    return StatisticsReport(
      total: jobs.length,
      received: count((j) => j.status == JobStatus.received),
      inProgress: count((j) => j.status == JobStatus.inProgress),
      completed: count((j) => j.status == JobStatus.completed),
      rework: count((j) => j.needsRework),
      overdue: count(overdue),
      byProsthetist: perMember(TeamRole.prosthetist, proth),
      inProgressByProsthetist: perMember(
        TeamRole.prosthetist,
        proth,
        (j) => j.status == JobStatus.inProgress,
      ),
      completedByProsthetist: perMember(
        TeamRole.prosthetist,
        proth,
        (j) => j.status == JobStatus.completed,
      ),
      reworkByProsthetist: perMember(
        TeamRole.prosthetist,
        proth,
        (j) => j.needsRework,
      ),
      overdueByProsthetist: perMember(TeamRole.prosthetist, proth, overdue),
      byType: byType,
      matrix: matrix,
      byPractitioner: perMember(TeamRole.practitioner, prat),
      reworkByPractitioner: perMember(
        TeamRole.practitioner,
        prat,
        (j) => j.needsRework,
      ),
      overdueByPractitioner: perMember(TeamRole.practitioner, prat, overdue),
      byStatus: [
        for (final s in JobStatus.values)
          NamedCount(s.label, count((j) => j.status == s)),
      ],
      reworkReasons: [
        for (final i in jobs)
          if (i.job.needsRework)
            ReworkReasonLine(
              dossierNumber: i.job.dossierNumber,
              reason: i.job.reworkReason,
              prosthetistName: i.prosthetistName ?? names[i.job.prosthetistId],
              practitionerName:
                  i.practitionerName ?? names[i.job.practitionerId],
            ),
      ],
    );
  }

  /// Highest first; equal counts keep their order (stable, like the
  /// prototype's `sort`).
  static List<NamedCount> _sorted(List<NamedCount> list) {
    final indexed = list.indexed.toList()
      ..sort((a, b) {
        final byCount = b.$2.count.compareTo(a.$2.count);
        return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
      });
    return [for (final (_, c) in indexed) c];
  }
}
