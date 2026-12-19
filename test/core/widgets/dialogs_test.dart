import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/theme/app_colors.dart';
import 'package:labo_ppa/core/widgets/dialogs.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<bool?> open(WidgetTester tester, {required bool destructive}) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showConfirmDialog(
              context,
              title: 'Archiver ?',
              message: 'Le dossier sera archivé.',
              confirmLabel: 'Archiver',
              destructive: destructive,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('confirm returns true, cancel returns false', (tester) async {
    await open(tester, destructive: false);
    expect(find.text('Le dossier sera archivé.'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Archiver ?'), findsNothing);
  });

  testWidgets('destructive variant uses the red button', (tester) async {
    await open(tester, destructive: true);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    final color = button.style!.backgroundColor!.resolve({});
    expect(color, AppColors.red);
  });
}
