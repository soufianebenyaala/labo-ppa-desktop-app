import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/database/seed.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/errors/result.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/prosthesis_types/data/prosthesis_type_repository_impl.dart';
import 'package:labo_ppa/features/prosthesis_types/domain/entities/prosthesis_type.dart';
import 'package:labo_ppa/features/prosthesis_types/domain/rules/prosthesis_type_rules.dart';
import 'package:labo_ppa/features/prosthesis_types/domain/usecases/prosthesis_type_use_cases.dart';

import '../../helpers/test_database.dart';
import '../../helpers/test_logger.dart';

void main() {
  late AppDatabase db;
  late ProsthesisTypeRepositoryImpl repo;

  setUp(() {
    db = createTestDatabase();
    repo = ProsthesisTypeRepositoryImpl(
      db,
      silentLogger,
      FixedClock(DateTime.utc(2027, 1, 5)),
      SequentialIdGenerator('t'),
    );
  });
  tearDown(() => db.close());

  Future<List<String>> labels() async =>
      (await repo.getAll()).valueOrNull!.map((t) => t.label).toList();

  test('starts with the six seeded types in order', () async {
    expect(await labels(), initialProsthesisTypes);
  });

  test(
    'new type goes last; duplicates are refused ignoring accents/case',
    () async {
      final created = await CreateProsthesisType(repo)('Gouttière');
      expect(created.valueOrNull!.sortOrder, 6);
      expect((await labels()).last, 'Gouttière');

      final dup = await CreateProsthesisType(repo)('  ppa RESINE ');
      expect(
        ((dup as Err).failure as ValidationFailure).code,
        ValidationCode.duplicate,
      );
    },
  );

  test('rename validates and allows same label on the same type', () async {
    final first = (await repo.getAll()).valueOrNull!.first;
    final same = await RenameProsthesisType(repo)(first.id, 'PPA Résine');
    expect(same.valueOrNull!.label, 'PPA Résine');

    final clash = await RenameProsthesisType(repo)(first.id, 'Rebasage');
    expect(
      ((clash as Err).failure as ValidationFailure).code,
      ValidationCode.duplicate,
    );
    final empty = await RenameProsthesisType(repo)(first.id, ' ');
    expect(
      ((empty as Err).failure as ValidationFailure).code,
      ValidationCode.required,
    );
  });

  test('renaming a type keeps the label stored on existing dossiers', () async {
    final first = (await repo.getAll()).valueOrNull!.first;
    await insertTestJob(
      db,
      id: 'j1',
      upperTypeId: first.id,
      upperTypeLabel: first.label,
    );

    await repo.rename(first.id, 'Résine (nouveau nom)');

    final job = await db.select(db.jobs).getSingle();
    expect(job.upperTypeLabel, first.label);
    expect(await repo.watchUsageCounts().first, {first.id: 1});
  });

  test('move reorders and ignores moves past the edges', () async {
    final types = (await repo.getAll()).valueOrNull!;
    await MoveProsthesisType(repo)(types[1].id, -1);
    expect((await labels()).take(2), [types[1].label, types[0].label]);

    await MoveProsthesisType(repo)(types[1].id, -1);
    expect((await labels()).first, types[1].label);

    final moved = await repo.move('missing', 1);
    expect((moved as Err).failure, isA<NotFoundFailure>());
  });

  test('deactivated types are filtered from active lists', () async {
    final first = (await repo.getAll()).valueOrNull!.first;
    await SetProsthesisTypeActive(repo)(first.id, isActive: false);
    final active = (await repo.getAll(isActive: true)).valueOrNull!;
    expect(active.map((t) => t.id), isNot(contains(first.id)));
  });

  group('buildTypeOptions', () {
    const types = [
      ProsthesisType(id: 'a', label: 'A', isActive: true, sortOrder: 0),
      ProsthesisType(id: 'b', label: 'B', isActive: false, sortOrder: 1),
    ];

    test('lists only active types', () {
      expect(buildTypeOptions(types), [
        const TypeOption(typeId: 'a', label: 'A'),
      ]);
    });

    test('keeps the current label of an inactive or renamed type', () {
      expect(
        buildTypeOptions(types, currentTypeId: 'b', currentLabel: 'B'),
        contains(const TypeOption(typeId: 'b', label: 'B', isHistorical: true)),
      );
      expect(
        buildTypeOptions(types, currentTypeId: 'a', currentLabel: 'Old A'),
        contains(
          const TypeOption(typeId: 'a', label: 'Old A', isHistorical: true),
        ),
      );
      expect(buildTypeOptions(types, currentTypeId: 'a', currentLabel: 'A'), [
        const TypeOption(typeId: 'a', label: 'A'),
      ]);
    });
  });
}
