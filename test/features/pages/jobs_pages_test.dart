import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/di/injection.dart';
import 'package:labo_ppa/app/router/app_destination.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/features/jobs/domain/usecases/job_use_cases.dart';
import 'package:labo_ppa/features/team/domain/repositories/team_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/job_fixtures.dart';
import '../../helpers/test_app.dart';

Future<void> _addTeam() async {
  final team = sl<TeamRepository>();
  await team.create(fullName: 'Amine', role: TeamRole.prosthetist);
  await team.create(fullName: 'Dr Benali', role: TeamRole.practitioner);
}

void main() {
  testWidgets('empty list explains what to do first', (tester) async {
    await pumpFullApp(tester, location: AppDestination.jobs.path);
    expect(find.textContaining('Aucun dossier pour le moment'), findsOneWidget);
  });

  testWidgets('create, open, edit and archive a dossier', (tester) async {
    await pumpFullApp(
      tester,
      location: AppDestination.jobs.path,
      seed: _addTeam,
    );

    await tester.tap(find.text('Nouveau dossier'));
    await tester.pumpAndSettle();

    // Prototype pre-fill: next number, first members, first type.
    expect(find.text('PPA-0001'), findsOneWidget);
    expect(find.text('Amine'), findsOneWidget);
    expect(find.text('Dr Benali'), findsOneWidget);
    expect(find.text('PPA résine'), findsOneWidget);

    // Patient is required.
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Enregistrer'));
    expect(
      find.text('Indiquez le patient (initiales ou n° de fiche).'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Patient (initiales ou n° de fiche)'),
      'AB',
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    // Details page with the creation entry.
    expect(find.text('Dossier PPA-0001'), findsOneWidget);
    expect(find.text('Dossier créé et affecté à Amine'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Modifier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reçu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('En cours').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Enregistrer'));
    expect(find.text('Statut : Reçu → En cours'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Archiver'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Archiver'));
    await tester.pumpAndSettle();
    expect(find.text('Dossier archivé'), findsOneWidget);
    expect(find.text('Archivé'), findsOneWidget);

    // Back to the list: archived dossiers are hidden by default.
    await tester.tap(find.text('Retour à la liste'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aucun dossier ne correspond'), findsOneWidget);
  });

  testWidgets('leaving a modified form asks for confirmation', (tester) async {
    await pumpFullApp(tester, location: '/jobs/new');
    await tester.enterText(
      find.widgetWithText(TextField, 'Patient (initiales ou n° de fiche)'),
      'AB',
    );
    await tester.pump();

    await tester.tap(find.text('Tableau de bord').first);
    await tester.pumpAndSettle();
    expect(find.text('Abandonner les modifications ?'), findsOneWidget);

    await tester.tap(find.text('Annuler').last);
    await tester.pumpAndSettle();
    expect(find.text('Nouveau dossier'), findsWidgets);

    await tester.tap(find.text('Tableau de bord').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Abandonner'));
    await tester.pumpAndSettle();
    expect(find.text('Abandonner les modifications ?'), findsNothing);
  });

  testWidgets('history page lists events and opens the dossier', (
    tester,
  ) async {
    await pumpFullApp(tester, location: AppDestination.jobs.path);
    await tester.tap(find.text('Nouveau dossier'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Patient (initiales ou n° de fiche)'),
      'CD',
    );
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Enregistrer'));

    await tester.tap(find.text('Historique').first);
    await tester.pumpAndSettle();
    expect(find.text('Dossier créé et affecté à –'), findsOneWidget);
    expect(find.text('1 événement(s) – page 1 sur 1'), findsOneWidget);

    await tester.tap(find.text('Dossier créé et affecté à –'));
    await tester.pumpAndSettle();
    expect(find.text('Dossier PPA-0001'), findsOneWidget);
  });

  testWidgets('team member count opens their dossiers (archived included)', (
    tester,
  ) async {
    Future<void> seed() async {
      await _addTeam();
      final amine = (await sl<TeamRepository>().getAll()).valueOrNull!
          .firstWhere((m) => m.fullName == 'Amine');
      await sl<CreateJob>()(testDraft(prosthetistId: amine.id));
      final second = (await sl<CreateJob>()(
        testDraft(number: 'PPA-0002', prosthetistId: amine.id),
      )).valueOrNull!;
      await sl<SetJobArchived>()(second.id, archived: true);
      await sl<CreateJob>()(testDraft(number: 'PPA-0003'));
    }

    await pumpFullApp(tester, location: AppDestination.team.path, seed: seed);
    await tester.tap(find.text('2 dossier(s)'));
    await tester.pumpAndSettle();

    expect(find.text('Dossiers de Amine (actifs et archivés)'), findsOneWidget);
    expect(find.text('2 dossier(s)'), findsOneWidget);
    expect(find.text('PPA-0003'), findsNothing);
  });

  testWidgets('list filters: overdue only and search', (tester) async {
    Future<void> seed() async {
      await sl<CreateJob>()(
        testDraft(patient: 'Hélène', expected: LocalDate(2027, 1, 1)),
      );
      await sl<CreateJob>()(testDraft(number: 'PPA-0002', patient: 'Marc'));
    }

    await pumpFullApp(
      tester,
      location: AppDestination.jobs.path,
      seed: seed,
      now: DateTime(2027, 1, 10),
    );
    expect(find.text('2 dossier(s)'), findsOneWidget);
    expect(find.text('01/01/2027 (en retard)'), findsOneWidget);

    await tester.tap(find.text('En retard seulement'));
    await tester.pumpAndSettle();
    expect(find.text('1 dossier(s)'), findsOneWidget);
    expect(find.text('Hélène'), findsOneWidget);

    await tester.tap(find.text('Effacer les filtres'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Patient'),
      'marc',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('1 dossier(s)'), findsOneWidget);
    expect(find.text('PPA-0002'), findsOneWidget);
  });

  testWidgets('Ctrl+F focuses the number search, Ctrl+N opens the form', (
    tester,
  ) async {
    await pumpFullApp(tester, location: AppDestination.jobs.path);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.widgetWithText(TextFormField, 'N° de dossier'),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isTrue);

    // Ctrl+N still works while typing in the search field.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.text('PPA-0001'), findsOneWidget);
  });

  testWidgets('filters are remembered when coming back to the list', (
    tester,
  ) async {
    Future<void> seed() async {
      await sl<CreateJob>()(
        testDraft(patient: 'Hélène', expected: LocalDate(2027, 1, 1)),
      );
      await sl<CreateJob>()(testDraft(number: 'PPA-0002', patient: 'Marc'));
    }

    await pumpFullApp(
      tester,
      location: AppDestination.jobs.path,
      seed: seed,
      now: DateTime(2027, 1, 10),
    );
    await tester.tap(find.text('En retard seulement'));
    await tester.pumpAndSettle();
    expect(find.text('1 dossier(s)'), findsOneWidget);

    await tester.tap(find.text(AppDestination.dashboard.label).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppDestination.jobs.label).first);
    await tester.pumpAndSettle();

    expect(find.text('1 dossier(s)'), findsOneWidget);
    expect(find.text('Hélène'), findsOneWidget);
  });
}
