import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/startup_error_app.dart';

void main() {
  testWidgets('explains the problem in French with file and log paths', (
    tester,
  ) async {
    await tester.pumpWidget(
      const StartupErrorApp(
        message: 'Impossible d’ouvrir la base de données locale.',
        filePath: r'C:\Users\lab\AppData\Roaming\Labo PPA\labo_ppa.sqlite',
        logFilePath: r'C:\Users\lab\AppData\Roaming\Labo PPA\logs\labo_ppa.log',
      ),
    );

    expect(find.text(StartupErrorApp.title), findsOneWidget);
    final body = find.textContaining('Impossible d’ouvrir la base');
    expect(body, findsOneWidget);
    expect(find.textContaining('labo_ppa.sqlite'), findsOneWidget);
    expect(find.textContaining(r'logs\labo_ppa.log'), findsOneWidget);
    expect(
      find.textContaining('Aucune donnée n’a été modifiée'),
      findsOneWidget,
    );
  });
}
