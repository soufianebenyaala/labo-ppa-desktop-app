import '../../../../core/errors/result.dart';
import '../entities/database_info.dart';

/// Reads facts about the local database file.
abstract interface class DatabaseInfoRepository {
  Future<Result<DatabaseInfo>> load();
}
