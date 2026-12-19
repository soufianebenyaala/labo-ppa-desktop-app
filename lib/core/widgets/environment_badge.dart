import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Amber strip shown in the development copy so it is never mistaken for
/// the laboratory's real data.
class EnvironmentBadge extends StatelessWidget {
  const EnvironmentBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.amberTint,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          'Version DEV – données de test',
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: AppColors.amber, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
