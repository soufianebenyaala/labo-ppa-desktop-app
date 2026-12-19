import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/constants/settings_keys.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/database/seed.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';

final _now = DateTime.utc(2027, 1, 5, 9);

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(
      NativeDatabase.memory(),
      ids: SequentialIdGenerator('seed'),
      clock: FixedClock(_now),
    );
  });
  tearDown(() => db.close());

  group('seed data', () {
    test(
      'creates exactly the six prototype prosthesis types, in order',
      () async {
        final types = await (db.select(
          db.prosthesisTypes,
        )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();

        expect(types.map((t) => t.label), initialProsthesisTypes);
        expect(types.map((t) => t.normalizedLabel), [
          'ppa resine',
          'ppa metallique chassis',
          'reparation',
          'rebasage',
          'ajout de dent',
          'valplast flexible',
        ]);
        expect(types.every((t) => t.isActive), isTrue);
        expect(types.first.createdAt.isAtSameMomentAs(_now), isTrue);
      },
    );

    test('creates no demo people or dossiers', () async {
      expect(await db.select(db.teamMembers).get(), isEmpty);
      expect(await db.select(db.jobs).get(), isEmpty);
      expect(await db.select(db.jobHistory).get(), isEmpty);
    });

    test('initialises the dossier counter and default settings', () async {
      final settings = {
        for (final row in await db.select(db.appSettings).get())
          row.key: row.value,
      };

      expect(settings[SettingsKeys.nextDossierSequence], '1');
      expect(settings[SettingsKeys.defaultDeliveryDays], '7');
      expect(settings[SettingsKeys.backupRetentionDays], '30');
    });
  });

  group('history protection triggers', () {
    Future<void> insertJobWithHistory() async {
      await db.customStatement(
        'INSERT INTO jobs (id, dossier_number, patient_reference, status, '
        'received_date, expected_delivery_date, created_at, updated_at) '
        "VALUES ('j1', 'PPA-0001', 'M. B. A.', 'received', '2027-01-05', "
        "'2027-01-12', ?, ?)",
        [_now.toIso8601String(), _now.toIso8601String()],
      );
      await db
          .into(db.jobHistory)
          .insert(
            JobHistoryCompanion.insert(
              id: 'h1',
              jobId: 'j1',
              occurredAt: _now,
              actorName: 'Chef de laboratoire',
              eventType: HistoryEventType.created,
              message: 'Dossier créé et affecté à –',
            ),
          );
    }

    Matcher appendOnlyError() => throwsA(
      predicate<Object>(
        (e) => e.toString().contains('job_history is append-only'),
        'append-only violation',
      ),
    );

    test('reject updates', () async {
      await insertJobWithHistory();

      await expectLater(
        db.customStatement(
          "UPDATE job_history SET message = 'falsifié' WHERE id = 'h1'",
        ),
        appendOnlyError(),
      );
    });

    test('reject deletes', () async {
      await insertJobWithHistory();

      await expectLater(
        db.customStatement("DELETE FROM job_history WHERE id = 'h1'"),
        appendOnlyError(),
      );
      expect(await db.select(db.jobHistory).get(), hasLength(1));
    });

    test('still allow new entries', () async {
      await insertJobWithHistory();
      await db
          .into(db.jobHistory)
          .insert(
            JobHistoryCompanion.insert(
              id: 'h2',
              jobId: 'j1',
              occurredAt: _now,
              actorName: 'Chef de laboratoire',
              eventType: HistoryEventType.statusChanged,
              message: 'Statut : Reçu → En cours',
            ),
          );

      expect(await db.select(db.jobHistory).get(), hasLength(2));
    });
  });
}
