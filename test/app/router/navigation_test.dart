import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/app.dart';
import 'package:labo_ppa/app/router/app_destination.dart';
import 'package:labo_ppa/app/router/app_router.dart';
import 'package:labo_ppa/core/widgets/coming_soon_page.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpApp(WidgetTester tester, {String? initialLocation}) async {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    LaboPpaApp(
      router: createAppRouter(
        initialLocation: initialLocation,
        pageFor: (d, _) =>
            ComingSoonPage(title: d.label, plannedContent: d.plannedContent),
        shellScope: (shell) => shell,
        sidebarFooter: () => null,
        subRoutes: (_) => const [],
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _pageTitle(String label) => find.descendant(
  of: find.byType(ComingSoonPage),
  matching: find.text(label),
);

void main() {
  testWidgets('opens on the dashboard with all sidebar entries in order', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(_pageTitle('Tableau de bord'), findsOneWidget);
    final labels = AppDestination.values.map((d) => d.label).toList();
    expect(labels, [
      'Tableau de bord',
      'Dossiers',
      'Équipe',
      'Types de prothèses',
      'Statistiques',
      'Historique',
      'Paramètres',
    ]);
    for (final label in labels) {
      expect(find.text(label), findsWidgets);
    }
  });

  testWidgets('navigates to every section from the sidebar', (tester) async {
    await _pumpApp(tester);

    for (final destination in AppDestination.values) {
      await tester.tap(find.text(destination.label).first);
      await tester.pumpAndSettle();

      expect(_pageTitle(destination.label), findsOneWidget);
      expect(find.text(ComingSoonPage.notAvailableTitle), findsOneWidget);
    }
  });

  testWidgets('marks the current section as selected', (tester) async {
    await _pumpApp(tester, initialLocation: AppDestination.team.path);

    final selected = tester.getSemantics(
      find
          .ancestor(
            of: find.text('Équipe').first,
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(selected, isSemantics(isSelected: true, isButton: true));
  });

  testWidgets('redirects the root path to the dashboard', (tester) async {
    await _pumpApp(tester, initialLocation: '/');

    expect(_pageTitle('Tableau de bord'), findsOneWidget);
  });

  testWidgets('shows a French not-found page for unknown routes', (
    tester,
  ) async {
    await _pumpApp(tester, initialLocation: '/does-not-exist');

    expect(find.text('Page introuvable'), findsOneWidget);
    await tester.tap(find.text('Retour au tableau de bord'));
    await tester.pumpAndSettle();
    expect(_pageTitle('Tableau de bord'), findsOneWidget);
  });

  test('fromLocation resolves nested paths', () {
    expect(AppDestination.fromLocation('/jobs/123'), AppDestination.jobs);
    expect(AppDestination.fromLocation('/jobsx'), isNull);
    expect(AppDestination.fromLocation('/'), isNull);
  });
}
