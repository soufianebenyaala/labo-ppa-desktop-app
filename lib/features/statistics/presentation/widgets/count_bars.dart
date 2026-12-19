import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/horizontal_bar.dart';
import '../../domain/entities/statistics_report.dart';

/// Bars of one statistics panel; "Aucune donnée." when empty, as in the
/// prototype.
class CountBars extends StatelessWidget {
  const CountBars({
    required this.counts,
    this.color = AppColors.teal,
    super.key,
  });

  final List<NamedCount> counts;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (counts.isEmpty) {
      return const Text(
        'Aucune donnée.',
        style: TextStyle(color: AppColors.muted),
      );
    }
    final max = counts.fold<int>(1, (m, c) => c.count > m ? c.count : m);
    return Column(
      children: [
        for (final c in counts)
          HorizontalBar(
            label: c.isInactive ? '${c.name} (inactif)' : c.name,
            value: c.count,
            max: max,
            color: color,
          ),
      ],
    );
  }
}
