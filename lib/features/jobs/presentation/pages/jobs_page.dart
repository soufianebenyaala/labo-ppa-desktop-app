import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../shared/models/load_status.dart';
import '../cubit/job_list_cubit.dart';
import '../cubit/job_list_state.dart';
import '../job_routes.dart';
import '../widgets/job_filter_bar.dart';
import '../widgets/job_table.dart';

/// "Dossiers" page. Ctrl+N: new dossier; Ctrl+F: search by number.
class JobsPage extends StatefulWidget {
  const JobsPage({this.onImport, this.onExport, super.key});

  /// Opens "Importer depuis Excel".
  final VoidCallback? onImport;

  /// Opens "Exporter / imprimer".
  final VoidCallback? onExport;

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  final FocusNode _searchFocus = FocusNode(debugLabel: 'dossier search');

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void newJob() => context.go(JobRoutes.create);
    final onImport = widget.onImport;
    final onExport = widget.onExport;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): newJob,
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            _searchFocus.requestFocus,
      },
      child: Focus(
        autofocus: true,
        child: BlocBuilder<JobListCubit, JobListState>(
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                title: 'Dossiers',
                subtitle:
                    'Cliquez sur un dossier pour changer son statut, le '
                    'réaffecter, le marquer à refaire et voir son historique.',
                actions: [
                  if (onImport != null)
                    OutlinedButton.icon(
                      onPressed: onImport,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Importer…'),
                    ),
                  if (onExport != null)
                    OutlinedButton.icon(
                      onPressed: onExport,
                      icon: const Icon(Icons.ios_share),
                      label: const Text('Exporter / imprimer…'),
                    ),
                  FilledButton.icon(
                    onPressed: newJob,
                    icon: const Icon(Icons.add),
                    label: const Text('Nouveau dossier'),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 0, 28, 12),
                child: JobFilterBar(state: state, searchFocus: _searchFocus),
              ),
              if (state.filter.memberId case final memberId?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(
                      label: Text(
                        'Dossiers de ${_memberName(state, memberId)} '
                        '(actifs et archivés)',
                      ),
                      onDeleted: context.read<JobListCubit>().clearMember,
                    ),
                  ),
                ),
              Expanded(child: _Body(state: state)),
            ],
          ),
        ),
      ),
    );
  }

  static String _memberName(JobListState state, String id) =>
      state.members.where((m) => m.id == id).firstOrNull?.fullName ?? '…';
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final JobListState state;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case LoadStatus.loading:
        return const LoadingState();
      case LoadStatus.failure:
        return ErrorState(
          message: state.errorMessage ?? '',
          onRetry: context.read<JobListCubit>().retry,
        );
      case LoadStatus.ready:
        if (state.items.isEmpty) {
          return EmptyState(
            icon: Icons.folder_open_outlined,
            title: state.hasAnyJob ? 'Aucun résultat' : 'Aucun dossier',
            message: state.hasAnyJob
                ? 'Aucun dossier ne correspond. Modifiez les filtres ou '
                      'créez un nouveau dossier.'
                : 'Aucun dossier pour le moment. Ajoutez d’abord vos '
                      'praticiens et prothésistes dans « Équipe », puis '
                      'cliquez sur « Nouveau dossier ».',
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${state.items.length} dossier(s)',
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 8),
              JobTable(
                items: state.items,
                today: state.today,
                sortColumn: state.sortColumn,
                sortAscending: state.sortAscending,
                onSort: context.read<JobListCubit>().sortBy,
                onOpen: (item) => context.go(JobRoutes.details(item.job.id)),
              ),
            ],
          ),
        );
    }
  }
}
