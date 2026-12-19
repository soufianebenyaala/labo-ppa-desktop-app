import 'package:get_it/get_it.dart';

import 'data/settings_repository_impl.dart';
import 'domain/repositories/settings_repository.dart';

/// Registers the settings feature.
void registerSettingsFeature(GetIt sl) {
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl(), sl(), sl()),
  );
}
