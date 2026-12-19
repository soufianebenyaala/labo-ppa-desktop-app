import 'package:equatable/equatable.dart';

import '../../../jobs/domain/entities/job_list_item.dart';

/// Open dossiers of one active prosthetist.
final class ProsthetistWorkload extends Equatable {
  const ProsthetistWorkload({
    required this.memberId,
    required this.name,
    required this.openCount,
  });

  final String memberId;
  final String name;

  /// Non-archived dossiers that are not completed.
  final int openCount;

  @override
  List<Object?> get props => [memberId, name, openCount];
}

/// Figures of the "Tableau de bord" (non-archived dossiers only).
final class DashboardSummary extends Equatable {
  const DashboardSummary({
    required this.total,
    required this.received,
    required this.inProgress,
    required this.completed,
    required this.overdue,
    required this.rework,
    required this.recent,
    required this.upcoming,
    required this.workload,
  });

  static const int recentCount = 10;
  static const int upcomingDays = 7;

  final int total;
  final int received;
  final int inProgress;
  final int completed;
  final int overdue;
  final int rework;

  /// Most recently created dossiers.
  final List<JobListItem> recent;

  /// Not completed, due from today to today + [upcomingDays].
  final List<JobListItem> upcoming;

  /// Active prosthetists, busiest first.
  final List<ProsthetistWorkload> workload;

  @override
  List<Object?> get props => [
    total,
    received,
    inProgress,
    completed,
    overdue,
    rework,
    recent,
    upcoming,
    workload,
  ];
}
