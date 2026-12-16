import 'package:material_ui/material_ui.dart';

/// Main sections of the application, in sidebar order
/// (project instructions §8).
enum AppDestination {
  dashboard(
    path: '/dashboard',
    label: 'Tableau de bord',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
    plannedContent:
        'Dossiers reçus, en cours, terminés, en retard et à refaire, '
        'livraisons à venir et charge de travail par prothésiste.',
  ),
  jobs(
    path: '/jobs',
    label: 'Dossiers',
    icon: Icons.folder_outlined,
    selectedIcon: Icons.folder,
    plannedContent:
        'Création, modification, affectation, statut, travaux à refaire, '
        'archivage, recherche et filtres des dossiers.',
  ),
  team(
    path: '/team',
    label: 'Équipe',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups,
    plannedContent:
        'Praticiens et prothésistes : ajout, modification, activation et '
        'désactivation.',
  ),
  prosthesisTypes(
    path: '/prosthesis-types',
    label: 'Types de prothèses',
    icon: Icons.category_outlined,
    selectedIcon: Icons.category,
    plannedContent:
        'Types de prothèses : ajout, modification, activation et '
        'désactivation.',
  ),
  statistics(
    path: '/statistics',
    label: 'Statistiques',
    icon: Icons.bar_chart_outlined,
    selectedIcon: Icons.bar_chart,
    plannedContent:
        'Dossiers par statut, praticien, prothésiste et type, travaux à '
        'refaire et retards, sur une période choisie.',
  ),
  history(
    path: '/history',
    label: 'Historique',
    icon: Icons.history_outlined,
    selectedIcon: Icons.history,
    plannedContent:
        'Toutes les modifications des dossiers : créations, statuts, '
        'affectations, dates, reprises et imports.',
  ),
  settings(
    path: '/settings',
    label: 'Paramètres',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    plannedContent:
        'Opérateur actuel, sauvegardes, informations sur la base de données '
        'et version de l’application.',
  );

  const AppDestination({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.plannedContent,
  });

  /// Route path (English, as all code identifiers).
  final String path;

  /// French label shown in the sidebar and page header.
  final String label;

  final IconData icon;
  final IconData selectedIcon;

  /// French description shown while the page is not implemented yet.
  final String plannedContent;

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
