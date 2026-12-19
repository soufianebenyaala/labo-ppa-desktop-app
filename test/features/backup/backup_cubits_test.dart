import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/backup/data/backup_files.dart';
import 'package:labo_ppa/features/backup/data/backup_repository_impl.dart';
import 'package:labo_ppa/features/backup/domain/entities/backup_preview.dart';
import 'package:labo_ppa/features/backup/domain/usecases/backup_use_cases.dart';
import 'package:labo_ppa/features/backup/presentation/cubit/backup_status_cubit.dart';
import 'package:labo_ppa/features/backup/presentation/cubit/restore_cubit.dart';
import 'package:labo_ppa/features/jobs/data/job_repository_impl.dart';
import 'package:labo_ppa/features/jobs/domain/usecases/job_use_cases.dart';
import 'package:labo_ppa/features/settings/data/settings_repository_impl.dart';
import 'package:labo_ppa/features/team/data/team_repository_impl.dart';
import 'package:path/path.dart' as p;

import '../../helpers/fake_files.dart';
import '../../helpers/job_fixtures.dart';
import '../../helpers/test_database.dart';
import '../../helpers/test_logger.dart';

void main() {
  late Directory temp;
  late AppDatabase db;
  late BackupRepositoryImpl backups;
  late SettingsRepositoryImpl settings;
  late BackupFolderResolver folder;
  late CreateJob createJob;
  final clock = FixedClock(DateTime.utc(2027, 1, 5, 17, 2));

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('labo_ppa_cubits_');
    db = createTestDatabase();
    backups = BackupRepositoryImpl(
      db,
      AppPaths(supportDirectory: temp),
      silentLogger,
      clock,
      SequentialIdGenerator('b'),
    );
    settings = SettingsRepositoryImpl(db, silentLogger, clock);
    folder = BackupFolderResolver(settings, p.join(temp.path, 'out'));
    final jobs = JobRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator('j'),
    );
    final team = TeamRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator('m'),
    );
    createJob = CreateJob(jobs, team, settings);
  });
  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 300));

  group('BackupStatusCubit', () {
    BackupStatusCubit build() => BackupStatusCubit(
      settings: settings,
      backups: backups,
      createBackup: CreateManualBackup(
        backups,
        settings,
        folder,
        clock,
        BackupFiles.manualName,
      ),
      writeDailyCopy: WriteDailyCopy(backups, settings, folder, clock),
      debounce: const Duration(milliseconds: 10),
    );

    test('writes the daily copy at start and after changes', () async {
      final cubit = build()..start();
      await settle();
      await cubit.writeDailyCopy(); // waits for the copy in progress
      final daily = File(
        p.join(temp.path, 'out', 'labo-ppa-copie-2027-01-05.json'),
      );
      expect(daily.existsSync(), isTrue);
      final before = daily.readAsStringSync();

      await createJob(testDraft());
      await settle();
      expect(daily.readAsStringSync(), isNot(before));
      expect(daily.readAsStringSync(), contains('PPA-0001'));
      expect(cubit.state.dailyCopyError, isNull);
      await cubit.close();
    });

    test('a failing copy is reported, then cleared on retry', () async {
      // A file where the folder should be.
      final blocker = File(p.join(temp.path, 'blocked'))..writeAsStringSync('');
      await settings.setBackupFolder(blocker.path);
      final cubit = build()..start();
      await settle();
      expect(cubit.state.dailyCopyError, isNotNull);

      await settings.setBackupFolder(null);
      await cubit.writeDailyCopy();
      expect(cubit.state.dailyCopyError, isNull);
      await cubit.close();
    });

    test('"Sauvegarder" writes a file and records the time', () async {
      final cubit = build()..start();
      await settle();
      await cubit.backupNow();
      await settle();
      expect(cubit.state.notice!.isError, isFalse);
      expect(cubit.state.notice!.message, contains('sauvegarde-labo-ppa-'));
      expect(cubit.state.lastBackupAt, clock.now());
      await cubit.close();
    });
  });

  group('RestoreCubit', () {
    late FakeFileDialogs dialogs;
    RestoreCubit build() => RestoreCubit(
      dialogs: dialogs,
      inspect: InspectBackupFile(backups),
      apply: ApplyBackup(backups, settings, folder),
      folder: folder,
    );
    setUp(() => dialogs = FakeFileDialogs());

    test('cancelled dialog changes nothing', () async {
      final cubit = build();
      await cubit.chooseFile();
      expect(cubit.state, const RestoreState());
      await cubit.close();
    });

    test('invalid file gives a French message and stays on step 1', () async {
      final bad = File(p.join(temp.path, 'bad.json'))..writeAsStringSync('[]');
      dialogs.fileToPick = bad.path;
      final cubit = build();
      await cubit.chooseFile();
      expect(cubit.state.step, RestoreStep.choose);
      expect(cubit.state.errorMessage, contains('sauvegarde'));
      await cubit.close();
    });

    test('preview then merge of a prototype file', () async {
      final file = p.join(temp.path, 'old.json');
      await File('test/fixtures/prototype_backup.json').copy(file);
      dialogs.fileToPick = file;
      final cubit = build();
      await cubit.chooseFile();
      expect(cubit.state.step, RestoreStep.preview);
      expect(cubit.state.preview!.format, BackupFormat.legacyPrototype);

      await cubit.apply(replace: false);
      expect(cubit.state.step, RestoreStep.done);
      expect(cubit.state.replaced, isFalse);
      expect(cubit.state.report!.jobCount, 3);
      expect(File(cubit.state.report!.safetyCopyPath).existsSync(), isTrue);
      expect(await db.select(db.jobs).get(), hasLength(3));
      await cubit.close();
    });

    test('replace', () async {
      await createJob(testDraft(number: 'PPA-0100', patient: 'ZZ'));
      final file = p.join(temp.path, 'old.json');
      await File('test/fixtures/prototype_backup.json').copy(file);
      dialogs.fileToPick = file;
      final cubit = build();
      await cubit.chooseFile();
      await cubit.apply(replace: true);
      expect(cubit.state.step, RestoreStep.done);
      expect(cubit.state.replaced, isTrue);
      expect(cubit.state.report!.databaseCopyPath, isNotNull);
      final numbers = (await db.select(db.jobs).get()).map(
        (j) => j.dossierNumber,
      );
      expect(numbers, isNot(contains('PPA-0100')));
      expect(numbers, hasLength(3));
      await cubit.close();
    });
  });
}
