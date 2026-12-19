import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/router/app_destination.dart';
import 'package:labo_ppa/core/constants/app_environment.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../helpers/test_app.dart';

void main() {
  group('AppEnvironment.parse', () {
    test('explicit values win', () {
      expect(
        AppEnvironment.parse('dev', releaseMode: true),
        AppEnvironment.dev,
      );
      expect(
        AppEnvironment.parse(' PROD ', releaseMode: false),
        AppEnvironment.prod,
      );
    });

    test('without APP_ENV: release is prod, debug is dev', () {
      expect(AppEnvironment.parse('', releaseMode: true), AppEnvironment.prod);
      expect(AppEnvironment.parse('', releaseMode: false), AppEnvironment.dev);
    });

    test('an unknown value is refused', () {
      expect(
        () => AppEnvironment.parse('staging', releaseMode: true),
        throwsArgumentError,
      );
    });
  });

  test('prod keeps the confirmed folders, dev uses separate ones', () {
    expect(AppEnvironment.prod.dataFolderName('Labo PPA'), 'Labo PPA');
    expect(AppEnvironment.dev.dataFolderName('Labo PPA'), 'Labo PPA Dev');
    final docs = Directory(p.join('C:', 'Users', 'u', 'Documents'));
    final support = Directory('support');
    expect(
      AppPaths(
        supportDirectory: support,
        documentsDirectory: docs,
      ).defaultBackupDirectory.path,
      p.join(docs.path, 'Labo PPA', 'Sauvegardes'),
    );
    expect(
      AppPaths(
        supportDirectory: support,
        documentsDirectory: docs,
        environment: AppEnvironment.dev,
      ).defaultBackupDirectory.path,
      p.join(docs.path, 'Labo PPA', 'Sauvegardes DEV'),
    );
    expect(AppEnvironment.prod.preferencesPrefix, isEmpty);
    expect(AppEnvironment.dev.preferencesPrefix, 'dev.');
  });

  testWidgets('dev copy shows its badge and environment', (tester) async {
    await pumpFullApp(
      tester,
      location: AppDestination.settings.path,
      environment: AppEnvironment.dev,
    );
    expect(find.text('Version DEV – données de test'), findsOneWidget);
    expect(
      find.text('Développement (données de test séparées)'),
      findsOneWidget,
    );
  });

  testWidgets('prod copy has no badge', (tester) async {
    await pumpFullApp(tester, location: AppDestination.settings.path);
    expect(find.text('Version DEV – données de test'), findsNothing);
    expect(find.text('Production (données du laboratoire)'), findsOneWidget);
  });
}
