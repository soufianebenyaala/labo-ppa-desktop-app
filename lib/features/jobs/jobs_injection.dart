import 'package:get_it/get_it.dart';

import 'data/job_repository_impl.dart';
import 'domain/repositories/job_repository.dart';
import 'domain/usecases/job_use_cases.dart';

/// Registers the dossiers feature. Requires settings, team, types and
/// history.
void registerJobsFeature(GetIt sl) {
  sl
    ..registerLazySingleton<JobRepository>(
      () => JobRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerFactory(() => GetNextDossierNumber(sl()))
    ..registerFactory(() => CreateJob(sl(), sl(), sl()))
    ..registerFactory(() => UpdateJob(sl(), sl(), sl()))
    ..registerFactory(() => SetJobArchived(sl(), sl()));
}
