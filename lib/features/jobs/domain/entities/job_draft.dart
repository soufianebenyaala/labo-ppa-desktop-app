import 'package:equatable/equatable.dart';

import '../../../../core/utils/local_date.dart';
import 'arch_prosthesis.dart';
import 'job_status.dart';

/// Editable fields of a dossier: what the form produces and what create
/// and update use cases validate.
final class JobDraft extends Equatable {
  const JobDraft({
    required this.dossierNumber,
    required this.patientReference,
    required this.status,
    required this.receivedDate,
    required this.expectedDeliveryDate,
    this.practitionerId,
    this.prosthetistId,
    this.upper = ArchProsthesis.none,
    this.lower = ArchProsthesis.none,
    this.needsRework = false,
    this.reworkReason,
  });

  final String dossierNumber;
  final String patientReference;
  final String? practitionerId;
  final String? prosthetistId;
  final ArchProsthesis upper;
  final ArchProsthesis lower;
  final JobStatus status;
  final LocalDate receivedDate;
  final LocalDate expectedDeliveryDate;
  final bool needsRework;

  /// Optional (Q3).
  final String? reworkReason;

  JobDraft copyWith({
    String? dossierNumber,
    String? patientReference,
    String? Function()? practitionerId,
    String? Function()? prosthetistId,
    ArchProsthesis? upper,
    ArchProsthesis? lower,
    JobStatus? status,
    LocalDate? receivedDate,
    LocalDate? expectedDeliveryDate,
    bool? needsRework,
    String? Function()? reworkReason,
  }) => JobDraft(
    dossierNumber: dossierNumber ?? this.dossierNumber,
    patientReference: patientReference ?? this.patientReference,
    practitionerId: practitionerId == null
        ? this.practitionerId
        : practitionerId(),
    prosthetistId: prosthetistId == null ? this.prosthetistId : prosthetistId(),
    upper: upper ?? this.upper,
    lower: lower ?? this.lower,
    status: status ?? this.status,
    receivedDate: receivedDate ?? this.receivedDate,
    expectedDeliveryDate: expectedDeliveryDate ?? this.expectedDeliveryDate,
    needsRework: needsRework ?? this.needsRework,
    reworkReason: reworkReason == null ? this.reworkReason : reworkReason(),
  );

  /// Trimmed copy with the arch rules applied and blank texts as `null`.
  JobDraft normalized() {
    final reason = reworkReason?.trim();
    return JobDraft(
      dossierNumber: dossierNumber.trim(),
      patientReference: patientReference.trim(),
      practitionerId: practitionerId,
      prosthetistId: prosthetistId,
      upper: upper.normalized(),
      lower: lower.normalized(),
      status: status,
      receivedDate: receivedDate,
      expectedDeliveryDate: expectedDeliveryDate,
      needsRework: needsRework,
      reworkReason: reason == null || reason.isEmpty ? null : reason,
    );
  }

  @override
  List<Object?> get props => [
    dossierNumber,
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
  ];
}
