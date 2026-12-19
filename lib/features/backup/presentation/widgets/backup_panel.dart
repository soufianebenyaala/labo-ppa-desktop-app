import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatting.dart';
import '../cubit/backup_status_cubit.dart';

/// Sidebar block: time of the last automatic copy and, if it failed, a
/// warning with "Réessayer". Needs a [BackupStatusCubit] above it.
class BackupPanel extends StatelessWidget {
  const BackupPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BackupStatusCubit, BackupStatusState>(
      builder: (context, state) {
        final cubit = context.read<BackupStatusCubit>();
        final muted = Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: AppColors.muted);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.dailyCopyError != null) ...[
              _DailyCopyWarning(
                message: state.dailyCopyError!,
                onRetry: cubit.writeDailyCopy,
              ),
              const SizedBox(height: 10),
            ],
            Text(
              state.lastCopyAt == null
                  ? 'Copie automatique : en cours…'
                  : 'Copie automatique : '
                        '${formatDateTime(state.lastCopyAt!.toLocal())}',
              style: muted,
            ),
          ],
        );
      },
    );
  }
}

class _DailyCopyWarning extends StatelessWidget {
  const _DailyCopyWarning({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.redTint,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 6, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Copie automatique impossible',
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: AppColors.red, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(message, style: Theme.of(context).textTheme.bodySmall),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onRetry,
                child: const Text('Réessayer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
