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

  test('current version is the latest exported snapshot', () {
    expect(AppDatabase.currentSchemaVersion, GeneratedHelper.versions.last);
  });
}
