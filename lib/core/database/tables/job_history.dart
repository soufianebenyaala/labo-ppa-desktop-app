import 'package:drift/drift.dart';

import '../converters/converters.dart';
import 'jobs.dart';
import 'team_members.dart';

/// Append-only history of dossier changes (ADR-009).
///
/// Rows are only inserted, in the same transaction as the change they
/// describe. Triggers that reject UPDATE/DELETE are added in DB-03.
@DataClassName('JobHistoryRow')
@TableIndex(
  name: 'idx_job_history_job_occurred',
  columns: {#jobId, #occurredAt},
)
@TableIndex(name: 'idx_job_history_occurred', columns: {#occurredAt})
@TableIndex(name: 'idx_job_history_event_type', columns: {#eventType})
class JobHistory extends Table {
  /// UUID v4.
  TextColumn get id => text()();

  TextColumn get jobId => text().references(
    Jobs,
    #id,
    onDelete: KeyAction.restrict,
    onUpdate: KeyAction.restrict,
  )();

  DateTimeColumn get occurredAt => dateTime()();

  /// Operator name at the time of the change (snapshot).
  TextColumn get actorName => text()();

  TextColumn get actorMemberId => text().nullable().references(
    TeamMembers,
    #id,
    onDelete: KeyAction.restrict,
    onUpdate: KeyAction.restrict,
  )();

  TextColumn get eventType => text().map(historyEventTypeConverter)();

  TextColumn get fieldName => text().nullable()();

  TextColumn get oldValue => text().nullable()();

  TextColumn get newValue => text().nullable()();

  /// French text as displayed (e.g. "Statut : Reçu → En cours").
  TextColumn get message => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(trim(actor_name)) > 0)',
    'CHECK (length(trim(message)) > 0)',
    'CHECK (event_type IN ('
        "'created', 'status_changed', 'prosthetist_changed', "
        "'practitioner_changed', 'rework_flagged', 'rework_cleared', "
        "'rework_reason_changed', 'prosthesis_changed', "
        "'delivery_date_changed', 'received_date_changed', "
        "'patient_changed', 'number_changed', 'updated', 'archived', "
        "'unarchived', 'imported', 'import_updated', 'merged_from_backup', "
        "'legacy'))",
  ];
}
