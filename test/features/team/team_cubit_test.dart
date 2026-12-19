import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/errors/result.dart';
import 'package:labo_ppa/features/settings/domain/repositories/settings_repository.dart';
import 'package:labo_ppa/features/team/domain/entities/team_member.dart';
import 'package:labo_ppa/features/team/domain/entities/team_role.dart';
import 'package:labo_ppa/features/team/domain/repositories/team_repository.dart';
import 'package:labo_ppa/features/team/domain/usecases/team_use_cases.dart';
import 'package:labo_ppa/features/team/presentation/cubit/team_cubit.dart';
import 'package:labo_ppa/features/team/presentation/cubit/team_state.dart';
import 'package:labo_ppa/shared/models/load_status.dart';
import 'package:mocktail/mocktail.dart';

class _MockTeamRepository extends Mock implements TeamRepository {}

class _MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late _MockTeamRepository repo;
  late StreamController<List<TeamMember>> members;
  final amine = TeamMember(
    id: 'm1',
    fullName: 'Amine',
    role: TeamRole.prosthetist,
    isActive: true,
    createdAt: DateTime.utc(2027),
    updatedAt: DateTime.utc(2027),
  );

  setUpAll(() => registerFallbackValue(TeamRole.prosthetist));

  setUp(() {
    repo = _MockTeamRepository();
    members = StreamController<List<TeamMember>>();
    when(
      () => repo.watchAll(
        role: any(named: 'role'),
        isActive: any(named: 'isActive'),
      ),
    ).thenAnswer((_) => members.stream);
    when(repo.watchJobCounts).thenAnswer((_) => Stream.value({'m1': 2}));
  });
  // Not awaited: close() never completes on a stream nobody listened to.
  tearDown(() => unawaited(members.close()));

  TeamCubit build() {
    final settings = _MockSettingsRepository();
    return TeamCubit(
      watchMembers: WatchTeamMembers(repo),
      watchJobCounts: WatchTeamJobCounts(repo),
      createMember: CreateTeamMember(repo),
      renameMember: RenameTeamMember(repo, settings),
      setMemberActive: SetTeamMemberActive(repo, settings),
    );
  }

  blocTest<TeamCubit, TeamState>(
    'loads members and counts',
    build: build,
    act: (cubit) {
      cubit.start();
      members.add([amine]);
    },
    verify: (cubit) {
      expect(cubit.state.status, LoadStatus.ready);
      expect(cubit.state.members, [amine]);
      expect(cubit.state.jobCounts, {'m1': 2});
    },
  );

  blocTest<TeamCubit, TeamState>(
    'shows an error state when loading fails',
    build: build,
    act: (cubit) {
      cubit.start();
      members.addError(Exception('disk'));
    },
    verify: (cubit) {
      expect(cubit.state.status, LoadStatus.failure);
      expect(cubit.state.errorMessage, isNotEmpty);
    },
  );

  blocTest<TeamCubit, TeamState>(
    'reports a validation error without calling the repository',
    build: build,
    act: (cubit) => cubit.add('  ', TeamRole.prosthetist),
    verify: (cubit) {
      expect(cubit.state.notice!.isError, isTrue);
      verifyNever(
        () => repo.create(
          fullName: any(named: 'fullName'),
          role: any(named: 'role'),
        ),
      );
    },
  );

  blocTest<TeamCubit, TeamState>(
    'reports a database failure in French',
    build: () {
      when(
        () => repo.create(
          fullName: any(named: 'fullName'),
          role: any(named: 'role'),
        ),
      ).thenAnswer((_) async => const Result.failure(DatabaseFailure('x')));
      return build();
    },
    act: (cubit) => cubit.add('Karim', TeamRole.prosthetist),
    verify: (cubit) {
      expect(cubit.state.notice!.isError, isTrue);
      expect(cubit.state.notice!.message, isNot(contains('x')));
    },
  );
}
