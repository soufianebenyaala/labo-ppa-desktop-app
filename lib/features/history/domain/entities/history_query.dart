import 'package:equatable/equatable.dart';

import '../../../../core/utils/local_date.dart';
import 'history_entry.dart';
import 'history_event_type.dart';

/// Filters of the global history page.
final class HistoryQuery extends Equatable {
  const HistoryQuery({
    this.from,
    this.to,
    this.eventType,
    this.dossierNumber = '',
    this.actorName = '',
  });

  /// Inclusive local dates.
  final LocalDate? from;
  final LocalDate? to;
  final HistoryEventType? eventType;

  /// Substring of the dossier number.
  final String dossierNumber;

  /// Substring of the operator name.
  final String actorName;

  HistoryQuery copyWith({
    LocalDate? Function()? from,
    LocalDate? Function()? to,
    HistoryEventType? Function()? eventType,
    String? dossierNumber,
    String? actorName,
  }) => HistoryQuery(
    from: from == null ? this.from : from(),
    to: to == null ? this.to : to(),
    eventType: eventType == null ? this.eventType : eventType(),
    dossierNumber: dossierNumber ?? this.dossierNumber,
    actorName: actorName ?? this.actorName,
  );

  @override
  List<Object?> get props => [from, to, eventType, dossierNumber, actorName];
}

/// One page of history entries, newest first.
final class HistoryPage extends Equatable {
  const HistoryPage({required this.entries, required this.total});

  final List<HistoryEntry> entries;

  /// Entries matching the query, all pages included.
  final int total;

  @override
  List<Object?> get props => [entries, total];
}
