import '../../../../core/errors/result.dart';
import '../entities/history_entry.dart';
import '../entities/history_query.dart';

/// Read access to the dossier history. There is deliberately no update or
/// delete: entries are only written together with the change they
/// describe (see the jobs data layer).
abstract interface class HistoryRepository {
  /// Entries of one dossier, newest first, then every change.
  Stream<List<HistoryEntry>> watchForJob(String jobId);

  /// One page of the global history, newest first.
  Future<Result<HistoryPage>> loadPage(
    HistoryQuery query, {
    required int offset,
    required int limit,
  });

  /// Emits whenever history rows are added (to refresh pages).
  Stream<void> watchChanges();
}
