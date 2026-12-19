import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../team/presentation/team_labels.dart';
import '../cubit/operator_cubit.dart';

/// "Connecté en tant que" drop-down (prototype header). Needs an
/// [OperatorCubit] above it.
class OperatorSelector extends StatelessWidget {
  const OperatorSelector({super.key});

  /// Value used for "Chef de laboratoire" in the drop-down.
  static const String _chiefValue = '';

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OperatorCubit, OperatorState>(
      listenWhen: (a, b) =>
          b.errorMessage != null && a.errorMessage != b.errorMessage,
      listener: (context, state) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.errorMessage!))),
      builder: (context, state) {
        final current = state.current.memberId ?? _chiefValue;
        final known =
            current == _chiefValue ||
            state.activeMembers.any((m) => m.id == current);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Connecté en tant que',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 4),
            DropdownButtonFormField<String>(
              key: ValueKey(current),
              initialValue: known ? current : _chiefValue,
              isExpanded: true,
              isDense: true,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
              ),
              items: [
                const DropdownMenuItem(
                  value: _chiefValue,
                  child: Text(AppConstants.defaultOperatorName),
                ),
                for (final member in state.activeMembers)
                  DropdownMenuItem(
                    value: member.id,
                    child: Text(
                      '${member.fullName} (${member.role.label.toLowerCase()})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => context.read<OperatorCubit>().select(
                value == null || value == _chiefValue ? null : value,
              ),
            ),
          ],
        );
      },
    );
  }
}
