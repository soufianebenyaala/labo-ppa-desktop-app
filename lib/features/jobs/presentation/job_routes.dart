import '../../../app/router/app_destination.dart';

/// Paths of the dossier pages.
abstract final class JobRoutes {
  static final String list = AppDestination.jobs.path;
  static final String create = '$list/new';

  static String details(String id) => '$list/$id';
  static String edit(String id) => '$list/$id/edit';

  /// List filtered on a team member (team page "Voir les dossiers").
  static String forMember(String memberId) => '$list?member=$memberId';
}
