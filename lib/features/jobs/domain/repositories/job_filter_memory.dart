import '../entities/job_filter.dart';

/// Remembers the last filters of the dossier list on this computer (not in
/// the database, so not in backups). Text searches are not remembered.
abstract interface class JobFilterMemory {
  /// Last saved filters, or `null` when none.
  JobFilter? load();

  Future<void> save(JobFilter filter);
}

/// [JobFilterMemory] kept in memory only (tests, or when the preferences
/// file cannot be used).
final class InMemoryJobFilterMemory implements JobFilterMemory {
  JobFilter? _filter;

  @override
  JobFilter? load() => _filter;

  @override
  Future<void> save(JobFilter filter) async => _filter = filter;
}
