import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/database/database_connection.dart';
import 'package:labo_ppa/core/database/database_location.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/errors/result.dart';
import 'package:labo_ppa/core/utils/app_logger.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:logger/logger.dart';

final _now = DateTime.utc(2027, 1, 5, 9);

void main() {
  late Directory temp;
  late DatabaseLocation location;
  final logger = createAppLogger(level: Level.off);

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('labo_ppa_db_');
    // Tests run inside the system temp folder, so allow it here only.
    location = (DatabaseLocation.resolve(
      AppPaths(supportDirectory: temp),
      forbiddenDirectories: const [],
    ) as Success<DatabaseLocation>).value;
  });

  tearDown(() async {
    await temp.delete(recursive: true);
  });

  Future<AppDatabase> open() async {
    final result = await openAppDatabase(location, logger: logger);
    return (result as Success<AppDatabase>).value;
  }

  test('creates the database file and keeps data after a restart', () async {
    final first = await open();
    expect(location.file.existsSync(), isTrue);
    await first
        .into(first.teamMembers)
        .insert(
          TeamMembersCompanion.insert(
            id: 'm1',
            fullName: 'Walid Mejri',
            role: TeamRole.prosthetist,
            createdAt: _now,
            updatedAt: _now,
          ),
        );
    await first.close();

    final second = await open();
    addTearDown(second.close);
    final members = await second.select(second.teamMembers).get();

    expect(members.single.fullName, 'Walid Mejri');
    expect(members.single.role, TeamRole.prosthetist);
  });

  test('uses WAL, enforces foreign keys and waits on locks', () async {
    final db = await open();
    addTearDown(db.close);

    final journal = await db.customSelect('PRAGMA journal_mode').getSingle();
    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    final busy = await db.customSelect('PRAGMA busy_timeout').getSingle();

    expect(journal.read<String>('journal_mode'), 'wal');
    expect(fk.read<int>('foreign_keys'), 1);
    expect(busy.read<int>('timeout'), 5000);
    await expectLater(
      db
          .into(db.jobs)
          .insert(
            JobsCompanion.insert(
              id: 'j1',
              dossierNumber: 'PPA-0001',
              patientReference: 'M. B. A.',
              prosthetistId: const Value('missing'),
              status: JobStatus.received,
              receivedDate: LocalDate(2027, 1, 5),
              expectedDeliveryDate: LocalDate(2027, 1, 12),
              createdAt: _now,
              updatedAt: _now,
            ),
          ),
      throwsA(
        predicate<Object>(
          (e) => e.toString().contains('FOREIGN KEY constraint failed'),
          'a foreign key violation',
        ),
      ),
    );
  });

  test(
    'reports a corrupted file as a failure and leaves it untouched',
    () async {
      final garbage = List<int>.generate(8192, (i) => (i * 37) % 251);
      await location.file.writeAsBytes(garbage);

      final result = await openAppDatabase(location, logger: logger);

      expect(result.failureOrNull, isA<DatabaseFailure>());
      expect(await location.file.readAsBytes(), garbage);
    },
  );
}
