import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/router/app_destination.dart';
import 'package:labo_ppa/core/constants/app_constants.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_files.dart';
import '../../helpers/test_app.dart';

void main() {
  testWidgets('settings page shows sections and saves the delivery delay', (
    tester,
  ) async {
    final folders = FakeFolderOpener();
    await pumpFullApp(
      tester,
      location: AppDestination.settings.path,
      folderOpener: folders,
    );

    expect(find.text('Opérateur actuel'), findsOneWidget);
    expect(find.text('Sauvegardes'), findsOneWidget);
    expect(find.text('Base de données'), findsOneWidget);
    expect(find.text(AppConstants.appVersion), findsOneWidget);
    // Sidebar footer and the settings section both show the selector.
    expect(find.text('Connecté en tant que'), findsNWidgets(2));
    expect(find.text(AppConstants.defaultOperatorName), findsNWidgets(2));

    final delay = find.widgetWithText(
      TextField,
      'Délai de livraison par défaut',
    );
    await tester.enterText(delay, '400');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Enregistrer').first);
    await tester.pumpAndSettle();
    expect(find.text('Entre 0 et 365 jours.'), findsOneWidget);

    await tester.enterText(delay, '10');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Enregistrer').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Délai de livraison par défaut : 10 jour(s).'),
      findsOneWidget,
    );

    final open = find.text('Ouvrir le dossier').last;
    await tester.ensureVisible(open);
    await tester.pumpAndSettle();
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(folders.opened, hasLength(1));
  });
}
