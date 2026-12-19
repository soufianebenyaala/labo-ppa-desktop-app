import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/database_location.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/errors/result.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:path/path.dart' as p;

void main() {
  final appData = Directory(
    p.join('C:', 'Users', 'lab', 'AppData', 'Labo PPA'),
  );

  test('places labo_ppa.sqlite in the application-data folder', () {
    final result = DatabaseLocation.resolve(
      AppPaths(supportDirectory: appData),
      forbiddenDirectories: [Directory(p.join('C:', 'Program Files'))],
    );

    final location = (result as Success<DatabaseLocation>).value;
    expect(location.file.path, p.join(appData.path, 'labo_ppa.sqlite'));
  });

  test('refuses a folder inside a forbidden directory', () {
    final install = Directory(p.join('C:', 'Program Files', 'Labo PPA'));

    final result = DatabaseLocation.resolve(
      AppPaths(supportDirectory: Directory(p.join(install.path, 'data'))),
      forbiddenDirectories: [install],
    );

    expect(result.failureOrNull, isA<FileAccessFailure>());
  });

  test('refuses the forbidden directory itself', () {
    final temp = Directory(p.join('C:', 'Temp'));

    final result = DatabaseLocation.resolve(
      AppPaths(supportDirectory: temp),
      forbiddenDirectories: [temp],
    );

    expect(result.isFailure, isTrue);
  });

  test('does not confuse sibling folders with similar names', () {
    final result = DatabaseLocation.resolve(
      AppPaths(supportDirectory: Directory(p.join('C:', 'Temp2', 'Labo'))),
      forbiddenDirectories: [Directory(p.join('C:', 'Temp'))],
    );

    expect(result.isSuccess, isTrue);
  });

  test('default forbidden folders are the install and temp folders', () {
    final defaults = DatabaseLocation.defaultForbiddenDirectories()
        .map((d) => d.path)
        .toList();

    expect(defaults, contains(File(Platform.resolvedExecutable).parent.path));
    expect(defaults, contains(Directory.systemTemp.path));
  });
}
