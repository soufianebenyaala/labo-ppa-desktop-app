import '../../../../core/utils/local_date.dart';
import '../../../jobs/domain/entities/job.dart';
import '../../../jobs/domain/entities/job_status.dart';
import '../../../jobs/domain/rules/overdue_rule.dart';
import '../entities/report_data.dart';

/// Titles and file names of exports, as in the prototype (L507–519).
abstract final class ReportTexts {
  static const String labTitle = 'Laboratoire PPA – Suivi des travaux';

  static String title(ReportData data) =>
      data.scope.practitionerName ?? labTitle;

  /// "Situation au 15/03/2027 : 4 dossiers – 2 reçu(s), 1 en cours,
  /// 1 terminé(s) – 1 en retard, 0 à refaire".
  static String subtitle(ReportData data) {
    final jobs = data.items.map((i) => i.job).toList();
    int count(bool Function(Job) test) => jobs.where(test).length;
    final n = jobs.length;
    final prefix = data.scope.isSinglePractitioner ? 'Laboratoire PPA – ' : '';
    return '${prefix}Situation au ${formatDay(data.today)} : $n '
        'dossier${n > 1 ? 's' : ''} – '
        '${count((j) => j.status == JobStatus.received)} reçu(s), '
        '${count((j) => j.status == JobStatus.inProgress)} en cours, '
        '${count((j) => j.status == JobStatus.completed)} terminé(s) – '
        '${count((j) => OverdueRule.isOverdue(j, data.today))} en retard, '
        '${count((j) => j.needsRework)} à refaire';
  }

  /// `dossiers labo PPA 2027-03-15` or `dossiers Dr B 2027-03-15`, without
  /// characters Windows refuses in file names.
  static String fileBaseName(ExportScope scope, LocalDate today) =>
      'dossiers ${scope.practitionerName ?? 'labo PPA'} ${today.toIsoString()}'
          .replaceAll(RegExp(r'[^\p{L}\p{N} ._-]', unicode: true), '');

  static String formatDay(LocalDate d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';
}
