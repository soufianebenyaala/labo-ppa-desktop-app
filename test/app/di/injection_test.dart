import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/di/injection.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/utils/app_logger.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:logger/logger.dart';

import '../../helpers/test_database.dart';

void main() {
  tearDown(resetDependencies);

  test('registers infrastructure singletons and the database', () async {
    final paths = AppPaths(supportDirectory: Directory.systemTemp);
    final logger = createAppLogger();
    final clock = FixedClock(DateTime(2027, 1, 5));
    final database = createTestDatabase();

    await configureDependencies(
      paths: paths,
      logger: logger,
      database: database,
      clock: clock,
    );

    expect(sl<AppPaths>(), same(paths));
    expect(sl<Logger>(), same(logger));
    expect(sl<Clock>(), same(clock));
    expect(sl<AppDatabase>(), same(database));
  });

  test('defaults to the system clock; reset closes the database', () async {
    final database = createTestDatabase();
    await configureDependencies(
      paths: AppPaths(supportDirectory: Directory.systemTemp),
      logger: createAppLogger(),
      database: database,
    );
    await database.customSelect('SELECT 1').get();

    expect(sl<Clock>(), isA<SystemClock>());

    await resetDependencies();

    expect(sl.isRegistered<AppDatabase>(), isFalse);
    await expectLater(
      database.customSelect('SELECT 1').get(),
      throwsA(isA<StateError>()),
    );
  });
}
