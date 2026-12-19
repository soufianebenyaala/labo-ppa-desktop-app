import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../shared/models/load_status.dart';
import '../../domain/entities/team_member.dart';
import '../../domain/entities/team_role.dart';
import '../cubit/team_cubit.dart';
import '../cubit/team_state.dart';
import '../widgets/team_member_panel.dart';

/// "Équipe" page: practitioners and prosthetists.
class TeamPage extends StatelessWidget {
  const TeamPage({this.onShowJobs, super.key});

  /// Opens the dossier list filtered on a member.
  final void Function(TeamMember member)? onShowJobs;

  @override
  Widget build(BuildContext context) {
    return BlocListener<TeamCubit, TeamState>(
      listenWhen: (a, b) => b.notice != null && a.notice != b.notice,
      listener: (context, state) => showAppSnackBar(
        context,
        state.notice!.message,
        isError: state.notice!.isError,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Équipe',
            subtitle:
                'Praticiens et prothésistes. Un membre désactivé ne reçoit '
                'plus de nouveaux dossiers mais reste visible dans les anciens.',
            actions: [
              BlocBuilder<TeamCubit, TeamState>(
                buildWhen: (a, b) => a.showInactive != b.showInactive,
                builder: (context, state) => FilterChip(
                  label: const Text('Afficher les inactifs'),
                  selected: state.showInactive,
                  onSelected: (_) =>
                      context.read<TeamCubit>().toggleShowInactive(),
                ),
              ),
            ],
          ),
          Expanded(
            child: BlocBuilder<TeamCubit, TeamState>(
              buildWhen: (a, b) =>
                  a.status != b.status || a.errorMessage != b.errorMessage,
              builder: (context, state) => switch (state.status) {
                LoadStatus.loading => const LoadingState(),
                LoadStatus.failure => ErrorState(
                  message: state.errorMessage ?? '',
                  onRetry: context.read<TeamCubit>().retry,
                ),
                LoadStatus.ready => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TeamMemberPanel(
                          role: TeamRole.prosthetist,
                          onShowJobs: onShowJobs,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TeamMemberPanel(
                          role: TeamRole.practitioner,
                          onShowJobs: onShowJobs,
                        ),
                      ),
                    ],
                  ),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}
