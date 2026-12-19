import '../../../../core/utils/local_date.dart';
import '../entities/job.dart';
import '../entities/job_status.dart';

/// A dossier is overdue when it is not completed and its expected delivery
/// date is before today (prototype L307). Rework does not matter. Archived
/// dossiers are never counted as overdue.
abstract final class OverdueRule {
  static bool isOverdue(Job job, LocalDate today) =>
      !job.isArchived &&
      job.status != JobStatus.completed &&
      job.expectedDeliveryDate.isBefore(today);
}
