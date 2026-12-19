import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/form_exit_guard.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../shared/models/load_status.dart';
import '../cubit/job_form_cubit.dart';
import '../cubit/job_form_state.dart';
import '../job_routes.dart';
import '../widgets/job_form_view.dart';

/// "Nouveau dossier" / "Modifier le dossier" page.
class JobFormPage extends StatefulWidget {
  const JobFormPage({required this.exitGuard, super.key});

  final FormExitGuard exitGuard;

  @override
  State<JobFormPage> createState() => _JobFormPageState();
}

class _JobFormPageState extends State<JobFormPage> {
  /// Set once the user agreed to leave, so the router does not ask again.
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    widget.exitGuard.register(_confirmLeave);
  }

  @override
  void dispose() {
    widget.exitGuard.unregister(_confirmLeave);
    super.dispose();
  }

  Future<bool> _confirmLeave() async {
    final state = context.read<JobFormCubit>().state;
    if (_leaving || !state.isDirty || state.savedJobId != null) {
      return true;
    }
    final leave = await showConfirmDialog(
      context,
      title: 'Abandonner les modifications ?',
      message:
          'Les modifications de ce dossier n’ont pas été enregistrées. '
          'Elles seront perdues.',
      confirmLabel: 'Abandonner',
      destructive: true,
    );
    _leaving = leave;
    return leave;
  }

  void _cancel() {
    final id = context.read<JobFormCubit>().state.jobId;
    context.go(id == null ? JobRoutes.list : JobRoutes.details(id));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<JobFormCubit, JobFormState>(
      listenWhen: (a, b) => a.savedJobId == null && b.savedJobId != null,
      listener: (context, state) {
        showAppSnackBar(
          context,
          state.isEdit ? 'Dossier enregistré.' : 'Dossier créé.',
        );
        context.go(JobRoutes.details(state.savedJobId!));
      },
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: state.isEdit
                ? 'Modifier le dossier ${state.initialDraft?.dossierNumber ?? ''}'
                : 'Nouveau dossier',
            subtitle: 'Ctrl+S pour enregistrer, Échap pour annuler.',
          ),
          Expanded(
            child: switch (state.status) {
              LoadStatus.loading => const LoadingState(),
              LoadStatus.failure => ErrorState(
                message: state.loadError ?? '',
                onRetry: context.read<JobFormCubit>().load,
              ),
              LoadStatus.ready => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 720,
                      maxWidth: 960,
                    ),
                    child: JobFormView(
                      state: state,
                      onSave: context.read<JobFormCubit>().save,
                      onCancel: _cancel,
                    ),
                  ),
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}
