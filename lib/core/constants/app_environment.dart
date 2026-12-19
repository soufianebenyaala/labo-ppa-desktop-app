import 'package:flutter/foundation.dart';

/// Which copy of the application is running.
///
/// - [prod]: the laboratory's real data, in the confirmed folder
///   `%APPDATA%\Labo PPA\Labo PPA` (never change it).
/// - [dev]: a test copy with its own data and backups, so trying things on a
///   development PC never touches real data.
///
/// Chosen at build time with `--dart-define=APP_ENV=dev|prod`. Without it,
/// release builds are [prod] and debug runs (`flutter run`) are [dev].
enum AppEnvironment {
  dev,
  prod;

  static const String _defined = String.fromEnvironment('APP_ENV');

  /// The environment of this build.
  static final AppEnvironment current = parse(
    _defined,
    releaseMode: kReleaseMode,
  );

  /// Reads an `APP_ENV` value; an unknown value is a build mistake.
  static AppEnvironment parse(String value, {required bool releaseMode}) =>
      switch (value.trim().toLowerCase()) {
        'dev' => dev,
        'prod' => prod,
        '' => releaseMode ? prod : dev,
        _ => throw ArgumentError.value(value, 'APP_ENV', 'use dev or prod'),
      };

  bool get isDev => this == dev;

  /// Name of the data folder, next to the production one.
  String dataFolderName(String productionName) =>
      isDev ? '$productionName Dev' : productionName;

  /// Name of the default backup folder in Documents\Labo PPA.
  String get backupFolderName => isDev ? 'Sauvegardes DEV' : 'Sauvegardes';

  /// Prefix of the local preference keys, so both copies keep their own.
  String get preferencesPrefix => isDev ? 'dev.' : '';

  /// Label shown in Paramètres.
  String get label => isDev
      ? 'Développement (données de test séparées)'
      : 'Production (données du laboratoire)';
}
