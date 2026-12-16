import 'dart:ui';

import 'package:logger/logger.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/app_logger.dart';
import '../core/utils/app_paths.dart';
import '../core/utils/date_formatting.dart';
import 'app.dart';
import 'di/injection.dart';
import 'router/app_router.dart';

/// Starts the application: local folders, logging, error hooks, French
/// date formatting, dependency injection, then the UI.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final paths = await AppPaths.resolve();
  final logger = createAppLogger(logDirectory: paths.logsDirectory);
  _installErrorHandlers(logger);

  await initializeAppDateFormatting();
  await configureDependencies(paths: paths, logger: logger);

  logger.i('Labo PPA started. Data folder: ${paths.supportDirectory.path}');
  runApp(LaboPpaApp(router: createAppRouter()));
}

/// Logs every uncaught error with its stack trace. Nothing is swallowed
/// silently, and nothing leaves the computer.
void _installErrorHandlers(Logger logger) {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    logger.e(
      'Unhandled Flutter error',
      error: details.exception,
      stackTrace: details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.f('Unhandled error', error: error, stackTrace: stackTrace);
    return true;
  };
}
