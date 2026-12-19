import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../core/database/app_database.dart';
import '../../core/utils/app_paths.dart';
import '../../core/utils/clock.dart';

/// Service locator for the whole application.
final GetIt sl = GetIt.instance;

/// Registers all dependencies. Called once from `bootstrap()` before
/// `runApp`, and from tests with test doubles.
///
/// Features add their own `registerXxxFeature(sl)` call here as they are
/// implemented (see docs/ARCHITECTURE.md §8).
Future<void> configureDependencies({
  required AppPaths paths,
  required Logger logger,
  required AppDatabase database,
  Clock clock = const SystemClock(),
}) async {
  sl
    ..registerSingleton<AppPaths>(paths)
    ..registerSingleton<Logger>(logger)
    ..registerSingleton<Clock>(clock)
    ..registerSingleton<AppDatabase>(database, dispose: (db) => db.close());
}

/// Removes every registration and closes the database (used at exit and
/// between tests).
Future<void> resetDependencies() => sl.reset();
