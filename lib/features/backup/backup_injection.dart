import 'package:get_it/get_it.dart';

import '../../core/utils/app_paths.dart';
import 'data/backup_files.dart';
import 'data/backup_repository_impl.dart';
import 'domain/repositories/backup_repository.dart';
import 'domain/usecases/backup_use_cases.dart';
import 'presentation/cubit/backup_status_cubit.dart';
import 'presentation/cubit/restore_cubit.dart';

/// Registers backup and restore. Needs the settings feature.
void registerBackupFeature(GetIt sl) {
  sl
    ..registerLazySingleton<BackupRepository>(
      () => BackupRepositoryImpl(sl(), sl(), sl(), sl(), sl()),
    )
    ..registerFactory(
      () => BackupFolderResolver(
        sl(),
        sl<AppPaths>().defaultBackupDirectory.path,
      ),
    )
    ..registerFactory(
      () => CreateManualBackup(sl(), sl(), sl(), sl(), BackupFiles.manualName),
    )
    ..registerFactory(() => WriteDailyCopy(sl(), sl(), sl(), sl()))
    ..registerFactory(() => InspectBackupFile(sl()))
    ..registerFactory(() => ApplyBackup(sl(), sl(), sl()))
    ..registerFactory(
      () => BackupStatusCubit(
        settings: sl(),
        backups: sl(),
        createBackup: sl(),
        writeDailyCopy: sl(),
      ),
    )
    ..registerFactory(
      () =>
          RestoreCubit(dialogs: sl(), inspect: sl(), apply: sl(), folder: sl()),
    );
}
