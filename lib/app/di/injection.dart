import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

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
  Clock clock = const SystemClock(),
}) async {
  sl
    ..registerSingleton<AppPaths>(paths)
    ..registerSingleton<Logger>(logger)
    ..registerSingleton<Clock>(clock);
}

/// Removes every registration (used between tests).
Future<void> resetDependencies() => sl.reset();
