import 'package:get_it/get_it.dart';

import 'presentation/cubit/dashboard_cubit.dart';

/// Registers the dashboard. Requires the jobs and team features.
void registerDashboardFeature(GetIt sl) {
  sl.registerFactory(() => DashboardCubit(jobs: sl(), team: sl(), clock: sl()));
}
