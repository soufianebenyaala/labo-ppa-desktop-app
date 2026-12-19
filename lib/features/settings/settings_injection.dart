import 'package:get_it/get_it.dart';

import '../../core/utils/app_paths.dart';
import 'data/database_info_repository_impl.dart';
import 'data/settings_repository_impl.dart';
import 'domain/repositories/database_info_repository.dart';
import 'domain/repositories/settings_repository.dart';
import 'domain/usecases/select_operator.dart';
import 'presentation/cubit/operator_cubit.dart';
import 'presentation/cubit/settings_cubit.dart';

/// Registers the settings feature. The operator selector also needs the
/// team feature.
void registerSettingsFeature(GetIt sl) {
  sl
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(sl(), sl(), sl()),
    )
    ..registerLazySingleton<DatabaseInfoRepository>(
      () => DatabaseInfoRepositoryImpl(sl(), sl(), sl()),
    )
    ..registerFactory(() => SelectOperator(sl(), sl()))
    ..registerFactory(
      () => OperatorCubit(
        settings: sl(),
        watchMembers: sl(),
        selectOperator: sl(),
      ),
    )
    ..registerFactory(
      () => SettingsCubit(
        settings: sl(),
        databaseInfo: sl(),
        dialogs: sl(),
        folders: sl(),
        defaultBackupFolder: sl<AppPaths>().defaultBackupDirectory.path,
      ),
    );
}
