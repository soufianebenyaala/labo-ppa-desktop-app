import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/features/history/domain/entities/history_entry_draft.dart';
import 'package:labo_ppa/features/jobs/domain/entities/arch_prosthesis.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_draft.dart';

/// A valid dossier draft for tests.
JobDraft testDraft({
  String number = 'PPA-0001',
  String patient = 'AB',
  String? practitionerId,
  String? prosthetistId,
  JobStatus status = JobStatus.received,
  LocalDate? received,
  LocalDate? expected,
  bool rework = false,
  String? reason,
  ArchProsthesis upper = const ArchProsthesis(
    typeLabel: 'PPA résine',
    teethCount: 2,
  ),
  ArchProsthesis lower = ArchProsthesis.none,
}) => JobDraft(
  dossierNumber: number,
  patientReference: patient,
  practitionerId: practitionerId,
  prosthetistId: prosthetistId,
  upper: upper,
  lower: lower,
  status: status,
  receivedDate: received ?? LocalDate(2027, 1, 5),
  expectedDeliveryDate: expected ?? LocalDate(2027, 1, 12),
  needsRework: rework,
  reworkReason: reason,
);

const HistoryEntryDraft testCreation = HistoryEntryDraft(
  eventType: HistoryEventType.created,
  message: 'Dossier créé et affecté à –',
);
