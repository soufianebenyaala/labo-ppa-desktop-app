import 'package:equatable/equatable.dart';

import '../../../../core/utils/local_date.dart';
import 'arch_prosthesis.dart';
import 'job_draft.dart';
import 'job_status.dart';

/// A dossier. Never deleted; archived through [archivedAt] (Q1).
final class Job extends Equatable {
  const Job({
    required this.id,
    required this.dossierNumber,
    required this.patientReference,
    required this.status,
    required this.receivedDate,
    required this.expectedDeliveryDate,
    required this.createdAt,
    required this.updatedAt,
    this.previousDossierNumber,
    this.practitionerId,
    this.prosthetistId,
    this.upper = ArchProsthesis.none,
    this.lower = ArchProsthesis.none,
    this.needsRework = false,
    this.reworkReason,
    this.archivedAt,
  });

  final String id;
  final String dossierNumber;

  /// Number before a renumbering (prototype `ancienNum`).
  final String? previousDossierNumber;
  final String patientReference;
  final String? practitionerId;
  final String? prosthetistId;
  final ArchProsthesis upper;
  final ArchProsthesis lower;
  final JobStatus status;
  final LocalDate receivedDate;
  final LocalDate expectedDeliveryDate;
  final bool needsRework;
  final String? reworkReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? archivedAt;

  bool get isArchived => archivedAt != null;

  /// The editable fields, to pre-fill the form.
  JobDraft toDraft() => JobDraft(
    dossierNumber: dossierNumber,
    patientReference: patientReference,
    practitionerId: practitionerId,
    prosthetistId: prosthetistId,
    upper: upper,
    lower: lower,
    status: status,
    receivedDate: receivedDate,
    expectedDeliveryDate: expectedDeliveryDate,
    needsRework: needsRework,
    reworkReason: reworkReason,
  );

  @override
  List<Object?> get props => [
    id,
    dossierNumber,
    previousDossierNumber,
    patientReference,
    practitionerId,
    prosthetistId,
    upper,
    lower,
    status,
    receivedDate,
    expectedDeliveryDate,
    needsRework,
    reworkReason,
    createdAt,
    updatedAt,
    archivedAt,
  ];
}
