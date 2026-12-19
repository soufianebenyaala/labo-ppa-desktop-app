import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../shared/models/load_status.dart';
import '../../../jobs/presentation/job_routes.dart';
import '../../domain/entities/history_event_type.dart';
import '../cubit/history_cubit.dart';
import '../history_labels.dart';

/// "Historique" page: every dossier event, newest first.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(
            title: 'Historique',
            subtitle:
                'Toutes les modifications des dossiers, archivés compris. '
                'Cliquez sur une ligne pour ouvrir le dossier.',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 12),
            child: _Filters(state: state),
          ),
          Expanded(child: _Body(state: state)),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.state});

  final HistoryState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HistoryCubit>();
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _OptionalDate(
          label: 'Du',
          value: state.query.from,
          onChanged: cubit.setFrom,
        ),
        _OptionalDate(
          label: 'Au',
          value: state.query.to,
          onChanged: cubit.setTo,
        ),
        SizedBox(
          width: 240,
          child: DropdownButtonFormField<HistoryEventType?>(
            initialValue: state.query.eventType,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Événement',
              isDense: true,
            ),
            items: [
              const DropdownMenuItem<HistoryEventType?>(
                child: Text('Tous les événements'),
              ),
              for (final type in HistoryEventType.values)
                DropdownMenuItem<HistoryEventType?>(
                  value: type,
                  child: Text(type.label),
                ),
            ],
            onChanged: cubit.setEventType,
          ),
        ),
        SizedBox(
          width: 180,
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'N° de dossier',
              isDense: true,
            ),
            onChanged: cubit.setDossierNumber,
          ),
        ),
        SizedBox(
          width: 180,
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'Opérateur',
              isDense: true,
            ),
            onChanged: cubit.setActorName,
          ),
        ),
      ],
    );
  }
}

class _OptionalDate extends StatelessWidget {
  const _OptionalDate({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final LocalDate? value;
  final ValueChanged<LocalDate?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      avatar: const Icon(Icons.calendar_today_outlined, size: 16),
      label: Text(
        value == null ? '$label : —' : '$label ${formatLocalDate(value!)}',
      ),
      onPressed: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: (value ?? LocalDate.fromDateTime(DateTime.now()))
              .toLocalMidnight(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          onChanged(LocalDate.fromDateTime(picked));
        }
      },
      onDeleted: value == null ? null : () => onChanged(null),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final HistoryState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HistoryCubit>();
    switch (state.status) {
      case LoadStatus.loading:
        return const LoadingState();
      case LoadStatus.failure:
        return ErrorState(message: state.errorMessage ?? '');
      case LoadStatus.ready when state.entries.isEmpty:
        return const EmptyState(
          icon: Icons.history,
          title: 'Aucun événement',
          message: 'Aucune modification ne correspond à ces filtres.',
        );
      case LoadStatus.ready:
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                clipBehavior: Clip.antiAlias,
                child: DataTable(
                  showCheckboxColumn: false,
                  headingRowColor: const WidgetStatePropertyAll(
                    AppColors.background,
                  ),
                  columns: const [
                    DataColumn(label: Text('Date')),
                    DataColumn(label: Text('Dossier')),
                    DataColumn(label: Text('Opérateur')),
                    DataColumn(label: Text('Modification')),
                  ],
                  rows: [
                    for (final entry in state.entries)
                      DataRow(
                        onSelectChanged: (_) =>
                            context.go(JobRoutes.details(entry.jobId)),
                        cells: [
                          DataCell(Text(formatDateTime(entry.occurredAt))),
                          DataCell(
                            Text(
                              entry.dossierNumber ?? '–',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          DataCell(Text(entry.actorName)),
                          DataCell(Text(entry.message)),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${state.total} événement(s) – page ${state.page + 1} '
                    'sur ${state.pageCount}',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    tooltip: 'Page précédente',
                    onPressed: state.hasPrevious ? cubit.previousPage : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: 'Page suivante',
                    onPressed: state.hasNext ? cubit.nextPage : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ],
          ),
        );
    }
  }
}
