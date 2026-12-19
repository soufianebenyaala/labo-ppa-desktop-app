import 'package:equatable/equatable.dart';

import '../../../../core/utils/local_date.dart';
import '../../../../shared/models/load_status.dart';
import '../../../team/domain/entities/team_member.dart';
import '../../domain/entities/job_filter.dart';
import '../../domain/entities/job_list_item.dart';

/// Sortable columns of the dossier table.
enum JobSortColumn { number, patient, receivedDate, expectedDeliveryDate }

final class JobListState extends Equatable {
  const JobListState({
    required this.today,
    this.status = LoadStatus.loading,
    this.filter = const JobFilter(),
    this.items = const [],
    this.members = const [],
    this.sortColumn = JobSortColumn.receivedDate,
    this.sortAscending = false,
    this.hasAnyJob = true,
    this.errorMessage,
  });

  final LoadStatus status;
  final JobFilter filter;
  final List<JobListItem> items;

  /// All members, inactive included (filters keep old assignments).
  final List<TeamMember> members;
  final JobSortColumn sortColumn;
  final bool sortAscending;
  final LocalDate today;

  /// Whether the database holds any dossier at all (for the empty text).
  final bool hasAnyJob;
  final String? errorMessage;

  JobListState copyWith({
    LoadStatus? status,
    JobFilter? filter,
    List<JobListItem>? items,
    List<TeamMember>? members,
    JobSortColumn? sortColumn,
    bool? sortAscending,
    bool? hasAnyJob,
    String? errorMessage,
  }) => JobListState(
    today: today,
    status: status ?? this.status,
    filter: filter ?? this.filter,
    items: items ?? this.items,
    members: members ?? this.members,
    sortColumn: sortColumn ?? this.sortColumn,
    sortAscending: sortAscending ?? this.sortAscending,
    hasAnyJob: hasAnyJob ?? this.hasAnyJob,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    status,
    filter,
    items,
    members,
    sortColumn,
    sortAscending,
    today,
    hasAnyJob,
    errorMessage,
  ];
}
