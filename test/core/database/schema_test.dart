import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';

import '../../helpers/test_database.dart';

final _now = DateTime.utc(2027, 1, 5, 9, 30);

/// Inserts a valid team member with raw SQL and returns its id.
Future<String> _insertMember(
  AppDatabase db, {
  String id = 'm1',
  String role = 'prosthetist',
  String name = 'Sami Gharbi',
}) async {
  await db.customStatement(
    'INSERT INTO team_members (id, full_name, role, is_active, created_at, '
    'updated_at) VALUES (?, ?, ?, 1, ?, ?)',
    [id, name, role, _now.toIso8601String(), _now.toIso8601String()],
  );
  return id;
}

/// Inserts a prosthesis type with raw SQL and returns its id.
Future<String> _insertType(
  AppDatabase db, {
  String id = 't1',
  String label = 'Type de test',
  String normalized = 'type de test',
}) async {
  await db.customStatement(
    'INSERT INTO prosthesis_types (id, label, normalized_label, is_active, '
    'sort_order, created_at, updated_at) VALUES (?, ?, ?, 1, 0, ?, ?)',
    [id, label, normalized, _now.toIso8601String(), _now.toIso8601String()],
  );
  return id;
}

/// Inserts a job with raw SQL. Any column can be overridden, so each test
/// changes only the value it checks.
Future<void> _insertJob(
  AppDatabase db, {
  String id = 'j1',
  String number = 'PPA-0001',
  String patient = 'M. B. A.',
  String? practitionerId,
  String? prosthetistId,
  String? upperTypeId,
  String? upperTypeLabel = 'PPA résine',
  int upperTeeth = 6,
  String? lowerTypeLabel,
  int lowerTeeth = 0,
  String status = 'received',
  String receivedDate = '2027-01-05',
  String expectedDate = '2027-01-12',
}) => db.customStatement(
  'INSERT INTO jobs (id, dossier_number, patient_reference, practitioner_id, '
  'prosthetist_id, upper_type_id, upper_type_label, upper_teeth_count, '
  'lower_type_label, lower_teeth_count, status, received_date, '
  'expected_delivery_date, needs_rework, created_at, updated_at) '
  'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?)',
  [
    id,
    number,
    patient,
    practitionerId,
    prosthetistId,
    upperTypeId,
    upperTypeLabel,
    upperTeeth,
    lowerTypeLabel,
    lowerTeeth,
    status,
    receivedDate,
    expectedDate,
    _now.toIso8601String(),
    _now.toIso8601String(),
  ],
);

