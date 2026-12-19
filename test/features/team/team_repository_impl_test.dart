import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/errors/result.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/settings/data/settings_repository_impl.dart';
import 'package:labo_ppa/features/settings/domain/entities/operator.dart';
import 'package:labo_ppa/features/team/data/team_repository_impl.dart';
import 'package:labo_ppa/features/team/domain/rules/team_member_name_rules.dart';
import 'package:labo_ppa/features/team/domain/usecases/team_use_cases.dart';

import '../../helpers/test_database.dart';
import '../../helpers/test_logger.dart';

void main() {
  late AppDatabase db;
  late TeamRepositoryImpl repo;
  late SettingsRepositoryImpl settings;
  final clock = FixedClock(DateTime.utc(2027, 1, 5, 9));

  setUp(() {
    db = createTestDatabase();
    repo = TeamRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator('m'),
    );
    settings = SettingsRepositoryImpl(db, silentLogger, clock);
  });
  tearDown(() => db.close());

  test(
    'creates members and lists them sorted by name, case-insensitive',
    () async {
      await repo.create(fullName: 'dr Zidane', role: TeamRole.practitioner);
      await repo.create(fullName: 'Amine', role: TeamRole.prosthetist);
      await repo.create(fullName: 'Benali', role: TeamRole.practitioner);

      final all = (await repo.getAll()).valueOrNull!;
      expect(all.map((m) => m.fullName), ['Amine', 'Benali', 'dr Zidane']);

      final practitioners = (await repo.getAll(role: TeamRole.practitioner))
          .valueOrNull!;
      expect(practitioners.map((m) => m.fullName), ['Benali', 'dr Zidane']);
    },
  );

  test('deactivation filters members but keeps them', () async {
    final m = (await repo.create(
      fullName: 'Amine',
      role: TeamRole.prosthetist,
    )).valueOrNull!;
    final off = (await repo.setActive(m.id, isActive: false)).valueOrNull!;
    expect(off.isActive, isFalse);
    expect((await repo.getAll(isActive: true)).valueOrNull, isEmpty);
    expect((await repo.getAll()).valueOrNull, hasLength(1));
  });

  test('deactivation keeps job references and counts', () async {
    final m = (await repo.create(
      fullName: 'Amine',
      role: TeamRole.prosthetist,
    )).valueOrNull!;
    await insertTestJob(db, id: 'j1', prosthetistId: m.id);
    await insertTestJob(db, id: 'j2', prosthetistId: m.id);

    await repo.setActive(m.id, isActive: false);

    final jobs = await db.select(db.jobs).get();
    expect(jobs.map((j) => j.prosthetistId), [m.id, m.id]);
    expect(await repo.watchJobCounts().first, {m.id: 2});
  });

  test('unknown id gives NotFoundFailure', () async {
    final result = await repo.rename('nope', 'X');
    expect(result, isA<Err<Object?>>());
    expect((result as Err).failure, isA<NotFoundFailure>());
  });

  test('watchAll emits after changes', () async {
    final stream = repo.watchAll();
    expect(stream.map((l) => l.length), emitsInOrder([0, 1]));
    await Future<void>.delayed(Duration.zero);
    await repo.create(fullName: 'Amine', role: TeamRole.prosthetist);
  });

  group('use cases', () {
    test('create validates the name', () async {
      final create = CreateTeamMember(repo);
      final empty = await create(fullName: '   ', role: TeamRole.prosthetist);
      expect(
        (empty as Err).failure,
        const ValidationFailure(
          field: 'fullName',
          code: ValidationCode.required,
        ),
      );
      final long = await create(
        fullName: 'x' * 121,
        role: TeamRole.prosthetist,
      );
      expect(
        ((long as Err).failure as ValidationFailure).code,
        ValidationCode.tooLong,
      );
      final ok = await create(
        fullName: '  Amine  ',
        role: TeamRole.prosthetist,
      );
      expect(ok.valueOrNull!.fullName, 'Amine');
    });

    test('renaming the operator updates the operator name', () async {
      final m = (await repo.create(
        fullName: 'Amine',
        role: TeamRole.prosthetist,
      )).valueOrNull!;
      await settings.setOperator(Operator(name: m.fullName, memberId: m.id));

      await RenameTeamMember(repo, settings)(m.id, 'Amine B.');

      final op = (await settings.load()).valueOrNull!.operator;
      expect(op, Operator(name: 'Amine B.', memberId: m.id));
    });

    test('deactivating the operator resets to the chief', () async {
      final m = (await repo.create(
        fullName: 'Amine',
        role: TeamRole.prosthetist,
      )).valueOrNull!;
      await settings.setOperator(Operator(name: m.fullName, memberId: m.id));

      await SetTeamMemberActive(repo, settings)(m.id, isActive: false);

      expect((await settings.load()).valueOrNull!.operator, Operator.chief);
    });

    test('deactivating another member keeps the operator', () async {
      final a = (await repo.create(
        fullName: 'Amine',
        role: TeamRole.prosthetist,
      )).valueOrNull!;
      final b = (await repo.create(
        fullName: 'Karim',
        role: TeamRole.prosthetist,
      )).valueOrNull!;
      await settings.setOperator(Operator(name: a.fullName, memberId: a.id));

      await SetTeamMemberActive(repo, settings)(b.id, isActive: false);

      expect(
        (await settings.load()).valueOrNull!.operator,
        Operator(name: 'Amine', memberId: a.id),
      );
    });
  });

  test('findSimilarMembers ignores accents, case and the Dr prefix', () async {
    await repo.create(
      fullName: 'Dr Hélène Brahimi',
      role: TeamRole.practitioner,
    );
    await repo.create(fullName: 'Hélène Brahimi', role: TeamRole.prosthetist);
    final members = (await repo.getAll()).valueOrNull!;

    final similar = findSimilarMembers(
      members,
      'helene brahimi',
      TeamRole.practitioner,
    );
    expect(similar.map((m) => m.fullName), ['Dr Hélène Brahimi']);
    expect(
      findSimilarMembers(
        members,
        'helene brahimi',
        TeamRole.practitioner,
        excludingId: similar.single.id,
      ),
      isEmpty,
    );
  });
}
