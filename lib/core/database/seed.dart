import 'package:drift/drift.dart';

import '../constants/settings_keys.dart';
import '../utils/clock.dart';
import '../utils/id_generator.dart';
import '../utils/text_normalizer.dart';
import 'app_database.dart';

/// Prosthesis types of the prototype (`TYPES`), in display order.
const List<String> initialProsthesisTypes = [
  'PPA résine',
  'PPA métallique (châssis)',
  'Réparation',
  'Rebasage',
  'Ajout de dent',
  'Valplast / flexible',
];

/// Default delay between reception and expected delivery (prototype: +7 d).
const int defaultDeliveryDays = 7;

/// Default number of automatic daily copies kept.
const int defaultBackupRetentionDays = 30;

/// Inserts the data every new database starts with. No demo people or
/// dossiers are created (ADR-019).
Future<void> seedInitialData(
  AppDatabase db, {
  required IdGenerator ids,
  required Clock clock,
}) async {
  final now = clock.now().toUtc();
  await db.batch((batch) {
    batch.insertAll(db.prosthesisTypes, [
      for (final (index, label) in initialProsthesisTypes.indexed)
        ProsthesisTypesCompanion.insert(
          id: ids.newId(),
          label: label,
          normalizedLabel: TextNormalizer.normalize(label),
          sortOrder: Value(index),
          createdAt: now,
          updatedAt: now,
        ),
    ]);
    batch.insertAll(db.appSettings, [
      AppSettingsCompanion.insert(
        key: SettingsKeys.nextDossierSequence,
        value: '1',
        updatedAt: now,
      ),
      AppSettingsCompanion.insert(
        key: SettingsKeys.defaultDeliveryDays,
        value: '$defaultDeliveryDays',
        updatedAt: now,
      ),
      AppSettingsCompanion.insert(
        key: SettingsKeys.backupRetentionDays,
        value: '$defaultBackupRetentionDays',
        updatedAt: now,
      ),
    ]);
  });
}
