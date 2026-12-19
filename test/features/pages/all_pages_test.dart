import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/router/app_destination.dart';
import 'package:labo_ppa/core/widgets/empty_state.dart';
import 'package:labo_ppa/core/widgets/error_state.dart';
import 'package:labo_ppa/core/widgets/loading_state.dart';
import 'package:labo_ppa/core/widgets/page_header.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// TEST-04: every page opens on an empty database, settles (no endless
/// loading), shows no error, has a title and no English words.
void main() {
  final english = RegExp(
    r'\b(the|save|cancel|delete|error|loading|search|settings|edit|'
    r'close|back|failed|unknown|null)\b',
    caseSensitive: false,
  );
  for (final destination in AppDestination.values) {
    testWidgets('${destination.name} opens on an empty database', (
      tester,
    ) async {
      await pumpFullApp(tester, location: destination.path);
      expect(tester.takeException(), isNull);
      expect(find.byType(LoadingState), findsNothing);
      expect(find.byType(ErrorState), findsNothing);
      final header = tester.widget<PageHeader>(find.byType(PageHeader).first);
      expect(header.title, isNotEmpty);
      if (destination == AppDestination.jobs ||
          destination == AppDestination.history) {
        expect(find.byType(EmptyState), findsOneWidget);
      }
      final englishTexts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
          .where(english.hasMatch)
          .toList();
      expect(englishTexts, isEmpty);
    });
  }
}
