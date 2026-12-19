import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/kpi_card.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../shared/models/load_status.dart';
import '../../domain/entities/statistics_query.dart';
import '../../domain/entities/statistics_report.dart';
import '../cubit/statistics_cubit.dart';
import '../widgets/count_bars.dart';
import '../widgets/type_matrix_table.dart';

/// "Statistiques" page (prototype L327–354, plus period and archive
/// options).
class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  static const Map<StatisticsPeriod, String> periodLabels = {
    StatisticsPeriod.all: 'Tout',
    StatisticsPeriod.thisMonth: 'Ce mois',
    StatisticsPeriod.thisQuarter: 'Ce trimestre',
    StatisticsPeriod.thisYear: 'Cette année',
    StatisticsPeriod.custom: 'Période…',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Statistiques',
          subtitle: 'Calculées sur la date de réception des dossiers.',
        ),
        const _QueryBar(),
        Expanded(
          child: BlocBuilder<StatisticsCubit, StatisticsState>(
            builder: (context, state) => switch (state.status) {
              LoadStatus.loading => const LoadingState(),
              LoadStatus.failure => const ErrorState(
                message: 'Impossible de calculer les statistiques.',
              ),
              LoadStatus.ready => _Report(report: state.report!),
            },
          ),
        ),
      ],
    );
  }
}

class _QueryBar extends StatelessWidget {
  const _QueryBar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StatisticsCubit, StatisticsState>(
      buildWhen: (a, b) => a.query != b.query,
      builder: (context, state) {
        final cubit = context.read<StatisticsCubit>();
        final query = state.query;
        return Padding(
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 16),
          child: Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SegmentedButton<StatisticsPeriod>(
                showSelectedIcon: false,
                segments: [
                  for (final e in StatisticsPage.periodLabels.entries)
                    ButtonSegment(value: e.key, label: Text(e.value)),
                ],
                selected: {query.period},
                onSelectionChanged: (s) => cubit.selectPeriod(s.single),
              ),
              if (query.period == StatisticsPeriod.custom) ...[
                SizedBox(
                  width: 170,
                  child: DateField(
                    label: 'Du',
                    value: query.from ?? state.today,
                    onChanged: (d) => cubit.setRange(from: d, to: query.to),
                  ),
                ),
                SizedBox(
                  width: 170,
                  child: DateField(
                    label: 'Au',
                    value: query.to ?? state.today,
                    onChanged: (d) => cubit.setRange(from: query.from, to: d),
                  ),
                ),
              ],
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(
                    value: query.includeArchived,
                    onChanged: (v) => cubit.setIncludeArchived(v ?? false),
                  ),
                  const Text('Inclure les dossiers archivés'),
                ],
              ),
              if (query.from != null || query.to != null)
                Text(
                  _rangeText(query.from, query.to),
                  style: const TextStyle(color: AppColors.muted),
                ),
            ],
          ),
        );
      },
    );
  }

  static String _rangeText(LocalDate? from, LocalDate? to) {
    String f(LocalDate d) =>
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    return 'Réception du ${from == null ? '…' : f(from)} '
        'au ${to == null ? '…' : f(to)}';
  }
}

class _Report extends StatelessWidget {
  const _Report({required this.report});

  final StatisticsReport report;

  @override
  Widget build(BuildContext context) {
    final r = report;
    final panels = <Widget>[
      _panel('Dossiers par prothésiste', CountBars(counts: r.byProsthetist)),
      _panel(
        'Cas en cours par prothésiste',
        CountBars(counts: r.inProgressByProsthetist),
      ),
      _panel(
        'Travaux livrés (terminés) par prothésiste',
        CountBars(counts: r.completedByProsthetist, color: AppColors.green),
      ),
      _panel(
        'Travaux à refaire par prothésiste',
        CountBars(counts: r.reworkByProsthetist, color: AppColors.red),
      ),
      _panel(
        'En retard par prothésiste',
        CountBars(counts: r.overdueByProsthetist, color: AppColors.red),
      ),
      _panel('Prothèses par type (sup + inf)', CountBars(counts: r.byType)),
      _panel('Dossiers par praticien', CountBars(counts: r.byPractitioner)),
      _panel(
        'Travaux à refaire par praticien',
        CountBars(counts: r.reworkByPractitioner, color: AppColors.red),
      ),
      _panel(
        'En retard par praticien',
        CountBars(counts: r.overdueByPractitioner, color: AppColors.red),
      ),
      _panel('Répartition par statut', CountBars(counts: r.byStatus)),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Kpis(report: r),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900 ? 2 : 1;
              return _Grid(columns: columns, children: panels);
            },
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Prothésiste par type de prothèse',
            child: TypeMatrixTable(matrix: r.matrix),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Motifs de reprise',
            child: r.reworkReasons.isEmpty
                ? const Text(
                    'Aucun travail à refaire.',
                    style: TextStyle(color: AppColors.muted),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final line in r.reworkReasons)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Text(_reasonText(line)),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  static Widget _panel(String title, Widget child) =>
      SectionCard(title: title, child: child);

  static String _reasonText(ReworkReasonLine line) {
    final who = [
      line.prosthetistName ?? '–',
      line.practitionerName ?? '–',
    ].join(', ');
    final reason = (line.reason == null || line.reason!.trim().isEmpty)
        ? 'motif non renseigné'
        : line.reason!;
    return '${line.dossierNumber} – $reason ($who)';
  }
}

class _Kpis extends StatelessWidget {
  const _Kpis({required this.report});

  final StatisticsReport report;

  @override
  Widget build(BuildContext context) {
    final kpis = [
      KpiCard(label: 'Dossiers au total', value: '${report.total}'),
      KpiCard(label: 'Cas en cours', value: '${report.inProgress}'),
      KpiCard(
        label: 'Travaux terminés (livrés)',
        value: '${report.completed}',
        color: AppColors.green,
      ),
      KpiCard(
        label: 'Travaux à refaire (${report.rework})',
        value: '${report.reworkPercent} %',
        color: AppColors.red,
      ),
      KpiCard(
        label: 'En retard',
        value: '${report.overdue}',
        color: AppColors.red,
      ),
    ];
    return Row(
      children: [
        for (final (i, kpi) in kpis.indexed) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(child: kpi),
        ],
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      if (rows.isNotEmpty) {
        rows.add(const SizedBox(height: 16));
      }
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) const SizedBox(width: 16),
                Expanded(
                  child: i + c < children.length
                      ? children[i + c]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
