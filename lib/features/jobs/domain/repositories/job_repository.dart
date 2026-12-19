import '../../../../core/errors/result.dart';
import '../../../../core/utils/local_date.dart';
import '../../../history/domain/entities/history_entry_draft.dart';
import '../../../settings/domain/entities/operator.dart';
import '../entities/job.dart';
import '../entities/job_draft.dart';
import '../entities/job_filter.dart';
import '../entities/job_list_item.dart';

/// Persistence of dossiers. There is deliberately no delete (Q1).
///
/// Every write stores the dossier and its history entries in one
/// transaction: if either fails, nothing is saved.
abstract interface class JobRepository {
  /// Dossiers matching [filter], newest reception first, then every
  /// change. [today] decides what is overdue.
  Stream<List<JobListItem>> watchJobs(
    JobFilter filter, {
    required LocalDate today,
  });

  /// One dossier (archived included), or `null` if it does not exist.
  Stream<JobListItem?> watchById(String id);

  Future<Result<JobListItem>> getById(String id);

  /// Next automatic number `PPA-NNNN`.
  Future<Result<String>> nextDossierNumber();

  /// Whether [number] is already used (case-insensitive), ignoring
  /// [excludingId].
  Future<Result<bool>> dossierNumberExists(
    String number, {
    String? excludingId,
  });

  /// Creates a dossier. A duplicate number fails with
  /// `DuplicateDossierNumberFailure`.
  Future<Result<Job>> create(
    JobDraft draft, {
    required HistoryEntryDraft creation,
    required Operator actor,
  });

  Future<Result<Job>> update(
    String id,
    JobDraft draft, {
    required List<HistoryEntryDraft> changes,
    required Operator actor,
  });

  /// Archives or restores a dossier, with its history entry.
  Future<Result<Job>> setArchived(
    String id, {
    required bool archived,
    required HistoryEntryDraft entry,
    required Operator actor,
  });
}
