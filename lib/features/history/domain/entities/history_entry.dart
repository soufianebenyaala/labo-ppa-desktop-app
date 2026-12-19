import 'package:equatable/equatable.dart';

import 'history_event_type.dart';

/// A recorded dossier event. Never modified nor deleted (ADR-009).
final class HistoryEntry extends Equatable {
  const HistoryEntry({
    required this.id,
    required this.jobId,
    required this.occurredAt,
    required this.actorName,
    required this.eventType,
    required this.message,
    this.actorMemberId,
    this.fieldName,
    this.oldValue,
    this.newValue,
    this.dossierNumber,
  });

  final String id;
  final String jobId;

  /// UTC.
  final DateTime occurredAt;

  /// Operator name at the time (snapshot).
  final String actorName;
  final String? actorMemberId;
  final HistoryEventType eventType;
  final String message;
  final String? fieldName;
  final String? oldValue;
  final String? newValue;

  /// Current number of the dossier (global history only).
  final String? dossierNumber;

  @override
  List<Object?> get props => [
    id,
    jobId,
    occurredAt,
    actorName,
    actorMemberId,
    eventType,
    message,
    fieldName,
    oldValue,
    newValue,
    dossierNumber,
  ];
}
