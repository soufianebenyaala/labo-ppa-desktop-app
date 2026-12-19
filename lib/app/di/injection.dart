import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../core/database/app_database.dart';
import '../../core/files/document_printer.dart';
import '../../core/files/file_dialogs.dart';
import '../../core/files/folder_opener.dart';
import '../../core/utils/app_paths.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/id_generator.dart';
import '../../features/backup/backup_injection.dart';
import '../../features/dashboard/dashboard_injection.dart';
import '../../features/history/history_injection.dart';
import '../../features/import_export/import_export_injection.dart';
import '../../features/jobs/data/preferences_job_filter_memory.dart';
import '../../features/jobs/domain/repositories/job_filter_memory.dart';
import '../../features/jobs/jobs_injection.dart';
import '../../features/prosthesis_types/prosthesis_types_injection.dart';
import '../../features/settings/settings_injection.dart';
import '../../features/statistics/statistics_injection.dart';
import '../../features/team/team_injection.dart';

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
  IdGenerator ids = const UuidIdGenerator(),
  FileDialogs fileDialogs = const NativeFileDialogs(),
  FolderOpener folderOpener = const SystemFolderOpener(),
  DocumentPrinter printer = const SystemDocumentPrinter(),
  JobFilterMemory? jobFilterMemory,
}) async {
  final filterMemory =
      jobFilterMemory ??
      await _openFilterMemory(logger, paths.environment.preferencesPrefix);
  sl
    ..registerSingleton<AppPaths>(paths)
    ..registerSingleton<Logger>(logger)
    ..registerSingleton<Clock>(clock)
    ..registerSingleton<IdGenerator>(ids)
    ..registerSingleton<FileDialogs>(fileDialogs)
    ..registerSingleton<FolderOpener>(folderOpener)
    ..registerSingleton<DocumentPrinter>(printer)
    ..registerSingleton<JobFilterMemory>(filterMemory)
    ..registerSingleton<AppDatabase>(database, dispose: (db) => db.close());
  registerSettingsFeature(sl);
  registerTeamFeature(sl);
  registerProsthesisTypesFeature(sl);
  registerHistoryFeature(sl);
  registerJobsFeature(sl);
  registerDashboardFeature(sl);
  registerBackupFeature(sl);
  registerStatisticsFeature(sl);
  registerImportExportFeature(sl);
}

/// Local preferences for remembered list filters; falls back to memory
/// (with a warning in the log) so that startup never depends on them.
Future<JobFilterMemory> _openFilterMemory(Logger logger, String prefix) async {
  try {
    return await PreferencesJobFilterMemory.create(prefix: prefix);
  } on Object catch (error, stackTrace) {
    logger.w(
      'Preferences unavailable, filters will not be remembered',
      error: error,
      stackTrace: stackTrace,
    );
    return InMemoryJobFilterMemory();
  }
}

/// Removes every registration and closes the database (used at exit and
/// between tests).
Future<void> resetDependencies() => sl.reset();
