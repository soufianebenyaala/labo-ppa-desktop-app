import 'package:material_ui/material_ui.dart';

/// Main sections of the application, in sidebar order
/// (project instructions §8).
enum AppDestination {
  dashboard(
    path: '/dashboard',
    label: 'Tableau de bord',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
  ),
  jobs(
    path: '/jobs',
    label: 'Dossiers',
    icon: Icons.folder_outlined,
    selectedIcon: Icons.folder,
  ),
  team(
    path: '/team',
    label: 'Équipe',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups,
  ),
  prosthesisTypes(
    path: '/prosthesis-types',
    label: 'Types de prothèses',
    icon: Icons.category_outlined,
    selectedIcon: Icons.category,
  ),
  statistics(
    path: '/statistics',
    label: 'Statistiques',
    icon: Icons.bar_chart_outlined,
    selectedIcon: Icons.bar_chart,
  ),
  history(
    path: '/history',
    label: 'Historique',
    icon: Icons.history_outlined,
    selectedIcon: Icons.history,
  ),
  settings(
    path: '/settings',
    label: 'Paramètres',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
  );

  const AppDestination({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  /// Route path (English, as all code identifiers).
  final String path;

  /// French label shown in the sidebar and page header.
  final String label;

  final IconData icon;
  final IconData selectedIcon;

  /// Destination whose path is a prefix of [location], or `null`.
  static AppDestination? fromLocation(String location) {
    for (final destination in values) {
      if (location == destination.path ||
          location.startsWith('${destination.path}/')) {
        return destination;
      }
    }
    return null;
  }
}
