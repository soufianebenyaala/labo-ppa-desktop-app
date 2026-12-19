import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/not_found_page.dart';
import '../shell/app_shell.dart';
import 'app_destination.dart';
import 'destination_pages.dart';

/// Builds the application router: one shell (permanent sidebar) containing
/// a route per [AppDestination].
///
/// Pages are replaced by their feature implementation as each phase is
/// delivered; until then they show an explicit "à venir" state.
///
/// [pageFor] builds each destination page; tests can replace it.
GoRouter createAppRouter({
  String? initialLocation,
  Widget Function(AppDestination destination, GoRouterState state) pageFor =
      buildDestinationPage,
  List<RouteBase> Function(AppDestination destination) subRoutes =
      buildSubRoutes,
  Widget Function(Widget shell) shellScope = buildShellScope,
  Widget? Function() sidebarFooter = buildSidebarFooter,
}) {
  return GoRouter(
    initialLocation: initialLocation ?? AppDestination.dashboard.path,
    redirect: (context, state) =>
        state.uri.path == '/' ? AppDestination.dashboard.path : null,
    errorBuilder: (context, state) => NotFoundPage(location: state.uri.path),
    routes: [
      ShellRoute(
        builder: (context, state, child) => shellScope(
          AppShell(
            location: state.uri.path,
            sidebarFooter: sidebarFooter(),
            child: child,
          ),
        ),
        routes: [
          for (final destination in AppDestination.values)
            GoRoute(
              path: destination.path,
              pageBuilder: (context, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: pageFor(destination, state),
              ),
              routes: subRoutes(destination),
            ),
        ],
      ),
    ],
  );
}
