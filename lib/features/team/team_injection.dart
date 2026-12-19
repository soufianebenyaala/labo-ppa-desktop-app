import 'package:get_it/get_it.dart';

import 'data/team_repository_impl.dart';
import 'domain/repositories/team_repository.dart';
import 'domain/usecases/team_use_cases.dart';
import 'presentation/cubit/team_cubit.dart';

/// Registers the team feature. Requires the settings feature.
void registerTeamFeature(GetIt sl) {
  sl
    ..registerLazySingleton<TeamRepository>(
      () => TeamRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerFactory(() => WatchTeamMembers(sl()))
    ..registerFactory(() => WatchTeamJobCounts(sl()))
    ..registerFactory(() => CreateTeamMember(sl()))
    ..registerFactory(() => RenameTeamMember(sl(), sl()))
    ..registerFactory(() => SetTeamMemberActive(sl(), sl()))
    ..registerFactory(
      () => TeamCubit(
        watchMembers: sl(),
        watchJobCounts: sl(),
        createMember: sl(),
        renameMember: sl(),
        setMemberActive: sl(),
      ),
    );
}
