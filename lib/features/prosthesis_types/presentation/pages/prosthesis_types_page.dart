import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../shared/models/load_status.dart';
import '../../domain/entities/prosthesis_type.dart';
import '../cubit/prosthesis_types_cubit.dart';
import '../cubit/prosthesis_types_state.dart';

/// "Types de prothèses" page.
class ProsthesisTypesPage extends StatelessWidget {
  const ProsthesisTypesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProsthesisTypesCubit, ProsthesisTypesState>(
      listenWhen: (a, b) => b.notice != null && a.notice != b.notice,
      listener: (context, state) => showAppSnackBar(
        context,
        state.notice!.message,
        isError: state.notice!.isError,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(
            title: 'Types de prothèses',
            subtitle:
                'Types proposés dans les dossiers. Renommer ou désactiver un '
                'type ne modifie pas les dossiers existants.',
          ),
          Expanded(
            child: BlocBuilder<ProsthesisTypesCubit, ProsthesisTypesState>(
              builder: (context, state) => switch (state.status) {
                LoadStatus.loading => const LoadingState(),
                LoadStatus.failure => ErrorState(
                  message: state.errorMessage ?? '',
                  onRetry: context.read<ProsthesisTypesCubit>().retry,
                ),
                LoadStatus.ready => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: SectionCard(
                        title: 'Types',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (state.types.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(20),
                                child: Text(
                                  'Aucun type. Ajoutez-en un.',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            for (final (index, type) in state.types.indexed)
                              _TypeRow(
                                type: type,
                                usage: state.usageOf(type.id),
                                isFirst: index == 0,
                                isLast: index == state.types.length - 1,
                              ),
                            const Divider(height: 24),
                            const _AddTypeField(),
                          ],
                        ),
                      ),
                    ),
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

class _TypeRow extends StatelessWidget {
  const _TypeRow({
    required this.type,
    required this.usage,
    required this.isFirst,
    required this.isLast,
  });

  final ProsthesisType type;
  final int usage;
  final bool isFirst;
  final bool isLast;

  Future<void> _rename(BuildContext context) async {
    final cubit = context.read<ProsthesisTypesCubit>();
    final label = await showTextInputDialog(
      context,
      title: 'Renommer le type',
      label: 'Libellé',
      confirmLabel: 'Enregistrer',
      initialValue: type.label,
      maxLength: ProsthesisType.maxLabelLength,
    );
    if (label != null && label != type.label) {
      await cubit.rename(type, label);
    }
  }

  Future<void> _toggle(BuildContext context) async {
    final cubit = context.read<ProsthesisTypesCubit>();
    if (type.isActive) {
      final confirmed = await showConfirmDialog(
        context,
        title: 'Désactiver « ${type.label} » ?',
        message:
            'Ce type ne sera plus proposé pour les nouveaux dossiers. '
            '${usage > 0 ? '$usage prothèse(s) existante(s) le gardent. ' : ''}'
            'Vous pourrez le réactiver à tout moment.',
        confirmLabel: 'Désactiver',
        destructive: true,
      );
      if (!confirmed) {
        return;
      }
    }
    await cubit.setActive(type, isActive: !type.isActive);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProsthesisTypesCubit>();
    return Row(
      children: [
        Expanded(
          child: Text(
            type.label,
            style: TextStyle(
              color: type.isActive ? AppColors.ink : AppColors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (!type.isActive)
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: StatusTag(label: 'Inactif', tone: TagTone.amber),
          ),
        Text(
          '$usage utilisation(s)',
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        IconButton(
          tooltip: 'Monter',
          icon: const Icon(Icons.arrow_upward, size: 20),
          onPressed: isFirst ? null : () => cubit.move(type, -1),
        ),
        IconButton(
          tooltip: 'Descendre',
          icon: const Icon(Icons.arrow_downward, size: 20),
          onPressed: isLast ? null : () => cubit.move(type, 1),
        ),
        IconButton(
          tooltip: 'Renommer',
          icon: const Icon(Icons.edit_outlined, size: 20),
          onPressed: () => _rename(context),
        ),
        IconButton(
          tooltip: type.isActive ? 'Désactiver' : 'Réactiver',
          icon: Icon(
            type.isActive ? Icons.block : Icons.check_circle_outline,
            size: 20,
          ),
          onPressed: () => _toggle(context),
        ),
      ],
    );
  }
}

class _AddTypeField extends StatefulWidget {
  const _AddTypeField();

  @override
  State<_AddTypeField> createState() => _AddTypeFieldState();
}

class _AddTypeFieldState extends State<_AddTypeField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final label = _controller.text.trim();
    if (label.isEmpty) {
      return;
    }
    if (await context.read<ProsthesisTypesCubit>().add(label)) {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            key: const ValueKey('add-type'),
            controller: _controller,
            maxLength: ProsthesisType.maxLabelLength,
            decoration: const InputDecoration(
              labelText: 'Nouveau type de prothèse',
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
