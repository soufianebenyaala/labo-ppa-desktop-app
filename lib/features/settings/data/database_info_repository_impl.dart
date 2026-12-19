import 'dart:io';

import 'package:logger/logger.dart';
import 'package:path/path.dart' as p;

import '../../../core/database/app_database.dart';
import '../../../core/database/database_guard.dart';
import '../../../core/database/database_location.dart';
import '../../../core/errors/result.dart';
import '../../../core/utils/app_paths.dart';
import '../domain/entities/database_info.dart';
import '../domain/repositories/database_info_repository.dart';

/// [DatabaseInfoRepository] reading the file next to [AppPaths].
final class DatabaseInfoRepositoryImpl implements DatabaseInfoRepository {
  DatabaseInfoRepositoryImpl(this._db, this._paths, this._logger);

  final AppDatabase _db;
  final AppPaths _paths;
  final Logger _logger;

  @override
  Future<Result<DatabaseInfo>> load() =>
      guardDatabase(_logger, 'read database info', () async {
        final path = p.join(
          _paths.supportDirectory.path,
          DatabaseLocation.fileName,
        );
        final count = await _db
            .customSelect('SELECT COUNT(*) AS n FROM jobs')
            .getSingle();
        return DatabaseInfo(
          filePath: path,
          sizeBytes: _size(path) + _size('$path-wal'),
          schemaVersion: _db.schemaVersion,
          jobCount: count.read<int>('n'),
        );
      });

  static int _size(String path) {
    final file = File(path);
    return file.existsSync() ? file.lengthSync() : 0;
  }
}
