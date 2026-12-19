import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';

import 'generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('the exported v1 snapshot matches the current schema', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 1);
  });

  test('a freshly created database matches what Drift expects', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await db.validateDatabaseSchema();
  });

  // TEST-05: data written by the MVP (schema v1) opens unchanged in the
  // current build. When v2 exists, the same data must survive v1 → v2.
  test('MVP data opens unchanged with the current build', () async {
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase
      ..execute(
        'INSERT INTO team_members (id, full_name, role, is_active, '
        "created_at, updated_at) VALUES ('m1', 'Amine', 'prosthetist', 1, "
        "'2027-01-05T09:00:00.000Z', '2027-01-05T09:00:00.000Z')",
      )
      ..execute(
        'INSERT INTO jobs (id, dossier_number, patient_reference, '
        'prosthetist_id, upper_type_label, upper_teeth_count, status, '
        'received_date, expected_delivery_date, needs_rework, created_at, '
        "updated_at) VALUES ('j1', 'PPA-0001', 'AB', 'm1', 'PPA résine', 3, "
        "'in_progress', '2027-01-05', '2027-01-12', 0, "
        "'2027-01-05T09:00:00.000Z', '2027-01-05T09:00:00.000Z')",
      )
      ..execute(
        'INSERT INTO job_history (id, job_id, occurred_at, actor_name, '
        "event_type, message) VALUES ('h1', 'j1', "
        "'2027-01-05T09:00:00.000Z', 'Chef de laboratoire', 'created', "
        "'Dossier créé et affecté à Amine')",
      );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    final job = await db.select(db.jobs).getSingle();
    expect(job.dossierNumber, 'PPA-0001');
    expect(job.status.name, 'inProgress');
    expect(job.upperTeethCount, 3);
    expect(await db.select(db.jobHistory).get(), hasLength(1));
    await expectLater(
      db.customStatement('DELETE FROM job_history'),
      throwsA(anything),
    );
  });

  test('current version is the latest exported snapshot', () {
    expect(AppDatabase.currentSchemaVersion, GeneratedHelper.versions.last);
  });
}
