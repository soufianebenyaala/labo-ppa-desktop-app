import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/entities/arch_prosthesis.dart';
import '../domain/entities/job.dart';
import '../domain/entities/job_draft.dart';

/// Conversions between `jobs` rows and domain entities.
abstract final class JobMapper {
  static Job toEntity(JobRow row) => Job(
    id: row.id,
    dossierNumber: row.dossierNumber,
    previousDossierNumber: row.previousDossierNumber,
    patientReference: row.patientReference,
    practitionerId: row.practitionerId,
    prosthetistId: row.prosthetistId,
    upper: ArchProsthesis(
      typeId: row.upperTypeId,
      typeLabel: row.upperTypeLabel,
      teethCount: row.upperTeethCount,
    ),
    lower: ArchProsthesis(
      typeId: row.lowerTypeId,
      typeLabel: row.lowerTypeLabel,
      teethCount: row.lowerTeethCount,
    ),
    status: row.status,
    receivedDate: row.receivedDate,
    expectedDeliveryDate: row.expectedDeliveryDate,
    needsRework: row.needsRework,
    reworkReason: row.reworkReason,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    archivedAt: row.archivedAt,
  );

  /// Editable columns of [draft] (already normalised).
  static JobsCompanion toCompanion(JobDraft draft) => JobsCompanion(
    dossierNumber: Value(draft.dossierNumber),
    patientReference: Value(draft.patientReference),
    practitionerId: Value(draft.practitionerId),
    prosthetistId: Value(draft.prosthetistId),
    upperTypeId: Value(draft.upper.typeId),
    upperTypeLabel: Value(draft.upper.typeLabel),
    upperTeethCount: Value(draft.upper.teethCount),
    lowerTypeId: Value(draft.lower.typeId),
    lowerTypeLabel: Value(draft.lower.typeLabel),
    lowerTeethCount: Value(draft.lower.teethCount),
    status: Value(draft.status),
    receivedDate: Value(draft.receivedDate),
    expectedDeliveryDate: Value(draft.expectedDeliveryDate),
    needsRework: Value(draft.needsRework),
    reworkReason: Value(draft.reworkReason),
  );
}
