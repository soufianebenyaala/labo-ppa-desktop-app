import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Colour family of a [StatusTag], matching the prototype's `.tag` classes.
enum TagTone {
  /// Default teal (prototype "En cours").
  teal(AppColors.teal, AppColors.tealTint),

  /// Pending / received.
  amber(AppColors.amber, AppColors.amberTint),

  /// Completed.
  green(AppColors.green, AppColors.greenTint),

  /// Overdue or rework.
  red(AppColors.red, AppColors.redTint);

  const TagTone(this.foreground, this.background);

  final Color foreground;
  final Color background;
}

/// Small rounded label used for statuses and warnings.
class StatusTag extends StatelessWidget {
  const StatusTag({required this.label, this.tone = TagTone.teal, super.key});

  final String label;
  final TagTone tone;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
        child: Text(
          label,
          style: TextStyle(
            color: tone.foreground,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
