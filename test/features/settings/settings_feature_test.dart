import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/constants/app_constants.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/database/database_location.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/errors/result.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/date_formatting.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/settings/data/database_info_repository_impl.dart';
import 'package:labo_ppa/features/settings/data/settings_repository_impl.dart';
import 'package:labo_ppa/features/settings/domain/entities/operator.dart';
import 'package:labo_ppa/features/settings/domain/usecases/select_operator.dart';
import 'package:labo_ppa/features/settings/presentation/cubit/operator_cubit.dart';
import 'package:labo_ppa/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:labo_ppa/features/settings/presentation/cubit/settings_state.dart';
import 'package:labo_ppa/features/team/data/team_repository_impl.dart';
import 'package:labo_ppa/features/team/domain/usecases/team_use_cases.dart';
import 'package:path/path.dart' as p;

import '../../helpers/fake_files.dart';
import '../../helpers/test_database.dart';
import '../../helpers/test_logger.dart';

void main() {
  final clock = FixedClock(DateTime.utc(2027, 1, 5));
  late AppDatabase db;
  late SettingsRepositoryImpl settings;
  late TeamRepositoryImpl team;

  setUp(() {
    db = createTestDatabase();
    settings = SettingsRepositoryImpl(db, silentLogger, clock);
    team = TeamRepositoryImpl(db, silentLogger, clock, SequentialIdGenerator());
  });
  tearDown(() => db.close());

  test('app version matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*([0-9.]+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(AppConstants.appVersion, version);
    // The MSIX package version is the same, with a fourth digit.
    final msix = RegExp(
      r'^\s+msix_version:\s*([0-9.]+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(msix, '$version.0');
    // No network capability in the package (offline application).
    expect(pubspec, isNot(contains('internetClient')));
  });

  test('formatFileSize uses French units', () async {
    await initializeAppDateFormatting();
    expect(formatFileSize(512), '512 octets');
    expect(formatFileSize(1536), '1,5 Ko');
    expect(formatFileSize(3 * 1024 * 1024), '3 Mo');
  });

  test('default backup folder is Documents\\Labo PPA\\Sauvegardes', () {
    final paths = AppPaths(
      supportDirectory: Directory('/data'),
      documentsDirectory: Directory('/docs'),
    );
    expect(
      paths.defaultBackupDirectory.path,
      p.join('/docs', 'Labo PPA', 'Sauvegardes'),
    );
    expect(
      AppPaths(supportDirectory: Directory('/data'))
          .defaultBackupDirectory
          .path,
      p.join('/data', 'backups'),
    );
  });

  group('SelectOperator', () {
    test('selects the chief, or an active member', () async {
      final select = SelectOperator(settings, team);
      final m = (await team.create(
        fullName: 'Amine',
        role: TeamRole.prosthetist,
      )).valueOrNull!;

      expect(
        (await select(m.id)).valueOrNull,
        Operator(name: 'Amine', memberId: m.id),
      );
      expect((await settings.load()).valueOrNull!.operator.memberId, m.id);

      expect((await select(null)).valueOrNull, Operator.chief);
    });

    test('refuses an inactive member', () async {
      final m = (await team.create(
        fullName: 'Amine',
        role: TeamRole.prosthetist,
      )).valueOrNull!;
      await team.setActive(m.id, isActive: false);

      final result = await SelectOperator(settings, team)(m.id);
      expect(
        ((result as Err).failure as ValidationFailure).code,
        ValidationCode.inactiveReference,
      );
      expect((await settings.load()).valueOrNull!.operator, Operator.chief);
    });
  });

  test('operator is kept after closing and reopening the database', () async {
    final dir = await Directory.systemTemp.createTemp('labo_ppa_op_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File(p.join(dir.path, 'labo_ppa.sqlite'));

    var fileDb = AppDatabase(NativeDatabase(file));
    final fileTeam = TeamRepositoryImpl(
      fileDb,
      silentLogger,
      clock,
      SequentialIdGenerator(),
    );
    final m = (await fileTeam.create(
      fullName: 'Amine',
      role: TeamRole.prosthetist,
    )).valueOrNull!;
    await SelectOperator(
      SettingsRepositoryImpl(fileDb, silentLogger, clock),
      fileTeam,
    )(m.id);
    await fileDb.close();

    fileDb = AppDatabase(NativeDatabase(file));
    final reloaded = await SettingsRepositoryImpl(
      fileDb,
      silentLogger,
      clock,
    ).load();
    expect(
      reloaded.valueOrNull!.operator,
      Operator(name: 'Amine', memberId: m.id),
    );
    await fileDb.close();
  });

  blocTest<OperatorCubit, OperatorState>(
    'OperatorCubit follows the operator and lists active members only',
    build: () => OperatorCubit(
      settings: settings,
      watchMembers: WatchTeamMembers(team),
      selectOperator: SelectOperator(settings, team),
    ),
    act: (cubit) async {
      final a = (await team.create(
        fullName: 'Amine',
        role: TeamRole.prosthetist,
      )).valueOrNull!;
      final b = (await team.create(
        fullName: 'Karim',
        role: TeamRole.practitioner,
      )).valueOrNull!;
      await team.setActive(b.id, isActive: false);
      cubit.start();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await cubit.select(a.id);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    verify: (cubit) {
      expect(cubit.state.activeMembers.map((m) => m.fullName), ['Amine']);
      expect(cubit.state.current.name, 'Amine');
    },
  );

  group('SettingsCubit', () {
    late FakeFileDialogs dialogs;
    late FakeFolderOpener folders;

    SettingsCubit build() {
      dialogs = FakeFileDialogs();
      folders = FakeFolderOpener();
      return SettingsCubit(
        settings: settings,
        databaseInfo: DatabaseInfoRepositoryImpl(
          db,
          AppPaths(supportDirectory: Directory('/data')),
          silentLogger,
        ),
        dialogs: dialogs,
        folders: folders,
        defaultBackupFolder: '/docs/Sauvegardes',
      );
    }

    blocTest<SettingsCubit, SettingsState>(
      'loads settings and database information',
      build: build,
      act: (cubit) async {
        cubit.start();
        await Future<void>.delayed(const Duration(milliseconds: 50));
      },
      verify: (cubit) {
        expect(cubit.state.settings!.defaultDeliveryDays, 7);
        expect(cubit.state.backupFolder, '/docs/Sauvegardes');
        expect(
          cubit.state.databaseInfo!.filePath,
          p.join('/data', DatabaseLocation.fileName),
        );
        expect(cubit.state.databaseInfo!.schemaVersion, 1);
        expect(cubit.state.databaseInfo!.jobCount, 0);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'saves values, refuses out-of-range ones, chooses and resets folder',
      build: build,
      act: (cubit) async {
        cubit.start();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(await cubit.setDefaultDeliveryDays(10), isTrue);
        expect(await cubit.setDefaultDeliveryDays(999), isFalse);
        dialogs.directoryToPick = '/mes/sauvegardes';
        await cubit.chooseBackupFolder();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(cubit.state.backupFolder, '/mes/sauvegardes');
        await cubit.openBackupFolder();
        await cubit.resetBackupFolder();
        await Future<void>.delayed(const Duration(milliseconds: 20));
      },
      verify: (cubit) {
        expect(cubit.state.settings!.defaultDeliveryDays, 10);
        expect(cubit.state.backupFolder, '/docs/Sauvegardes');
        expect(folders.opened, ['/mes/sauvegardes']);
      },
    );
  });
}
