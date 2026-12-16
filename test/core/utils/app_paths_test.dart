import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/utils/app_logger.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('labo_ppa_paths_');
  });

  tearDown(() async {
    await temp.delete(recursive: true);
  });

  test('creates the support and logs folders', () async {
    final paths = AppPaths(
      supportDirectory: Directory(p.join(temp.path, 'Labo PPA')),
    );

    await paths.ensureCreated();

    expect(paths.supportDirectory.existsSync(), isTrue);
    expect(paths.logsDirectory.existsSync(), isTrue);
    expect(
      p.isWithin(paths.supportDirectory.path, paths.logsDirectory.path),
      isTrue,
    );
  });

  test('logger writes to the log folder', () async {
    final paths = AppPaths(supportDirectory: temp);
    await paths.ensureCreated();
    final logger = createAppLogger(logDirectory: paths.logsDirectory);

    logger.e('test error', error: StateError('boom'));
    await logger.close();

    final log = File(currentLogFilePath(paths.logsDirectory));
    expect(log.existsSync(), isTrue);
    expect(await log.readAsString(), contains('test error'));
  });
}
