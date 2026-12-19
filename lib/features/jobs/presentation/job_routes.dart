import '../../../app/router/app_destination.dart';
import '../domain/entities/job_filter.dart';
import '../domain/entities/job_status.dart';

/// Paths of the dossier pages, and the list filter carried in the query
/// string (team page and dashboard drill-down).
abstract final class JobRoutes {
  static final String list = AppDestination.jobs.path;
  static final String create = '$list/new';

  /// "Importer depuis Excel".
  static final String import = '$list/import';

  static String details(String id) => '$list/$id';
  static String edit(String id) => '$list/$id/edit';

  /// List filtered on a team member, archived dossiers included.
  static String forMember(String memberId) => '$list?member=$memberId';

  /// List with a status, rework or overdue filter.
  static String filtered({
    JobStatus? status,
    bool reworkOnly = false,
    bool overdueOnly = false,
  }) {
    final query = {
      if (status != null) 'status': status.code,
      if (reworkOnly) 'rework': 'only',
      if (overdueOnly) 'overdue': '1',
    };
    return Uri(
      path: list,
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  /// Initial list filter from the query string.
  static JobFilter filterFrom(Map<String, String> query) {
    final member = query['member'];
    final status = query['status'];
    return JobFilter(
      memberId: member,
      archive: member == null ? ArchiveFilter.active : ArchiveFilter.all,
      status: JobStatus.values.where((s) => s.code == status).firstOrNull,
      rework: query['rework'] == 'only' ? ReworkFilter.only : ReworkFilter.all,
      overdueOnly: query['overdue'] == '1',
    );
  }
}
