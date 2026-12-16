import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/theme/app_colors.dart';
import 'package:labo_ppa/app/theme/app_theme.dart';
import 'package:labo_ppa/core/widgets/status_tag.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpTag(WidgetTester tester, StatusTag tag) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: tag)),
    ),
  );

  testWidgets('uses the prototype colours for each tone', (tester) async {
    const expected = {
      TagTone.amber: (AppColors.amber, AppColors.amberTint),
      TagTone.teal: (AppColors.teal, AppColors.tealTint),
      TagTone.green: (AppColors.green, AppColors.greenTint),
      TagTone.red: (AppColors.red, AppColors.redTint),
    };

    for (final MapEntry(key: tone, value: colours) in expected.entries) {
      await pumpTag(tester, StatusTag(label: tone.name, tone: tone));

      final text = tester.widget<Text>(find.text(tone.name));
      final box = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.text(tone.name),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(text.style?.color, colours.$1, reason: tone.name);
      expect(
        (box.decoration as BoxDecoration).color,
        colours.$2,
        reason: tone.name,
      );
    }
  });

  test('theme uses the dark teal primary and bundled font', () {
    final theme = AppTheme.light();

    expect(theme.colorScheme.primary, AppColors.teal);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.textTheme.bodyMedium?.fontFamily, AppTheme.fontFamily);
  });
}
