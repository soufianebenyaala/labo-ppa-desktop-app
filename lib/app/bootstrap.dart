import 'dart:ui';

import 'package:logger/logger.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_environment.dart';
import '../core/database/app_database.dart';
import '../core/database/database_connection.dart';
import '../core/database/database_location.dart';
import '../core/errors/result.dart';
import '../core/instance/single_instance_lock.dart';
import '../core/utils/app_logger.dart';
import '../core/utils/app_paths.dart';
import '../core/utils/date_formatting.dart';
import 'app.dart';
import 'di/injection.dart';
import 'router/app_router.dart';
import 'startup_error_app.dart';

/// Starts the application: local folders, logging, error hooks, French
/// date formatting, local database, dependency injection, then the UI.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final paths = await AppPaths.resolve(AppEnvironment.current);
  final logger = createAppLogger(logDirectory: paths.logsDirectory);
  _installErrorHandlers(logger);
  await initializeAppDateFormatting();

  final lock = await SingleInstanceLock.tryAcquire(
    SingleInstanceLock.lockFileIn(paths.supportDirectory),
  );
  if (lock == null) {
    logger.w('Another instance is already running');
    runApp(
      const StartupErrorApp(
        message:
            'Labo PPA est déjà ouvert dans une autre fenêtre. Utilisez '
            'cette fenêtre : une seule fenêtre à la fois peut enregistrer '
            'les données, pour ne rien perdre.',
      ),
    );
    return;
  }

  final database = await _openDatabase(paths, logger);
  if (database == null) {
    await lock.release();
    return;
  }

  await configureDependencies(paths: paths, logger: logger, database: database);
  _closeOnExit(logger, lock);

  logger.i(
    'Labo PPA started (${paths.environment.name}). '
    'Data folder: ${paths.supportDirectory.path}',
  );
  runApp(LaboPpaApp(router: createAppRouter()));
}

/// Opens the database, or shows [StartupErrorApp] and returns `null`.
Future<AppDatabase?> _openDatabase(AppPaths paths, Logger logger) async {
  final logPath = currentLogFilePath(paths.logsDirectory);

  final location = DatabaseLocation.resolve(paths);
  switch (location) {
    case Err(:final failure):
      logger.e('Unsafe database location: ${failure.details}');
      runApp(
        StartupErrorApp(
          message:
              'Le dossier de données de l’application n’est pas un '
              'emplacement sûr pour la base de données.',
          filePath: paths.supportDirectory.path,
          logFilePath: logPath,
        ),
      );
      return null;
    case Success(value: final location):
      final opened = await openAppDatabase(location, logger: logger);
      switch (opened) {
        case Success(value: final database):
          return database;
        case Err():
          runApp(
            StartupErrorApp(
              message:
                  'Impossible d’ouvrir la base de données locale. Elle est '
                  'peut-être utilisée par un autre programme ou endommagée.',
              filePath: location.file.path,
              logFilePath: logPath,
            ),
          );
          return null;
      }
  }
}

/// Closes the database cleanly (WAL checkpoint) and releases the
/// single-instance lock when the window is closed.
void _closeOnExit(Logger logger, SingleInstanceLock lock) {
  AppLifecycleListener(
    onExitRequested: () async {
      logger.i('Exit requested: closing the database');
      await resetDependencies();
      await lock.release();
      return AppExitResponse.exit;
    },
  );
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
