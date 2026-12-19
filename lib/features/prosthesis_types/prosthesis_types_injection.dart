import 'package:get_it/get_it.dart';

import 'data/prosthesis_type_repository_impl.dart';
import 'domain/repositories/prosthesis_type_repository.dart';
import 'domain/usecases/prosthesis_type_use_cases.dart';
import 'presentation/cubit/prosthesis_types_cubit.dart';

/// Registers the prosthesis types feature.
void registerProsthesisTypesFeature(GetIt sl) {
  sl
    ..registerLazySingleton<ProsthesisTypeRepository>(
      () => ProsthesisTypeRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerFactory(() => WatchProsthesisTypes(sl()))
    ..registerFactory(() => WatchProsthesisTypeUsage(sl()))
    ..registerFactory(() => CreateProsthesisType(sl()))
    ..registerFactory(() => RenameProsthesisType(sl()))
    ..registerFactory(() => SetProsthesisTypeActive(sl()))
    ..registerFactory(() => MoveProsthesisType(sl()))
    ..registerFactory(
      () => ProsthesisTypesCubit(
        watchTypes: sl(),
        watchUsage: sl(),
        createType: sl(),
        renameType: sl(),
        setTypeActive: sl(),
        moveType: sl(),
      ),
    );
}
