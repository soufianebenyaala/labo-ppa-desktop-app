import 'package:drift/drift.dart';

import '../converters/converters.dart';
import 'prosthesis_types.dart';
import 'team_members.dart';

/// Dossiers ("jobs"). Never deleted: archived through [archivedAt].
///
/// Each arch (upper = maxillaire, lower = mandibulaire) has an optional
/// prosthesis type and a tooth count (ADR-007). The type label is a
/// historical snapshot (ADR-006).
@DataClassName('JobRow')
@TableIndex(name: 'idx_jobs_status', columns: {#status})
@TableIndex(name: 'idx_jobs_practitioner', columns: {#practitionerId})
@TableIndex(name: 'idx_jobs_prosthetist', columns: {#prosthetistId})
@TableIndex(name: 'idx_jobs_received_date', columns: {#receivedDate})
@TableIndex(
  name: 'idx_jobs_expected_delivery_date',
  columns: {#expectedDeliveryDate},
)
@TableIndex(name: 'idx_jobs_archived_at', columns: {#archivedAt})
@TableIndex(name: 'idx_jobs_needs_rework', columns: {#needsRework})
class Jobs extends Table {
  /// UUID v4.
  TextColumn get id => text()();

  /// Unique, case-insensitive ("PPA-0001" and "ppa-0001" are the same).
  TextColumn get dossierNumber => text().collate(Collate.noCase).unique()();

  /// Previous number of a renumbered dossier (prototype `ancienNum`).
  TextColumn get previousDossierNumber => text().nullable()();

  /// Patient initials or file number.
  TextColumn get patientReference => text()();

  TextColumn get practitionerId => text().nullable().references(
    TeamMembers,
    #id,
    onDelete: KeyAction.restrict,
    onUpdate: KeyAction.restrict,
  )();

  TextColumn get prosthetistId => text().nullable().references(
    TeamMembers,
    #id,
    onDelete: KeyAction.restrict,
    onUpdate: KeyAction.restrict,
  )();

  TextColumn get upperTypeId => text().nullable().references(
    ProsthesisTypes,
    #id,
    onDelete: KeyAction.restrict,
    onUpdate: KeyAction.restrict,
  )();

  TextColumn get upperTypeLabel => text().nullable()();

  IntColumn get upperTeethCount => integer().withDefault(const Constant(0))();

  TextColumn get lowerTypeId => text().nullable().references(
    ProsthesisTypes,
    #id,
    onDelete: KeyAction.restrict,
    onUpdate: KeyAction.restrict,
  )();

  TextColumn get lowerTypeLabel => text().nullable()();

  IntColumn get lowerTeethCount => integer().withDefault(const Constant(0))();

  TextColumn get status => text().map(jobStatusConverter)();

  TextColumn get receivedDate => text().map(const LocalDateConverter())();

  TextColumn get expectedDeliveryDate =>
      text().map(const LocalDateConverter())();

  BoolColumn get needsRework => boolean().withDefault(const Constant(false))();

  /// Optional (Q3), as in the prototype.
  TextColumn get reworkReason => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  /// `null` = active dossier.
  DateTimeColumn get archivedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(trim(dossier_number)) > 0)',
    'CHECK (length(trim(patient_reference)) > 0)',
    "CHECK (status IN ('received', 'in_progress', 'completed'))",
    "CHECK (received_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
    'CHECK (expected_delivery_date GLOB '
        "'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
    'CHECK (upper_teeth_count BETWEEN 0 AND 16)',
    'CHECK (lower_teeth_count BETWEEN 0 AND 16)',
    'CHECK (upper_type_label IS NULL OR length(trim(upper_type_label)) > 0)',
    'CHECK (lower_type_label IS NULL OR length(trim(lower_type_label)) > 0)',
    'CHECK (upper_type_label IS NOT NULL OR upper_teeth_count = 0)',
    'CHECK (lower_type_label IS NOT NULL OR lower_teeth_count = 0)',
    'CHECK (upper_type_id IS NULL OR upper_type_label IS NOT NULL)',
    'CHECK (lower_type_id IS NULL OR lower_type_label IS NOT NULL)',
  ];
}
