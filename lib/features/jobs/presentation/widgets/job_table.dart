import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../domain/entities/job_list_item.dart';
import '../../domain/rules/overdue_rule.dart';
import '../../domain/rules/prosthesis_description.dart';
import '../cubit/job_list_state.dart';
import '../job_labels.dart';

/// Dossier table with the prototype's columns. Rows open with a click or
/// Enter.
class JobTable extends StatelessWidget {
  const JobTable({
    required this.items,
    required this.today,
    required this.sortColumn,
    required this.sortAscending,
    required this.onSort,
    required this.onOpen,
    super.key,
  });

  final List<JobListItem> items;
  final LocalDate today;
  final JobSortColumn sortColumn;
  final bool sortAscending;
  final ValueChanged<JobSortColumn> onSort;
  final ValueChanged<JobListItem> onOpen;

  static const _sortable = {
    0: JobSortColumn.number,
    1: JobSortColumn.patient,
    6: JobSortColumn.receivedDate,
    7: JobSortColumn.expectedDeliveryDate,
  };

  @override
  Widget build(BuildContext context) {
    DataColumn column(String label, int index) => DataColumn(
      label: Text(label),
      onSort: _sortable.containsKey(index)
          ? (_, _) => onSort(_sortable[index]!)
          : null,
    );
    final sortIndex = _sortable.entries
        .firstWhere((e) => e.value == sortColumn)
        .key;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 1000),
          child: DataTable(
            showCheckboxColumn: false,
            sortColumnIndex: sortIndex,
            sortAscending: sortAscending,
            headingRowColor: const WidgetStatePropertyAll(AppColors.background),
            dataRowMinHeight: 52,
            dataRowMaxHeight: 72,
            columns: [
              column('N°', 0),
              column('Patient', 1),
              column('Prothèse (dents)', 2),
              column('Praticien', 3),
              column('Prothésiste', 4),
              column('Statut', 5),
              column('Réception', 6),
              column('Livraison prévue', 7),
            ],
            rows: [for (final item in items) _row(item)],
          ),
        ),
      ),
    );
  }

  DataRow _row(JobListItem item) {
    final job = item.job;
    final late = OverdueRule.isOverdue(job, today);
    final description = ProsthesisDescription.lines(
      job.upper,
      job.lower,
    ).join('\n');
    return DataRow(
      onSelectChanged: (_) => onOpen(item),
      cells: [
        DataCell(
          Text(
            job.dossierNumber,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        DataCell(Text(job.patientReference)),
        DataCell(Text(description)),
        DataCell(Text(item.practitionerName ?? '–')),
        DataCell(Text(item.prosthetistName ?? '–')),
        DataCell(
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              StatusTag(label: job.status.label, tone: job.status.tone),
              if (job.needsRework)
                const StatusTag(label: 'À refaire', tone: TagTone.red),
              if (job.isArchived)
                const StatusTag(label: 'Archivé', tone: TagTone.amber),
            ],
          ),
        ),
        DataCell(Text(formatLocalDate(job.receivedDate))),
        DataCell(
          Text(
            late
                ? '${formatLocalDate(job.expectedDeliveryDate)} (en retard)'
                : formatLocalDate(job.expectedDeliveryDate),
            style: late
                ? const TextStyle(
                    color: AppColors.red,
                    fontWeight: FontWeight.w600,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
