import 'package:get_it/get_it.dart';

import '../../core/widgets/form_exit_guard.dart';
import 'data/job_repository_impl.dart';
import 'domain/entities/job_filter.dart';
import 'domain/repositories/job_repository.dart';
import 'domain/usecases/job_use_cases.dart';
import 'presentation/cubit/job_details_cubit.dart';
import 'presentation/cubit/job_form_cubit.dart';
import 'presentation/cubit/job_list_cubit.dart';

/// Registers the dossiers feature. Requires settings, team, types and
/// history.
void registerJobsFeature(GetIt sl) {
  sl
    ..registerLazySingleton<JobRepository>(
      () => JobRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton(FormExitGuard.new)
    ..registerFactory(() => GetNextDossierNumber(sl()))
    ..registerFactory(() => CreateJob(sl(), sl(), sl()))
    ..registerFactory(() => UpdateJob(sl(), sl(), sl()))
    ..registerFactory(() => SetJobArchived(sl(), sl()))
    ..registerFactoryParam<JobListCubit, JobFilter, void>(
      (filter, _) => JobListCubit(
        jobs: sl(),
        team: sl(),
        clock: sl(),
        initialFilter: filter,
        memory: sl(),
      ),
    )
    ..registerFactoryParam<JobFormCubit, String?, void>(
      (jobId, _) => JobFormCubit(
        jobs: sl(),
        team: sl(),
        types: sl(),
        settings: sl(),
        nextNumber: sl(),
        createJob: sl(),
        updateJob: sl(),
        clock: sl(),
        jobId: jobId,
      ),
    )
    ..registerFactoryParam<JobDetailsCubit, String, void>(
      (jobId, _) => JobDetailsCubit(
        jobId: jobId,
        jobs: sl(),
        history: sl(),
        setArchived: sl(),
        clock: sl(),
      ),
    );
}
