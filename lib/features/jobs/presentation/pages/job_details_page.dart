import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../shared/models/load_status.dart';
import '../../../history/presentation/widgets/history_timeline.dart';
import '../../domain/entities/job_list_item.dart';
import '../../domain/rules/overdue_rule.dart';
import '../../domain/rules/prosthesis_description.dart';
import '../cubit/job_details_cubit.dart';
import '../job_labels.dart';
import '../job_routes.dart';

/// Read view of a dossier with its history.
class JobDetailsPage extends StatelessWidget {
  const JobDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<JobDetailsCubit, JobDetailsState>(
      listenWhen: (a, b) => b.notice != null && a.notice != b.notice,
      listener: (context, state) => showAppSnackBar(
        context,
        state.notice!.message,
        isError: state.notice!.isError,
      ),
      builder: (context, state) {
        final item = state.item;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: item == null
                  ? 'Dossier'
                  : 'Dossier ${item.job.dossierNumber}',
              subtitle: item?.job.isArchived ?? false
                  ? 'Dossier archivé : il n’apparaît plus dans la liste '
                        'normale, le tableau de bord ni les statistiques.'
                  : null,
              actions: [
                TextButton.icon(
                  onPressed: () => context.go(JobRoutes.list),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Retour à la liste'),
                ),
                if (item != null) ...[
                  OutlinedButton.icon(
                    onPressed: () => _toggleArchive(context, item),
                    icon: Icon(
                      item.job.isArchived
                          ? Icons.unarchive_outlined
                          : Icons.archive_outlined,
                    ),
                    label: Text(
                      item.job.isArchived ? 'Désarchiver' : 'Archiver',
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => context.go(JobRoutes.edit(item.job.id)),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Modifier'),
                  ),
                ],
              ],
            ),
            Expanded(
              child: switch (state.status) {
                LoadStatus.loading => const LoadingState(),
                LoadStatus.failure => const ErrorState(
                  message: 'Impossible de charger ce dossier.',
                ),
                LoadStatus.ready when item == null => const EmptyState(
                  icon: Icons.search_off,
                  title: 'Dossier introuvable',
                  message: 'Ce dossier n’existe pas.',
                ),
                LoadStatus.ready => _Content(item: item!, state: state),
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _toggleArchive(BuildContext context, JobListItem item) async {
    final cubit = context.read<JobDetailsCubit>();
    final archive = !item.job.isArchived;
    final confirmed = await showConfirmDialog(
      context,
      title: archive
          ? 'Archiver le dossier ${item.job.dossierNumber} ?'
          : 'Désarchiver le dossier ${item.job.dossierNumber} ?',
      message: archive
          ? 'Le dossier ne sera plus affiché dans la liste normale, le '
                'tableau de bord ni les statistiques. Il n’est pas supprimé : '
                'vous le retrouverez avec le filtre « Dossiers archivés ».'
          : 'Le dossier reviendra dans la liste des dossiers actifs.',
      confirmLabel: archive ? 'Archiver' : 'Désarchiver',
    );
    if (confirmed) {
      await cubit.setArchived(archived: archive);
    }
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.item, required this.state});

  final JobListItem item;
  final JobDetailsState state;

  @override
  Widget build(BuildContext context) {
    final job = item.job;
    final late = OverdueRule.isOverdue(job, state.today);
    final prosthesis = ProsthesisDescription.lines(job.upper, job.lower);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: SectionCard(
              title: 'Informations',
              trailing: Wrap(
                spacing: 6,
                children: [
                  StatusTag(label: job.status.label, tone: job.status.tone),
                  if (job.needsRework)
                    const StatusTag(label: 'À refaire', tone: TagTone.red),
                  if (job.isArchived)
                    const StatusTag(label: 'Archivé', tone: TagTone.amber),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Field('N° de dossier', job.dossierNumber),
                  if (job.previousDossierNumber case final previous?)
                    _Field('Ancien numéro', previous),
                  _Field('Patient', job.patientReference),
                  _Field('Praticien', item.practitionerName ?? '–'),
                  _Field('Prothésiste', item.prosthetistName ?? '–'),
                  _Field(
                    'Prothèse',
                    prosthesis.isEmpty ? '–' : prosthesis.join('\n'),
                  ),
                  _Field('Réception', formatLocalDate(job.receivedDate)),
                  _Field(
                    'Livraison prévue',
                    late
                        ? '${formatLocalDate(job.expectedDeliveryDate)} '
                              '(en retard)'
                        : formatLocalDate(job.expectedDeliveryDate),
                    color: late ? AppColors.red : null,
                  ),
                  _Field('Travail à refaire', job.needsRework ? 'Oui' : 'Non'),
                  if (job.needsRework)
                    _Field(
                      'Motif de la reprise',
                      job.reworkReason ?? 'sans motif',
                    ),
                  if (job.archivedAt case final at?)
                    _Field('Archivé le', formatDateTime(at)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: SectionCard(
              title: 'Historique',
              child: HistoryTimeline(entries: state.history),
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 170,
          child: Text(label, style: const TextStyle(color: AppColors.muted)),
        ),
        Expanded(
          child: SelectableText(
            value,
            style: TextStyle(
              color: color,
              fontWeight: color == null ? null : FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
