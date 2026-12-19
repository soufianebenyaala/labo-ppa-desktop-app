import 'package:get_it/get_it.dart';

import 'data/job_repository_impl.dart';
import 'domain/repositories/job_repository.dart';

/// Registers the dossiers feature. Requires settings, team, types and
/// history.
void registerJobsFeature(GetIt sl) {
  sl.registerLazySingleton<JobRepository>(
    () => JobRepositoryImpl(sl(), sl(), sl(), sl()),
  );
}
