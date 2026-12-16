import 'package:drift/drift.dart';

import '../converters/converters.dart';

/// Practitioners and prosthetists. Never deleted: deactivated instead
/// (ADR-008), so historical assignments stay visible.
@DataClassName('TeamMemberRow')
@TableIndex(
  name: 'idx_team_members_role_active_name',
  columns: {#role, #isActive, #fullName},
)
class TeamMembers extends Table {
  /// UUID v4.
  TextColumn get id => text()();

  TextColumn get fullName => text()();

  TextColumn get role => text().map(teamRoleConverter)();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  /// Identifier from the HTML prototype, kept for legacy-import traceability.
  TextColumn get legacyId => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(trim(full_name)) > 0)',
    "CHECK (role IN ('practitioner', 'prosthetist'))",
  ];
}
