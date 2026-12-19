import 'package:drift/drift.dart';

/// Prosthesis types (PPA résine, Réparation, …). Never deleted: deactivated
/// instead. Dossiers keep a copy of the label (ADR-006).
@DataClassName('ProsthesisTypeRow')
@TableIndex(
  name: 'idx_prosthesis_types_active_order',
  columns: {#isActive, #sortOrder},
)
class ProsthesisTypes extends Table {
  /// UUID v4.
  TextColumn get id => text()();

  /// Label as displayed (e.g. "PPA métallique (châssis)").
  TextColumn get label => text()();

  /// Label without accents, case or punctuation: prevents near-duplicates
  /// such as "PPA Résine" / "ppa resine" (prototype `nrm()`).
  TextColumn get normalizedLabel => text().unique()();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(trim(label)) > 0)',
    'CHECK (length(normalized_label) > 0)',
  ];
}
