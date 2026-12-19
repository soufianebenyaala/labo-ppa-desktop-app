import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/prosthesis_types/data/prosthesis_type_repository_impl.dart';
import 'package:labo_ppa/features/prosthesis_types/domain/usecases/prosthesis_type_use_cases.dart';
import 'package:labo_ppa/features/prosthesis_types/presentation/cubit/prosthesis_types_cubit.dart';
import 'package:labo_ppa/features/prosthesis_types/presentation/cubit/prosthesis_types_state.dart';
import 'package:labo_ppa/shared/models/load_status.dart';

import '../../helpers/test_database.dart';
import '../../helpers/test_logger.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  ProsthesisTypesCubit build() {
    final repo = ProsthesisTypeRepositoryImpl(
      db,
      silentLogger,
      FixedClock(DateTime.utc(2027)),
      SequentialIdGenerator('t'),
    );
    return ProsthesisTypesCubit(
      watchTypes: WatchProsthesisTypes(repo),
      watchUsage: WatchProsthesisTypeUsage(repo),
      createType: CreateProsthesisType(repo),
      renameType: RenameProsthesisType(repo),
      setTypeActive: SetProsthesisTypeActive(repo),
      moveType: MoveProsthesisType(repo),
    );
  }

  blocTest<ProsthesisTypesCubit, ProsthesisTypesState>(
    'loads the seeded types, then follows additions',
    build: build,
    act: (cubit) async {
      cubit.start();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(await cubit.add('Gouttière'), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    verify: (cubit) {
      expect(cubit.state.status, LoadStatus.ready);
      expect(cubit.state.types, hasLength(7));
      expect(cubit.state.notice!.isError, isFalse);
    },
  );

  blocTest<ProsthesisTypesCubit, ProsthesisTypesState>(
    'deactivation keeps the type listed as inactive; duplicates are errors',
    build: build,
    act: (cubit) async {
      cubit.start();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final first = cubit.state.types.first;
      await cubit.setActive(first, isActive: false);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(await cubit.add(first.label.toUpperCase()), isFalse);
    },
    verify: (cubit) {
      expect(cubit.state.types.first.isActive, isFalse);
      expect(cubit.state.notice!.isError, isTrue);
    },
  );
}
