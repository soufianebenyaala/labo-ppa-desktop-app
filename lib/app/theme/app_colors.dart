import 'package:material_ui/material_ui.dart';

/// Palette taken from the HTML prototype (`:root` CSS variables, light theme).
abstract final class AppColors {
  /// Page background (`--bg`).
  static const Color background = Color(0xFFEEF1F3);

  /// Cards and dialogs (`--card`).
  static const Color card = Color(0xFFFFFFFF);

  /// Main text (`--ink`).
  static const Color ink = Color(0xFF16222B);

  /// Secondary text (`--mute`).
  static const Color muted = Color(0xFF5D6B75);

  /// Borders and separators (`--line`).
  static const Color line = Color(0xFFD5DCE1);

  /// Dark teal primary colour (`--acc`).
  static const Color teal = Color(0xFF0F5C6E);

  /// Light teal tint (`--acc-t`).
  static const Color tealTint = Color(0xFFDCEDF1);

  /// Overdue and rework warnings (`--red`).
  static const Color red = Color(0xFFC2412D);
  static const Color redTint = Color(0xFFF9E1DC);

  /// Completed (`--grn`).
  static const Color green = Color(0xFF2F7D4F);
  static const Color greenTint = Color(0xFFDFF0E5);

  /// Pending / received (`--amb`).
  static const Color amber = Color(0xFFA96A07);
  static const Color amberTint = Color(0xFFF8ECD2);
}
