import '../../../../core/utils/date_formatting.dart';
import '../../../history/domain/entities/history_entry_draft.dart';
import '../../../history/domain/entities/history_event_type.dart';
import '../entities/job.dart';
import '../entities/job_draft.dart';
import '../entities/job_status_labels.dart';
import 'prosthesis_description.dart';

/// Resolves a member id to the name shown in history (`–` when none).
typedef MemberNameResolver = String Function(String? memberId);

/// Builds history entries for dossier changes, with the prototype's French
/// messages (`diff()`, L280–287) plus the fields the prototype did not log
/// (number, patient, reception date, rework reason).
abstract final class JobChangeDetector {
  static const String noValue = '–';

  /// Entry written when a dossier is created (prototype L388).
  static HistoryEntryDraft created(JobDraft draft, MemberNameResolver nameOf) =>
      HistoryEntryDraft(
        eventType: HistoryEventType.created,
        message: 'Dossier créé et affecté à ${nameOf(draft.prosthetistId)}',
        newValue: draft.prosthetistId,
        fieldName: 'prosthetist',
      );

  /// One entry per changed field, or a single "Dossier modifié" entry when
  /// no tracked field changed.
  static List<HistoryEntryDraft> changes(
    Job before,
    JobDraft after,
    MemberNameResolver nameOf,
  ) {
    final entries = <HistoryEntryDraft>[];
    void add(
      HistoryEventType type,
      String field,
      String message,
      String? oldValue,
      String? newValue,
    ) => entries.add(
      HistoryEntryDraft(
        eventType: type,
        fieldName: field,
        message: message,
        oldValue: oldValue,
        newValue: newValue,
      ),
    );

    if (before.dossierNumber != after.dossierNumber) {
      add(
        HistoryEventType.numberChanged,
        'dossierNumber',
        'N° de dossier : ${before.dossierNumber} → ${after.dossierNumber}',
        before.dossierNumber,
        after.dossierNumber,
      );
    }
    if (before.patientReference != after.patientReference) {
      add(
        HistoryEventType.patientChanged,
        'patientReference',
        'Patient : ${before.patientReference} → ${after.patientReference}',
        before.patientReference,
        after.patientReference,
      );
    }
    if (before.status != after.status) {
      add(
        HistoryEventType.statusChanged,
        'status',
        'Statut : ${before.status.label} → ${after.status.label}',
        before.status.code,
        after.status.code,
      );
    }
    if (before.prosthetistId != after.prosthetistId) {
      add(
        HistoryEventType.prosthetistChanged,
        'prosthetist',
        'Prothésiste : ${nameOf(before.prosthetistId)} → '
            '${nameOf(after.prosthetistId)}',
        before.prosthetistId,
        after.prosthetistId,
      );
    }
    if (before.practitionerId != after.practitionerId) {
      add(
        HistoryEventType.practitionerChanged,
        'practitioner',
        'Praticien : ${nameOf(before.practitionerId)} → '
            '${nameOf(after.practitionerId)}',
        before.practitionerId,
        after.practitionerId,
      );
    }
    if (before.needsRework != after.needsRework) {
      if (after.needsRework) {
        add(
          HistoryEventType.reworkFlagged,
          'needsRework',
          'Marqué à refaire : ${after.reworkReason ?? 'sans motif'}',
          'false',
          'true',
        );
      } else {
        add(
          HistoryEventType.reworkCleared,
          'needsRework',
          'Reprise annulée',
          'true',
          'false',
        );
      }
    } else if (after.needsRework && before.reworkReason != after.reworkReason) {
      add(
        HistoryEventType.reworkReasonChanged,
        'reworkReason',
        'Motif de la reprise : ${before.reworkReason ?? 'sans motif'} → '
            '${after.reworkReason ?? 'sans motif'}',
        before.reworkReason,
        after.reworkReason,
      );
    }
    final oldDescription = ProsthesisDescription.describe(
      before.upper,
      before.lower,
    );
    final newDescription = ProsthesisDescription.describe(
      after.upper,
      after.lower,
    );
    if (oldDescription != newDescription) {
      add(
        HistoryEventType.prosthesisChanged,
        'prosthesis',
        'Prothèse : $oldDescription → $newDescription',
        oldDescription,
        newDescription,
      );
    }
    if (before.receivedDate != after.receivedDate) {
      add(
        HistoryEventType.receivedDateChanged,
        'receivedDate',
        'Date de réception : ${formatLocalDate(before.receivedDate)} → '
            '${formatLocalDate(after.receivedDate)}',
        before.receivedDate.toIsoString(),
        after.receivedDate.toIsoString(),
      );
    }
    if (before.expectedDeliveryDate != after.expectedDeliveryDate) {
      add(
        HistoryEventType.deliveryDateChanged,
        'expectedDeliveryDate',
        'Date prévue : ${formatLocalDate(before.expectedDeliveryDate)} → '
            '${formatLocalDate(after.expectedDeliveryDate)}',
        before.expectedDeliveryDate.toIsoString(),
        after.expectedDeliveryDate.toIsoString(),
      );
    }
    if (entries.isEmpty) {
      entries.add(
        const HistoryEntryDraft(
          eventType: HistoryEventType.updated,
          message: 'Dossier modifié',
        ),
      );
    }
    return entries;
  }
}
