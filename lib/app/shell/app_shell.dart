import 'package:material_ui/material_ui.dart';

import '../router/app_destination.dart';
import 'sidebar.dart';

/// Desktop layout: permanent left sidebar and the current page.
class AppShell extends StatelessWidget {
  const AppShell({required this.location, required this.child, super.key});

  /// Current route path, used to highlight the sidebar entry.
  final String location;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Sidebar(selected: AppDestination.fromLocation(location)),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}
