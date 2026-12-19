/// Application-wide constants (no business rules here).
abstract final class AppConstants {
  /// Short application name.
  static const String appName = 'Labo PPA';

  /// Full title, used for the window and the app bar.
  static const String appTitle = 'Labo PPA – Suivi des travaux';

  /// Application version; must match `version` in pubspec.yaml (checked
  /// by a test).
  static const String appVersion = '1.0.0';

  /// Locale of the user interface.
  static const String localeName = 'fr_FR';

  /// Name of the operator used when none is selected (prototype "chef").
  static const String defaultOperatorName = 'Chef de laboratoire';
}
