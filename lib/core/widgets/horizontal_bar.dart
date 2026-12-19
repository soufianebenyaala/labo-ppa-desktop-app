import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Labelled horizontal bar proportional to [value] / [max] (prototype
/// statistics bars).
class HorizontalBar extends StatelessWidget {
  const HorizontalBar({
    required this.label,
    required this.value,
    required this.max,
    this.color = AppColors.teal,
    this.valueLabel,
    super.key,
  });

  final String label;
  final int value;
  final int max;
  final Color color;

  /// Text shown on the right; defaults to [value].
  final String? valueLabel;

  @override
  Widget build(BuildContext context) {
    final fraction = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 170,
            child: Text(label, overflow: TextOverflow.ellipsis),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 12,
                color: color,
                backgroundColor: AppColors.background,
              ),
            ),
          ),
          SizedBox(
            width: 56,
            child: Text(
              valueLabel ?? '$value',
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
