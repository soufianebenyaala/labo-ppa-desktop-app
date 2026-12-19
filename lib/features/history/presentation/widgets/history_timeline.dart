import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../domain/entities/history_entry.dart';

/// Dossier history, newest first: "dd/MM/yyyy HH:mm – operator" then the
/// message (prototype L375). Times are shown in local time.
class HistoryTimeline extends StatelessWidget {
  const HistoryTimeline({required this.entries, super.key});

  final List<HistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Text(
        'Aucun historique.',
        style: TextStyle(color: AppColors.muted),
      );
    }
    final small = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: AppColors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in entries)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${formatDateTime(entry.occurredAt)} – ${entry.actorName}',
                  style: small,
                ),
                const SizedBox(height: 2),
                SelectableText(entry.message),
              ],
            ),
          ),
      ],
    );
  }
}
