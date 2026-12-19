import '../domain/entities/history_event_type.dart';

/// French names of history event types (filter of the Historique page).
extension HistoryEventTypeLabels on HistoryEventType {
  String get label => switch (this) {
    HistoryEventType.created => 'Création',
    HistoryEventType.statusChanged => 'Changement de statut',
    HistoryEventType.prosthetistChanged => 'Réaffectation (prothésiste)',
    HistoryEventType.practitionerChanged => 'Changement de praticien',
    HistoryEventType.reworkFlagged => 'Marqué à refaire',
    HistoryEventType.reworkCleared => 'Reprise annulée',
    HistoryEventType.reworkReasonChanged => 'Motif de reprise modifié',
    HistoryEventType.prosthesisChanged => 'Prothèse modifiée',
    HistoryEventType.deliveryDateChanged => 'Date prévue modifiée',
    HistoryEventType.receivedDateChanged => 'Date de réception modifiée',
    HistoryEventType.patientChanged => 'Patient modifié',
    HistoryEventType.numberChanged => 'Numéro modifié',
    HistoryEventType.updated => 'Dossier modifié',
    HistoryEventType.archived => 'Archivage',
    HistoryEventType.unarchived => 'Désarchivage',
    HistoryEventType.imported => 'Import',
    HistoryEventType.importUpdated => 'Mise à jour par import',
    HistoryEventType.mergedFromBackup => 'Ajout depuis une sauvegarde',
    HistoryEventType.legacy => 'Ancien historique',
  };
}
