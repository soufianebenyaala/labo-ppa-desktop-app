import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../backup/data/backup_files.dart';
import 'data/import_repository_impl.dart';
import 'data/report_renderer_impl.dart';
import 'domain/repositories/import_repository.dart';
import 'domain/repositories/report_renderer.dart';
import 'domain/usecases/import_use_cases.dart';
import 'domain/usecases/report_use_cases.dart';
import 'presentation/cubit/export_cubit.dart';
import 'presentation/cubit/import_cubit.dart';

/// Registers Excel/CSV import, Excel/PDF export and printing. Needs the
/// jobs, team, types, history, settings and backup features.
void registerImportExportFeature(GetIt sl) {
  sl
    ..registerLazySingleton<ImportRepository>(
      () => ImportRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<ReportRenderer>(
      () => ReportRendererImpl(rootBundle),
    )
    ..registerFactory(() => ReadImportFile(sl()))
    ..registerFactory(() => PrepareImportPlanner(sl(), sl(), sl(), sl(), sl()))
    ..registerFactory(
      () => ApplyImport(
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        BackupFiles.importSafetyName,
      ),
    )
    ..registerFactory(() => UndoImport(sl(), sl()))
    ..registerFactory(() => LoadReportData(sl(), sl(), sl()))
    ..registerFactory(
      () => ImportCubit(
        dialogs: sl(),
        read: sl(),
        prepare: sl(),
        apply: sl(),
        undo: sl(),
        renderer: sl(),
      ),
    )
    ..registerFactory(
      () => ExportCubit(
        team: sl(),
        load: sl(),
        renderer: sl(),
        dialogs: sl(),
        printer: sl(),
      ),
    );
}
