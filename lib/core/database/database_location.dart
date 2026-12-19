import 'dart:io';

import 'package:path/path.dart' as p;

import '../errors/failures.dart';
import '../errors/result.dart';
import '../utils/app_paths.dart';

/// Where the SQLite database file lives (docs/ARCHITECTURE.md §10).
final class DatabaseLocation {
  const DatabaseLocation._(this.file);

  /// Name of the database file inside the application-data folder.
  static const String fileName = 'labo_ppa.sqlite';

  /// The database file.
  final File file;

  /// Resolves the database file inside [paths]' application-data folder.
  ///
  /// Fails if that folder is inside one of [forbiddenDirectories]
  /// (by default the installation folder and the system temp folder),
  /// because data there can be wiped by an update or a cleanup.
  static Result<DatabaseLocation> resolve(
    AppPaths paths, {
    List<Directory>? forbiddenDirectories,
  }) {
    final file = File(p.join(paths.supportDirectory.path, fileName));
    final forbidden = forbiddenDirectories ?? defaultForbiddenDirectories();
    for (final directory in forbidden) {
      if (_isSameOrWithin(directory.path, file.parent.path)) {
        return Result.failure(
          FileAccessFailure(
            'Refusing to store the database under ${directory.path}',
            path: file.path,
          ),
        );
      }
    }
    return Result.success(DatabaseLocation._(file));
  }

  /// Installation folder (next to the executable) and system temp folder.
  static List<Directory> defaultForbiddenDirectories() => [
    File(Platform.resolvedExecutable).parent,
    Directory.systemTemp,
  ];

  static bool _isSameOrWithin(String parent, String child) {
    final a = p.normalize(p.absolute(parent));
    final b = p.normalize(p.absolute(child));
    if (Platform.isWindows) {
      final la = a.toLowerCase();
      final lb = b.toLowerCase();
      return la == lb || p.isWithin(la, lb);
    }
    return a == b || p.isWithin(a, b);
  }
}
