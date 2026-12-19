import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/database_preflight.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/utils/app_logger.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory temp;
  late File file;
  final logger = createAppLogger(level: Level.off);

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('labo_ppa_preflight_');
    file = File(p.join(temp.path, 'labo_ppa.sqlite'));
  });

  tearDown(() => temp.delete(recursive: true));

  void createDatabase({required int version, String note = 'données'}) {
    final db = sqlite3.open(file.path)
      ..execute('PRAGMA journal_mode = WAL')
      ..execute('CREATE TABLE notes (text TEXT)')
      ..execute('INSERT INTO notes VALUES (?)', [note])
      ..userVersion = version;
    db.close();
  }

  test('accepts a missing file (first start)', () {
    final result = prepareDatabaseFile(file, targetVersion: 1, logger: logger);

    expect(result.isSuccess, isTrue);
    expect(file.existsSync(), isFalse);
  });

  test('accepts a file already at the current version without copying', () {
    createDatabase(version: 1);

    final result = prepareDatabaseFile(file, targetVersion: 1, logger: logger);

    expect(result.isSuccess, isTrue);
    expect(File(beforeUpgradeCopyPath(file, 1)).existsSync(), isFalse);
  });

  test('copies an older database before upgrading it', () {
    createDatabase(version: 1, note: 'avant migration');

    final result = prepareDatabaseFile(file, targetVersion: 2, logger: logger);

    expect(result.isSuccess, isTrue);
    final copy = File(beforeUpgradeCopyPath(file, 2));
    expect(p.basename(copy.path), 'labo_ppa.before-v2.sqlite');
    final reopened = sqlite3.open(copy.path);
    addTearDown(reopened.close);
    expect(
      reopened.select('SELECT text FROM notes').single['text'],
      'avant migration',
    );
    expect(reopened.userVersion, 1);
  });

  test('refuses a database written by a newer version, untouched', () {
    createDatabase(version: 3);
    final before = file.readAsBytesSync();

    final result = prepareDatabaseFile(file, targetVersion: 1, logger: logger);

    expect(
      result.failureOrNull,
      const IncompatibleDatabaseVersionFailure(
        foundVersion: 3,
        supportedVersion: 1,
      ),
    );
    expect(file.readAsBytesSync(), before);
  });

  test('reports an unreadable file as a database failure', () {
    file.writeAsBytesSync(List<int>.filled(4096, 7));

    final result = prepareDatabaseFile(file, targetVersion: 1, logger: logger);

    expect(result.failureOrNull, isA<DatabaseFailure>());
  });
}
