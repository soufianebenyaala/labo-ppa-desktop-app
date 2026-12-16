import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/di/injection.dart';
import 'package:labo_ppa/core/utils/app_logger.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:logger/logger.dart';

void main() {
  tearDown(resetDependencies);

  test('registers infrastructure singletons', () async {
    final paths = AppPaths(supportDirectory: Directory.systemTemp);
    final logger = createAppLogger();
    final clock = FixedClock(DateTime(2027, 1, 5));

    await configureDependencies(paths: paths, logger: logger, clock: clock);

    expect(sl<AppPaths>(), same(paths));
    expect(sl<Logger>(), same(logger));
    expect(sl<Clock>(), same(clock));
  });

  test('defaults to the system clock and can be reset', () async {
    await configureDependencies(
      paths: AppPaths(supportDirectory: Directory.systemTemp),
      logger: createAppLogger(),
    );

    expect(sl<Clock>(), isA<SystemClock>());

    await resetDependencies();
    expect(sl.isRegistered<Clock>(), isFalse);
  });
}
