import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/router/app_destination.dart';
import 'package:labo_ppa/app/theme/app_theme.dart';
import 'package:labo_ppa/core/utils/local_date.dart';
import 'package:labo_ppa/features/import_export/domain/entities/import_plan.dart';
import 'package:labo_ppa/features/import_export/presentation/cubit/import_cubit.dart';
import 'package:labo_ppa/features/import_export/presentation/pages/import_page.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_status.dart';
import 'package:labo_ppa/features/team/domain/entities/team_role.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/job_fixtures.dart';
import '../../helpers/test_app.dart';

class _MockImportCubit extends MockCubit<ImportState> implements ImportCubit {}

void main() {
  final archivedLater = Job(
    id: 'x',
    dossierNumber: 'PPA-0002',
    patientReference: 'CD',
    status: JobStatus.received,
    receivedDate: LocalDate(2027, 1, 1),
    expectedDeliveryDate: LocalDate(2027, 1, 8),
    createdAt: DateTime.utc(2027),
    updatedAt: DateTime.utc(2027),
  );
  ImportPlan plan(ImportMode mode) => ImportPlan(
    mode: mode,
    adds: [PlannedAdd(line: 3, draft: testDraft(number: ''))],
    updates: const [],
    unchanged: 1,
    skipped: 0,
    rejected: const ['Ligne 5 : patient manquant'],
    notes: const ['Ligne 6 : nombre de dents « 20 » ignoré'],
    newPeople: const [ImportPerson(name: 'Sami', role: TeamRole.prosthetist)],
    newTypeLabels: const ['Gouttière'],
    unknownColumns: const ['Couleur'],
    toArchive: mode == ImportMode.replace ? [archivedLater] : const [],
  );

  Future<_MockImportCubit> pump(WidgetTester tester, ImportState state) async {
    tester.view.physicalSize = const Size(1400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = _MockImportCubit();
    when(() => cubit.state).thenReturn(state);
    when(cubit.apply).thenAnswer((_) async {});
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: BlocProvider<ImportCubit>.value(
            value: cubit,
            child: ImportPage(onBack: () {}),
          ),
        ),
      ),
    );
    return cubit;
  }

  testWidgets(
    'preview lists counts and details; import asks nothing in update mode',
    (tester) async {
      final cubit = await pump(
        tester,
        ImportState(
          step: ImportStep.preview,
          fileName: 'travaux.xlsx',
          plan: plan(ImportMode.update),
        ),
      );
      expect(find.text('Fichier : travaux.xlsx'), findsOneWidget);
      expect(find.text('• 1 dossier à ajouter'), findsOneWidget);
      expect(find.text('• 1 ligne(s) non importée(s)'), findsOneWidget);
      expect(find.text('Lignes non importées (1)'), findsOneWidget);
      expect(find.text('Personnes ajoutées à l’équipe (1)'), findsOneWidget);
      await tester.tap(find.text('Personnes ajoutées à l’équipe (1)'));
      await tester.pumpAndSettle();
      expect(find.text('• Sami – prothésiste'), findsOneWidget);

      await tester.tap(find.text('Importer'));
      await tester.pumpAndSettle();
      verify(cubit.apply).called(1);
    },
  );

  testWidgets('replace mode warns that dossiers are archived and confirms', (
    tester,
  ) async {
    final cubit = await pump(
      tester,
      ImportState(
        step: ImportStep.preview,
        fileName: 'f.csv',
        mode: ImportMode.replace,
        plan: plan(ImportMode.replace),
      ),
    );
    expect(
      find.textContaining('seront archivés (jamais supprimés)'),
      findsOneWidget,
    );
    await tester.tap(find.text('Importer'));
    await tester.pumpAndSettle();
    expect(find.text('Remplacer la liste actuelle ?'), findsOneWidget);
    await tester.tap(find.text('Annuler').last);
    await tester.pumpAndSettle();
    verifyNever(cubit.apply);
  });

  testWidgets('Dossiers page opens the import page and the export dialog', (
    tester,
  ) async {
    await pumpFullApp(tester, location: AppDestination.jobs.path);
    await tester.tap(find.text('Importer…'));
    await tester.pumpAndSettle();
    expect(find.text('Importer depuis Excel'), findsOneWidget);
    expect(find.text('Télécharger un modèle'), findsOneWidget);
    await tester.tap(find.text('Dossiers').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Exporter / imprimer…'));
    await tester.pumpAndSettle();
    expect(find.text('Tous les praticiens'), findsWidgets);
    expect(find.text('Excel'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
    expect(find.text('Imprimer'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
