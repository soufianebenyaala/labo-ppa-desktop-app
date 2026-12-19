import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../domain/entities/team_member.dart';
import '../../domain/entities/team_role.dart';
import '../cubit/team_cubit.dart';
import '../cubit/team_state.dart';
import '../team_labels.dart';

/// List of the members of one role, with add / rename / (de)activate.
class TeamMemberPanel extends StatelessWidget {
  const TeamMemberPanel({required this.role, this.onShowJobs, super.key});

  final TeamRole role;

  /// Opens the dossiers of a member (TEAM-04).
  final void Function(TeamMember member)? onShowJobs;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TeamCubit, TeamState>(
      builder: (context, state) {
        final members = state.visible(role);
        return SectionCard(
          title: role.pluralLabel,
          trailing: Text(
            '${members.where((m) => m.isActive).length} actif(s)',
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (members.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'Aucun membre.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
              for (final member in members)
                _MemberRow(
                  member: member,
                  jobCount: state.jobCount(member.id),
                  onShowJobs: onShowJobs,
                ),
              const Divider(height: 24),
              _AddMemberField(role: role),
            ],
          ),
        );
      },
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.jobCount,
    required this.onShowJobs,
  });

  final TeamMember member;
  final int jobCount;
  final void Function(TeamMember member)? onShowJobs;

  Future<void> _rename(BuildContext context) async {
    final cubit = context.read<TeamCubit>();
    final name = await showTextInputDialog(
      context,
      title: 'Modifier le nom',
      label: 'Nom complet',
      confirmLabel: 'Enregistrer',
      initialValue: member.fullName,
      maxLength: TeamMember.maxNameLength,
    );
    if (name == null || name == member.fullName || !context.mounted) {
      return;
    }
    if (!await _confirmDuplicate(
      context,
      cubit,
      name,
      member.role,
      member.id,
    )) {
      return;
    }
    await cubit.rename(member, name);
  }

  Future<void> _toggleActive(BuildContext context) async {
    final cubit = context.read<TeamCubit>();
    if (member.isActive && jobCount > 0) {
      final confirmed = await showConfirmDialog(
        context,
        title: 'Désactiver ${member.fullName} ?',
        message:
            '$jobCount dossier(s) y sont liés. Ils restent visibles avec ce '
            'nom, mais ${member.fullName} ne pourra plus recevoir de '
            'nouveaux dossiers.',
        confirmLabel: 'Désactiver',
        destructive: true,
      );
      if (!confirmed) {
        return;
      }
    }
    await cubit.setActive(member, isActive: !member.isActive);
  }

  @override
  Widget build(BuildContext context) {
    final muted = !member.isActive;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              member.fullName,
              style: TextStyle(
                color: muted ? AppColors.muted : AppColors.ink,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (muted)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: StatusTag(label: 'Inactif', tone: TagTone.amber),
            ),
          TextButton(
            onPressed: onShowJobs == null ? null : () => onShowJobs!(member),
            child: Text('$jobCount dossier(s)'),
          ),
          IconButton(
            tooltip: 'Modifier le nom',
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: () => _rename(context),
          ),
          IconButton(
            tooltip: member.isActive ? 'Désactiver' : 'Réactiver',
            icon: Icon(
              member.isActive
                  ? Icons.person_off_outlined
                  : Icons.person_add_alt_outlined,
              size: 20,
            ),
            onPressed: () => _toggleActive(context),
          ),
        ],
      ),
    );
  }
}

class _AddMemberField extends StatefulWidget {
  const _AddMemberField({required this.role});

  final TeamRole role;

  @override
  State<_AddMemberField> createState() => _AddMemberFieldState();
}

class _AddMemberFieldState extends State<_AddMemberField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final cubit = context.read<TeamCubit>();
    final name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    if (!await _confirmDuplicate(context, cubit, name, widget.role, null)) {
      return;
    }
    if (await cubit.add(name, widget.role)) {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            key: ValueKey('add-${widget.role.code}'),
            controller: _controller,
            maxLength: TeamMember.maxNameLength,
            decoration: InputDecoration(
              labelText: 'Nouveau ${widget.role.label.toLowerCase()}',
              hintText: 'Nom complet',
              counterText: '',
            ),
            onSubmitted: (_) => _add(),
          ),
        ),
        const SizedBox(width: 10),
        FilledButton(onPressed: _add, child: const Text('Ajouter')),
      ],
    );
  }
}

/// Asks for confirmation when a member of the same role has the same name.
Future<bool> _confirmDuplicate(
  BuildContext context,
  TeamCubit cubit,
  String name,
  TeamRole role,
  String? excludingId,
) async {
  final similar = cubit.similarMembers(name, role, excludingId: excludingId);
  if (similar.isEmpty) {
    return true;
  }
  return showConfirmDialog(
    context,
    title: 'Nom déjà utilisé',
    message:
        '« ${similar.first.fullName} » existe déjà parmi les '
        '${role.pluralLabel.toLowerCase()}. Continuer quand même ?',
    confirmLabel: 'Continuer',
  );
}
