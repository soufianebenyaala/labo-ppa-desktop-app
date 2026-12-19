import 'package:drift/drift.dart';

import '../../features/history/domain/entities/history_event_type.dart';
import '../../features/jobs/domain/entities/job_status.dart';
import '../../features/team/domain/entities/team_role.dart';
import '../utils/clock.dart';
import '../utils/id_generator.dart';
import '../utils/local_date.dart';
import 'converters/converters.dart';
import 'seed.dart';
import 'tables/app_settings.dart';
import 'tables/job_history.dart';
import 'tables/jobs.dart';
import 'tables/prosthesis_types.dart';
import 'tables/team_members.dart';

// Types referenced by the generated code.
export '../../features/history/domain/entities/history_event_type.dart';
export '../../features/jobs/domain/entities/job_status.dart';
export '../../features/team/domain/entities/team_role.dart';
export '../utils/local_date.dart';

part 'app_database.g.dart';

/// Local SQLite database of Labo PPA (schema in docs/ARCHITECTURE.md §3).
///
/// Opened by `openAppDatabase()` (database_connection.dart) on a background
/// isolate. On creation it gets the seed data (seed.dart) and the triggers
/// that keep `job_history` append-only (triggers.drift).
@DriftDatabase(
  tables: [TeamMembers, ProsthesisTypes, Jobs, JobHistory, AppSettings],
  include: {'triggers.drift'},
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(
    super.executor, {
    this._ids = const UuidIdGenerator(),
    this._clock = const SystemClock(),
  });

  final IdGenerator _ids;
  final Clock _clock;

  /// Version of the schema defined by this code. Increment it with every
  /// schema change (procedure: docs/DATABASE_MIGRATIONS.md).
  static const int currentSchemaVersion = 1;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedInitialData(this, ids: _ids, clock: _clock);
    },
    onUpgrade: (m, from, to) async {
      // Schema v1 is the first release: there is nothing to upgrade from
      // yet. Each future version adds its step here (stepByStep).
      throw StateError('No migration defined from v$from to v$to');
    },
    beforeOpen: (details) async {
      // SQLite does not enforce foreign keys unless asked, on every
      // connection.
      await customStatement('PRAGMA foreign_keys = ON');
      if (details.hadUpgrade) {
        await _checkIntegrity();
      }
    },
  );

  Future<void> _checkIntegrity() async {
    final rows = await customSelect('PRAGMA integrity_check').get();
    final result = rows.map((r) => r.data.values.first.toString()).toList();
    if (result.length != 1 || result.single != 'ok') {
      throw StateError('Integrity check failed: ${result.join('; ')}');
    }
  }
}
