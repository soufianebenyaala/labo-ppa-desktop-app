import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/router/app_destination.dart';
import 'package:labo_ppa/app/theme/app_theme.dart';
import 'package:labo_ppa/core/utils/local_date.dart';
import 'package:labo_ppa/features/backup/domain/entities/backup_data.dart';
import 'package:labo_ppa/features/backup/domain/entities/backup_preview.dart';
import 'package:labo_ppa/features/backup/domain/entities/merge_plan.dart';
import 'package:labo_ppa/features/backup/presentation/cubit/restore_cubit.dart';
import 'package:labo_ppa/features/backup/presentation/pages/restore_page.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_status.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

class _MockRestoreCubit extends MockCubit<RestoreState>
    implements RestoreCubit {}

void main() {
  final job = BackupJob(
    id: 'j1',
    dossierNumber: 'PPA-0001',
    patientReference: 'AB',
    status: JobStatus.received,
    receivedDate: LocalDate(2027, 1, 1),
    expectedDeliveryDate: LocalDate(2027, 1, 8),
    createdAt: DateTime.utc(2027),
    updatedAt: DateTime.utc(2027),
  );
  final preview = BackupPreview(
    path: r'C:\sauvegardes\old.json',
    format: BackupFormat.legacyPrototype,
    data: BackupData(
      members: const [],
      types: const [],
      jobs: [job],
      settings: const {},
    ),
    mergePlan: MergePlan(
      newMembers: const [],
      memberIdMap: const {},
      newTypeLabels: const [],
      jobs: [PlannedJob(job: job, renumber: false)],
      skippedJobs: 0,
    ),
    legacyNotes: const ['Dossier sans date de réception : date du jour.'],
  );

  Future<_MockRestoreCubit> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = _MockRestoreCubit();
    when(() => cubit.state)
        .thenReturn(RestoreState(step: RestoreStep.preview, preview: preview));
    when(() => cubit.apply(replace: any(named: 'replace')))
        .thenAnswer((_) async {});
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: BlocProvider<RestoreCubit>.value(
            value: cubit,
            child: RestorePage(onBack: () {}),
          ),
        ),
      ),
    );
    return cubit;
  }

  testWidgets('preview shows the content, notes and merge summary', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Ancienne version HTML (convertie)'), findsOneWidget);
    expect(find.textContaining('1 dossier(s), 0 personne(s)'), findsOneWidget);
    expect(
      find.text('• Dossier sans date de réception : date du jour.'),
      findsOneWidget,
    );
    expect(find.textContaining('1 dossier nouveau'), findsOneWidget);
  });

  testWidgets('replace needs two confirmations', (tester) async {
    final cubit = await pump(tester);
    await tester.tap(find.text('Remplacer toutes mes données').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmer le remplacement'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    verifyNever(() => cubit.apply(replace: any(named: 'replace')));

    await tester.tap(find.text('Remplacer toutes mes données').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remplacer'));
    await tester.pumpAndSettle();
    verify(() => cubit.apply(replace: true)).called(1);
  });

  testWidgets('merge asks once', (tester) async {
    final cubit = await pump(tester);
    await tester.tap(
      find.widgetWithText(FilledButton, 'Ajouter à mes données'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Ajouter'));
    await tester.pumpAndSettle();
    verify(() => cubit.apply(replace: false)).called(1);
  });

  testWidgets('sidebar copy status and restore page from Paramètres', (
    tester,
  ) async {
    await pumpFullApp(tester, location: AppDestination.settings.path);
    // No manual button: the automatic copy is written at startup.
    expect(find.text('Sauvegarder'), findsNothing);
    expect(find.textContaining('Copie automatique : '), findsOneWidget);

    await tapVisible(tester, find.text('Restaurer une sauvegarde…'));
    expect(find.text('Restaurer une sauvegarde'), findsOneWidget);
    expect(find.text('Choisir une sauvegarde…'), findsOneWidget);
    // The fake dialog is cancelled: nothing changes.
    await tester.tap(find.text('Choisir une sauvegarde…'));
    await tester.pumpAndSettle();
    expect(find.text('Choisir une sauvegarde…'), findsOneWidget);

    await tester.tap(find.text('Paramètres').last);
    await tester.pumpAndSettle();
    expect(find.text('Opérateur actuel'), findsOneWidget);
  });
}
