import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/horizontal_bar.dart';
import '../../../../core/widgets/kpi_card.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../shared/models/load_status.dart';
import '../../../jobs/domain/entities/job_list_item.dart';
import '../../../jobs/domain/entities/job_status.dart';
import '../../../jobs/domain/rules/overdue_rule.dart';
import '../../../jobs/presentation/job_labels.dart';
import '../../../jobs/presentation/job_routes.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../cubit/dashboard_cubit.dart';

/// "Tableau de bord" page.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Tableau de bord',
            subtitle:
                'Situation des dossiers actifs au '
                '${formatLocalDate(state.today)}. Cliquez sur un chiffre '
                'pour voir les dossiers.',
            actions: [
              FilledButton.icon(
                onPressed: () => context.go(JobRoutes.create),
                icon: const Icon(Icons.add),
                label: const Text('Nouveau dossier'),
              ),
            ],
          ),
          Expanded(
            child: switch (state.status) {
              LoadStatus.loading => const LoadingState(),
              LoadStatus.failure => const ErrorState(
                message: 'Impossible de calculer le tableau de bord.',
              ),
              LoadStatus.ready => _Content(
                summary: state.summary!,
                today: state.today,
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.summary, required this.today});

  final DashboardSummary summary;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    void open(String location) => context.go(location);
    final maxLoad = summary.workload.fold<int>(
      0,
      (max, w) => w.openCount > max ? w.openCount : max,
    );
    final kpis = [
      KpiCard(
        label: 'Dossiers actifs',
        value: '${summary.total}',
        onTap: () => open(JobRoutes.list),
      ),
      KpiCard(
        label: 'Reçus',
        value: '${summary.received}',
        color: AppColors.amber,
        onTap: () => open(JobRoutes.filtered(status: JobStatus.received)),
      ),
      KpiCard(
        label: 'En cours',
        value: '${summary.inProgress}',
        onTap: () => open(JobRoutes.filtered(status: JobStatus.inProgress)),
      ),
      KpiCard(
        label: 'Terminés',
        value: '${summary.completed}',
        color: AppColors.green,
        onTap: () => open(JobRoutes.filtered(status: JobStatus.completed)),
      ),
      KpiCard(
        label: 'En retard',
        value: '${summary.overdue}',
        color: AppColors.red,
        onTap: () => open(JobRoutes.filtered(overdueOnly: true)),
      ),
      KpiCard(
        label: 'À refaire',
        value: '${summary.rework}',
        color: AppColors.red,
        onTap: () => open(JobRoutes.filtered(reworkOnly: true)),
      ),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final (i, kpi) in kpis.indexed) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: kpi),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SectionCard(
                  title: 'Livraisons des 7 prochains jours',
                  child: _JobList(
                    items: summary.upcoming,
                    today: today,
                    empty: 'Aucune livraison prévue dans les 7 jours.',
                    showDelivery: true,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SectionCard(
                  title: 'Derniers dossiers créés',
                  child: _JobList(
                    items: summary.recent,
                    today: today,
                    empty: 'Aucun dossier pour le moment.',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Charge par prothésiste (dossiers non terminés)',
            child: summary.workload.isEmpty
                ? const Text(
                    'Aucun prothésiste actif. Ajoutez-en dans « Équipe ».',
                    style: TextStyle(color: AppColors.muted),
                  )
                : Column(
                    children: [
                      for (final w in summary.workload)
                        HorizontalBar(
                          label: w.name,
                          value: w.openCount,
                          max: maxLoad,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _JobList extends StatelessWidget {
  const _JobList({
    required this.items,
    required this.today,
    required this.empty,
    this.showDelivery = false,
  });

  final List<JobListItem> items;
  final LocalDate today;
  final String empty;
  final bool showDelivery;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Text(empty, style: const TextStyle(color: AppColors.muted));
    }
    return Column(
      children: [
        for (final item in items)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            onTap: () => context.go(JobRoutes.details(item.job.id)),
            title: Text(
              '${item.job.dossierNumber} – ${item.job.patientReference}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              showDelivery
                  ? 'Livraison ${formatLocalDate(item.job.expectedDeliveryDate)}'
                        ' · ${item.prosthetistName ?? '–'}'
                  : 'Reçu le ${formatLocalDate(item.job.receivedDate)}'
                        ' · ${item.prosthetistName ?? '–'}',
              style: TextStyle(
                color: OverdueRule.isOverdue(item.job, today)
                    ? AppColors.red
                    : AppColors.muted,
              ),
            ),
            trailing: StatusTag(
              label: item.job.status.label,
              tone: item.job.status.tone,
            ),
          ),
      ],
    );
  }
}
