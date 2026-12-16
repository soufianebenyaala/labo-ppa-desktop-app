import 'package:go_router/go_router.dart';

import '../../core/widgets/coming_soon_page.dart';
import '../../core/widgets/not_found_page.dart';
import '../shell/app_shell.dart';
import 'app_destination.dart';

/// Builds the application router: one shell (permanent sidebar) containing
/// a route per [AppDestination].
///
/// Pages are replaced by their feature implementation as each phase is
/// delivered; until then they show an explicit "à venir" state.
GoRouter createAppRouter({String? initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation ?? AppDestination.dashboard.path,
    redirect: (context, state) =>
        state.uri.path == '/' ? AppDestination.dashboard.path : null,
    errorBuilder: (context, state) => NotFoundPage(location: state.uri.path),
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          for (final destination in AppDestination.values)
            GoRoute(
              path: destination.path,
              pageBuilder: (context, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: ComingSoonPage(
                  title: destination.label,
                  plannedContent: destination.plannedContent,
                ),
              ),
            ),
        ],
      ),
    ],
  );
}