Future<void> _insertHistory(
  AppDatabase db, {
  String id = 'h1',
  String jobId = 'j1',
  String eventType = 'created',
  String message = 'Dossier créé et affecté à Sami Gharbi',
}) => db.customStatement(
  'INSERT INTO job_history (id, job_id, occurred_at, actor_name, event_type, '
  'message) VALUES (?, ?, ?, ?, ?, ?)',
  [
    id,
    jobId,
    _now.toIso8601String(),
    'Chef de laboratoire',
    eventType,
    message,
  ],
);

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  group('schema', () {
    test('creates the five tables and their indexes', () async {
      final rows = await db
          .customSelect(
            "SELECT type, name FROM sqlite_master WHERE type IN ('table', "
            "'index') AND name NOT LIKE 'sqlite_%'",
          )
          .get();
      final tables = {
        for (final r in rows)
          if (r.read<String>('type') == 'table') r.read<String>('name'),
      };
      final indexes = {
        for (final r in rows)
          if (r.read<String>('type') == 'index') r.read<String>('name'),
      };

      expect(tables, {
        'team_members',
        'prosthesis_types',
        'jobs',
        'job_history',
        'app_settings',
      });
      expect(
        indexes,
        containsAll(<String>[
          'idx_team_members_role_active_name',
          'idx_prosthesis_types_active_order',
          'idx_jobs_status',
          'idx_jobs_practitioner',
          'idx_jobs_prosthetist',
          'idx_jobs_received_date',
          'idx_jobs_expected_delivery_date',
          'idx_jobs_archived_at',
          'idx_jobs_needs_rework',
          'idx_job_history_job_occurred',
          'idx_job_history_occurred',
          'idx_job_history_event_type',
        ]),
      );
      expect(db.schemaVersion, 1);
    });

    test('enables foreign keys on open', () async {
      final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(row.read<int>('foreign_keys'), 1);
    });
  });

  group('typed round trip', () {
    test('stores enums as codes, dates as YYYY-MM-DD, instants as text', () async {
      await db
          .into(db.teamMembers)
          .insert(
            TeamMembersCompanion.insert(
              id: 'm1',
              fullName: 'Amel Jaziri',
              role: TeamRole.prosthetist,
              createdAt: _now,
              updatedAt: _now,
            ),
          );
      await db
          .into(db.jobs)
          .insert(
            JobsCompanion.insert(
              id: 'j1',
              dossierNumber: 'PPA-0001',
              patientReference: 'Mme L. K.',
              prosthetistId: const Value('m1'),
              upperTypeLabel: const Value('PPA métallique (châssis)'),
              upperTeethCount: const Value(4),
              status: JobStatus.inProgress,
              receivedDate: LocalDate(2027, 1, 5),
              expectedDeliveryDate: LocalDate(2027, 1, 12),
              createdAt: _now,
              updatedAt: _now,
            ),
          );

      final job = await db.select(db.jobs).getSingle();
      expect(job.status, JobStatus.inProgress);
      expect(job.receivedDate, LocalDate(2027, 1, 5));
      expect(job.expectedDeliveryDate, LocalDate(2027, 1, 12));
      expect(job.createdAt.isAtSameMomentAs(_now), isTrue);
      expect(job.needsRework, isFalse);
      expect(job.archivedAt, isNull);
      expect(job.lowerTeethCount, 0);

      final raw = await db
          .customSelect(
            'SELECT status, received_date, created_at, typeof(created_at) AS t '
            'FROM jobs',
          )
          .getSingle();
      expect(raw.read<String>('status'), 'in_progress');
      expect(raw.read<String>('received_date'), '2027-01-05');
      expect(raw.read<String>('t'), 'text');
      expect(raw.read<String>('created_at'), startsWith('2027-01-05T09:30:00'));

      final member = await db.select(db.teamMembers).getSingle();
      expect(member.role, TeamRole.prosthetist);
      expect(member.isActive, isTrue);
    });
  });

  group('jobs constraints', () {
    test('accepts a valid dossier', () async {
      await _insertJob(db);
      expect(await db.select(db.jobs).get(), hasLength(1));
    });

    test('rejects a duplicate dossier number, ignoring case', () async {
      await _insertJob(db);
      await expectLater(
        _insertJob(db, id: 'j2', number: 'PPA-0001'),
        throwsConstraintViolation,
      );
      await expectLater(
        _insertJob(db, id: 'j3', number: 'ppa-0001'),
        throwsConstraintViolation,
      );
    });

    test('rejects an empty dossier number or patient', () async {
      await expectLater(
        _insertJob(db, number: '  '),
        throwsConstraintViolation,
      );
      await expectLater(_insertJob(db, patient: ''), throwsConstraintViolation);
    });

    test('limits tooth counts to 0–16', () async {
      await expectLater(
        _insertJob(db, upperTeeth: 17),
        throwsConstraintViolation,
      );
      await expectLater(
        _insertJob(db, upperTeeth: -1),
        throwsConstraintViolation,
      );
      await _insertJob(db, upperTeeth: 16);
    });

    test('requires 0 teeth on an arch without prosthesis type', () async {
      await expectLater(
        _insertJob(db, lowerTypeLabel: null, lowerTeeth: 2),
        throwsConstraintViolation,
      );
    });

    test('rejects blank type labels and type ids without label', () async {
      await expectLater(
        _insertJob(db, upperTypeLabel: ' '),
        throwsConstraintViolation,
      );
      final typeId = await _insertType(db);
      await expectLater(
        _insertJob(
          db,
          upperTypeId: typeId,
          upperTypeLabel: null,
          upperTeeth: 0,
        ),
        throwsConstraintViolation,
      );
    });

    test('allows a dossier without any type (completed later)', () async {
      await _insertJob(db, upperTypeLabel: null, upperTeeth: 0);
      expect(await db.select(db.jobs).get(), hasLength(1));
    });

    test('rejects unknown statuses and malformed dates', () async {
      await expectLater(
        _insertJob(db, status: 'Livré'),
        throwsConstraintViolation,
      );
      await expectLater(
        _insertJob(db, receivedDate: '05/01/2027'),
        throwsConstraintViolation,
      );
      await expectLater(
        _insertJob(db, expectedDate: '2027-1-12'),
        throwsConstraintViolation,
      );
    });

    test('accepts every JobStatus code', () async {
      for (final (i, status) in JobStatus.values.indexed) {
        await _insertJob(db, id: 'j$i', number: 'N-$i', status: status.code);
      }
      expect(
        await db.select(db.jobs).get(),
        hasLength(JobStatus.values.length),
      );
    });
  });

  group('foreign keys', () {
    test('rejects references to unknown team members or types', () async {
      await expectLater(
        _insertJob(db, practitionerId: 'missing'),
        throwsConstraintViolation,
      );
      await expectLater(
        _insertJob(db, prosthetistId: 'missing'),
        throwsConstraintViolation,
      );
      await expectLater(
        _insertJob(db, upperTypeId: 'missing'),
        throwsConstraintViolation,
      );
    });

    test(
      'never lets a referenced member, type or dossier be deleted',
      () async {
        final memberId = await _insertMember(db);
        final typeId = await _insertType(db);
        await _insertJob(db, prosthetistId: memberId, upperTypeId: typeId);
        await _insertHistory(db);

        await expectLater(
          db.customStatement('DELETE FROM team_members WHERE id = ?', [
            memberId,
          ]),
          throwsConstraintViolation,
        );
        await expectLater(
          db.customStatement('DELETE FROM prosthesis_types WHERE id = ?', [
            typeId,
          ]),
          throwsConstraintViolation,
        );
        await expectLater(
          db.customStatement("DELETE FROM jobs WHERE id = 'j1'"),
          throwsConstraintViolation,
        );
      },
    );

    test('rejects history for an unknown dossier', () async {
      await expectLater(
        _insertHistory(db, jobId: 'missing'),
        throwsConstraintViolation,
      );
    });
  });

  group('team members and prosthesis types', () {
    test('rejects blank names and unknown roles', () async {
      await expectLater(
        _insertMember(db, name: ' '),
        throwsConstraintViolation,
      );
      await expectLater(
        _insertMember(db, role: 'prat'),
        throwsConstraintViolation,
      );
    });

    test('accepts every TeamRole code', () async {
      for (final (i, role) in TeamRole.values.indexed) {
        await _insertMember(db, id: 'm$i', role: role.code);
      }
      expect(
        await db.select(db.teamMembers).get(),
        hasLength(TeamRole.values.length),
      );
    });

    test(
      'rejects near-duplicate type labels through the normalized label',
      () async {
        await _insertType(db);
        await expectLater(
          _insertType(db, id: 't2', label: 'Typé de Test'),
          throwsConstraintViolation,
        );
      },
    );
  });

  group('job history', () {
    test('accepts every HistoryEventType code', () async {
      await _insertJob(db);
      for (final (i, type) in HistoryEventType.values.indexed) {
        await _insertHistory(db, id: 'h$i', eventType: type.code);
      }
      expect(
        await db.select(db.jobHistory).get(),
        hasLength(HistoryEventType.values.length),
      );
    });

    test('rejects unknown event types and empty messages', () async {
      await _insertJob(db);
      await expectLater(
        _insertHistory(db, eventType: 'deleted'),
        throwsConstraintViolation,
      );
      await expectLater(
        _insertHistory(db, id: 'h2', message: ''),
        throwsConstraintViolation,
      );
    });
  });

  group('app settings', () {
    test('stores one value per key', () async {
      Future<void> put(String key, String value) => db
          .into(db.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion.insert(
              key: key,
              value: value,
              updatedAt: _now,
            ),
          );

      await put('test_key', '1');
      await put('test_key', '8');

      final rows = await (db.select(
        db.appSettings,
      )..where((s) => s.key.equals('test_key'))).get();
      expect(rows.single.value, '8');
      await expectLater(put(' ', 'x'), throwsConstraintViolation);
    });
  });
}
