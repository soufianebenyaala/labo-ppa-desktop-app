import '../../../../core/utils/coded_enum.dart';

/// Kind of a dossier history entry (docs/ARCHITECTURE.md §3.4).
enum HistoryEventType implements CodedEnum {
  created('created'),
  statusChanged('status_changed'),
  prosthetistChanged('prosthetist_changed'),
  practitionerChanged('practitioner_changed'),
  reworkFlagged('rework_flagged'),
  reworkCleared('rework_cleared'),
  reworkReasonChanged('rework_reason_changed'),
  prosthesisChanged('prosthesis_changed'),
  deliveryDateChanged('delivery_date_changed'),
  receivedDateChanged('received_date_changed'),
  patientChanged('patient_changed'),
  numberChanged('number_changed'),

  /// Saved without any tracked change (prototype "Dossier modifié").
  updated('updated'),
  archived('archived'),
  unarchived('unarchived'),
  imported('imported'),
  importUpdated('import_updated'),
  mergedFromBackup('merged_from_backup'),

  /// Entry imported from the HTML prototype's free-text log.
  legacy('legacy');

  const HistoryEventType(this.code);

  @override
  final String code;
}
