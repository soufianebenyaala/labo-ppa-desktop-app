import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Key figure card (prototype `.kpi`). Clickable when [onTap] is set.
class KpiCard extends StatelessWidget {
  const KpiCard({
    required this.label,
    required this.value,
    this.caption,
    this.color = AppColors.teal,
    this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final String? caption;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: textTheme.headlineMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (caption != null)
                Text(
                  caption!,
                  style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
