import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/router/app_destination.dart';
import 'package:labo_ppa/core/database/seed.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('team page adds a prosthetist and deactivates them', (
    tester,
  ) async {
    await pumpFullApp(tester, location: AppDestination.team.path);

    expect(find.text('Aucun membre.'), findsNWidgets(2));

    final field = find.widgetWithText(TextField, 'Nouveau prothésiste');
    await tester.enterText(field, 'Amine');
    await tester.tap(find.widgetWithText(FilledButton, 'Ajouter').first);
    await tester.pumpAndSettle();

    expect(find.text('Amine'), findsOneWidget);
    expect(find.text('Aucun membre.'), findsOneWidget);

    // No linked dossier, so no confirmation is needed.
    await tester.tap(find.byTooltip('Désactiver'));
    await tester.pumpAndSettle();

    // Hidden until "Afficher les inactifs" is selected.
    expect(find.text('Amine'), findsNothing);
    await tester.tap(find.text('Afficher les inactifs'));
    await tester.pumpAndSettle();
    expect(find.text('Amine'), findsOneWidget);
    expect(find.text('Inactif'), findsOneWidget);
  });

  testWidgets('types page lists seeded types and adds one', (tester) async {
    await pumpFullApp(tester, location: AppDestination.prosthesisTypes.path);

    for (final label in initialProsthesisTypes) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.enterText(
      find.widgetWithText(TextField, 'Nouveau type de prothèse'),
      'Gouttière',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Ajouter'));
    await tester.pumpAndSettle();
    expect(find.text('Gouttière'), findsOneWidget);

    // A duplicate is refused with a French message.
    await tester.enterText(
      find.widgetWithText(TextField, 'Nouveau type de prothèse'),
      'rebasage',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Ajouter'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
