import 'package:drift/drift.dart';

/// Business settings that travel with backups (ADR-013), e.g. the next
/// dossier sequence number or the current operator. Keys are defined as
/// constants in DB-06.
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();

  TextColumn get value => text()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};

  @override
  List<String> get customConstraints => ['CHECK (length(trim("key")) > 0)'];
}
