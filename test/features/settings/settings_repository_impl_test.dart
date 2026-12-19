import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/features/settings/data/settings_repository_impl.dart';
import 'package:labo_ppa/features/settings/domain/entities/operator.dart';

import '../../helpers/test_database.dart';
import '../../helpers/test_logger.dart';

void main() {
  late AppDatabase db;
  late SettingsRepositoryImpl repository;
  final now = DateTime.utc(2027, 1, 5, 9);

  setUp(() {
    db = createTestDatabase();
    repository = SettingsRepositoryImpl(db, silentLogger, FixedClock(now));
  });
  tearDown(() => db.close());

  test('defaults: chief operator, 7 days, 30 copies, no backup yet', () async {
    final settings = (await repository.load()).valueOrNull!;

    expect(settings.operator, Operator.chief);
    expect(settings.operator.isChief, isTrue);
    expect(settings.defaultDeliveryDays, 7);
    expect(settings.backupRetentionDays, 30);
    expect(settings.backupFolder, isNull);
    expect(settings.lastBackupAt, isNull);
  });

  test('stores the operator with its team member id', () async {
    await repository.setOperator(
      const Operator(name: 'Amel Jaziri', memberId: 'm2'),
    );

    final settings = (await repository.load()).valueOrNull!;
    expect(
      settings.operator,
      const Operator(name: 'Amel Jaziri', memberId: 'm2'),
    );

    await repository.setOperator(Operator.chief);
    expect((await repository.load()).valueOrNull!.operator, Operator.chief);
  });

  test('rejects an empty operator name', () async {
    final result = await repository.setOperator(const Operator(name: ' '));

    expect(result.failureOrNull, isA<ValidationFailure>());
  });

  test('validates numeric ranges', () async {
    expect((await repository.setDefaultDeliveryDays(10)).isSuccess, isTrue);
    expect(
      (await repository.setDefaultDeliveryDays(-1)).failureOrNull,
      const ValidationFailure(
        field: 'defaultDeliveryDays',
        code: ValidationCode.outOfRange,
      ),
    );
    expect((await repository.setBackupRetentionDays(0)).isFailure, isTrue);

    final settings = (await repository.load()).valueOrNull!;
    expect(settings.defaultDeliveryDays, 10);
    expect(settings.backupRetentionDays, 30);
  });

  test('records backup folder and last backup time', () async {
    await repository.setBackupFolder(r'D:\Sauvegardes');
    await repository.recordBackup(DateTime.utc(2027, 1, 5, 17, 2));

    var settings = (await repository.load()).valueOrNull!;
    expect(settings.backupFolder, r'D:\Sauvegardes');
    expect(settings.lastBackupAt, DateTime.utc(2027, 1, 5, 17, 2));

    await repository.setBackupFolder(null);
    settings = (await repository.load()).valueOrNull!;
    expect(settings.backupFolder, isNull);
  });

  test('watch emits the new values after a change', () async {
    final emitted = repository.watch().map((s) => s.defaultDeliveryDays);

    final expectation = expectLater(emitted, emitsThrough(14));
    await repository.setDefaultDeliveryDays(14);
    await expectation;
  });

  test('survives a database error by returning a failure', () async {
    await db.customStatement('DROP TABLE app_settings');

    final result = await repository.load();

    expect(result.failureOrNull, isA<DatabaseFailure>());
  });
}
