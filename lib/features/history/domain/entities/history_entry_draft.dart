import 'package:equatable/equatable.dart';

import 'history_event_type.dart';

/// A history entry about to be written, before it gets an id, a time and
/// an author.
final class HistoryEntryDraft extends Equatable {
  const HistoryEntryDraft({
    required this.eventType,
    required this.message,
    this.fieldName,
    this.oldValue,
    this.newValue,
  });

  final HistoryEventType eventType;

  /// French text as displayed (e.g. "Statut : Reçu → En cours").
  final String message;
  final String? fieldName;

  /// Stored values (codes, ids, ISO dates), for later analysis.
  final String? oldValue;
  final String? newValue;

  @override
  List<Object?> get props => [
    eventType,
    message,
    fieldName,
    oldValue,
    newValue,
  ];
}
