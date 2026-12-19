import 'package:equatable/equatable.dart';

import 'job_status.dart';

/// Rework filter of the list (prototype: Tous les travaux / À refaire
/// seulement / Hors refaits).
enum ReworkFilter { all, only, excluded }

/// Which dossiers to show regarding archiving.
enum ArchiveFilter { active, archived, all }

/// Criteria of the dossier list. All criteria combine with AND.
final class JobFilter extends Equatable {
  const JobFilter({
    this.numberQuery = '',
    this.patientQuery = '',
    this.status,
    this.practitionerId,
    this.prosthetistId,
    this.rework = ReworkFilter.all,
    this.overdueOnly = false,
    this.archive = ArchiveFilter.active,
    this.memberId,
  });

  /// Substring of the dossier number, accent- and case-insensitive.
  final String numberQuery;

  /// Substring of the patient reference, accent- and case-insensitive.
  final String patientQuery;
  final JobStatus? status;
  final String? practitionerId;
  final String? prosthetistId;
  final ReworkFilter rework;
  final bool overdueOnly;
  final ArchiveFilter archive;

  /// Dossiers where this member is practitioner **or** prosthetist (from
  /// the team page).
  final String? memberId;

  bool get isDefault => this == const JobFilter();

  JobFilter copyWith({
    String? numberQuery,
    String? patientQuery,
    JobStatus? Function()? status,
    String? Function()? practitionerId,
    String? Function()? prosthetistId,
    ReworkFilter? rework,
    bool? overdueOnly,
    ArchiveFilter? archive,
    String? Function()? memberId,
  }) => JobFilter(
    numberQuery: numberQuery ?? this.numberQuery,
    patientQuery: patientQuery ?? this.patientQuery,
    status: status == null ? this.status : status(),
    practitionerId: practitionerId == null
        ? this.practitionerId
        : practitionerId(),
    prosthetistId: prosthetistId == null ? this.prosthetistId : prosthetistId(),
    rework: rework ?? this.rework,
    overdueOnly: overdueOnly ?? this.overdueOnly,
    archive: archive ?? this.archive,
    memberId: memberId == null ? this.memberId : memberId(),
  );

  @override
  List<Object?> get props => [
    numberQuery,
    patientQuery,
    status,
    practitionerId,
    prosthetistId,
    rework,
    overdueOnly,
    archive,
    memberId,
  ];
}
