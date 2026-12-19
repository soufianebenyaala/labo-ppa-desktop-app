import 'package:get_it/get_it.dart';

import 'data/history_repository_impl.dart';
import 'domain/repositories/history_repository.dart';
import 'presentation/cubit/history_cubit.dart';

/// Registers the history feature.
void registerHistoryFeature(GetIt sl) {
  sl
    ..registerLazySingleton<HistoryRepository>(
      () => HistoryRepositoryImpl(sl(), sl()),
    )
    ..registerFactory(() => HistoryCubit(sl()));
}
