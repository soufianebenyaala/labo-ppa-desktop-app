import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../../../history/domain/entities/history_entry.dart';
import '../../../history/domain/entities/history_query.dart';
import '../../../history/domain/repositories/history_repository.dart';
import '../../../jobs/domain/entities/job_filter.dart';
import '../../../jobs/domain/repositories/job_repository.dart';
import '../entities/report_data.dart';

/// Collects the dossiers (and, for "all", their history) of an export or
/// printed report. Current list filters are not applied, as in the
/// prototype; archived dossiers only when asked.
final class LoadReportData {
  const LoadReportData(this._jobs, this._history, this._clock);

  final JobRepository _jobs;
  final HistoryRepository _history;
  final Clock _clock;

  Future<Result<ReportData>> call(ExportScope scope) async {
    final today = LocalDate.today(_clock);
    try {
      final items = await _jobs
          .watchJobs(
            JobFilter(
              practitionerId: scope.practitionerId,
              archive: scope.includeArchived
                  ? ArchiveFilter.all
                  : ArchiveFilter.active,
            ),
            today: today,
          )
          .first;
      final sorted = [for (final (i, item) in items.indexed) (i, item)]
        ..sort((a, b) {
          final byDate = b.$2.job.receivedDate.compareTo(a.$2.job.receivedDate);
          return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
        });
      final history = <String, List<HistoryEntry>>{};
      if (!scope.isSinglePractitioner) {
        final ids = {for (final i in items) i.job.id};
        final page = await _history.loadPage(
          const HistoryQuery(),
          offset: 0,
          limit: 1 << 31,
        );
        if (page case Err(:final failure)) {
          return Result.failure(failure);
        }
        // Pages are newest first: read backwards for oldest first.
        for (final e in page.valueOrNull!.entries.reversed) {
          if (ids.contains(e.jobId)) {
            (history[e.jobId] ??= []).add(e);
          }
        }
      }
      return Result.success(
        ReportData(
          scope: scope,
          today: today,
          items: [for (final (_, item) in sorted) item],
          history: history,
        ),
      );
    } on Failure catch (failure) {
      return Result.failure(failure);
    } on Object catch (error, stackTrace) {
      return Result.failure(
        UnexpectedFailure(
          'Cannot load report data: $error',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }
}
