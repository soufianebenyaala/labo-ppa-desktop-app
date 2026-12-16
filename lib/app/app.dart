import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import 'theme/app_theme.dart';

/// Root widget of Labo PPA.
class LaboPpaApp extends StatelessWidget {
  const LaboPpaApp({required this.router, super.key});

  final GoRouter router;

  static const Locale locale = Locale('fr', 'FR');

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: locale,
      supportedLocales: const [locale],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
    );
  }
}
