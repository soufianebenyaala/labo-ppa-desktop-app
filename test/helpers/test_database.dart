import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';

/// Fresh in-memory database with the production schema.
AppDatabase createTestDatabase() => AppDatabase(NativeDatabase.memory());

/// Matches an SQLite constraint violation (SQLITE_CONSTRAINT = 19).
final Matcher throwsConstraintViolation = throwsA(
  isA<SqliteException>().having((e) => e.resultCode, 'resultCode', 19),
);

/// Inserts a minimal dossier row directly (for tests of other features).
Future<void> insertTestJob(
  AppDatabase db, {
  required String id,
  String? dossierNumber,
  String? practitionerId,
  String? prosthetistId,
  String? upperTypeId,
  String? upperTypeLabel,
}) {
  final now = DateTime.utc(2027, 1, 5);
  return db
      .into(db.jobs)
      .insert(
        JobsCompanion.insert(
          id: id,
          dossierNumber: dossierNumber ?? 'T-$id',
          patientReference: 'Patient $id',
          practitionerId: Value(practitionerId),
          prosthetistId: Value(prosthetistId),
          upperTypeId: Value(upperTypeId),
          upperTypeLabel: Value(upperTypeLabel),
          upperTeethCount: upperTypeLabel == null
              ? const Value.absent()
              : const Value(1),
          status: JobStatus.received,
          receivedDate: LocalDate(2027, 1, 5),
          expectedDeliveryDate: LocalDate(2027, 1, 12),
          createdAt: now,
          updatedAt: now,
        ),
      );
}
