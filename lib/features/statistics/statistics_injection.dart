import 'package:get_it/get_it.dart';

import 'presentation/cubit/statistics_cubit.dart';

/// Registers the statistics page. Needs the jobs, team and types features.
void registerStatisticsFeature(GetIt sl) {
  sl.registerFactory(
    () => StatisticsCubit(jobs: sl(), team: sl(), types: sl(), clock: sl()),
  );
}
