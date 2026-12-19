import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/widgets/empty_state.dart';
import 'theme/app_theme.dart';

/// Minimal application shown when Labo PPA cannot start safely (for example
/// the database file cannot be opened). Nothing is modified on disk.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({
    required this.message,
    this.filePath,
    this.logFilePath,
    super.key,
  });

  /// French explanation for the user.
  final String message;

  /// File concerned, shown so it can be copied or checked.
  final String? filePath;

  /// Log file with technical details.
  final String? logFilePath;

  static const String title = 'Labo PPA ne peut pas démarrer';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: Scaffold(
        body: EmptyState(
          icon: Icons.error_outline,
          title: title,
          message: [
            message,
            if (filePath != null) 'Fichier : $filePath',
            if (logFilePath != null) 'Détails techniques : $logFilePath',
            'Aucune donnée n’a été modifiée ni supprimée. Fermez l’application '
                'puis rouvrez-la. Si le problème persiste, gardez une copie de '
                'ce fichier avant toute autre opération.',
          ].join('\n\n'),
        ),
      ),
    );
  }
}
