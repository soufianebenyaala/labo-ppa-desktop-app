import 'package:equatable/equatable.dart';

import 'job.dart';

/// A dossier with the names of its assigned members, for lists and details.
final class JobListItem extends Equatable {
  const JobListItem({
    required this.job,
    this.practitionerName,
    this.prosthetistName,
  });

  final Job job;
  final String? practitionerName;
  final String? prosthetistName;

  @override
  List<Object?> get props => [job, practitionerName, prosthetistName];
}
