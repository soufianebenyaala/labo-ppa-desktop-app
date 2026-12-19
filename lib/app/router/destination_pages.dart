import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/coming_soon_page.dart';
import '../../features/prosthesis_types/presentation/cubit/prosthesis_types_cubit.dart';
import '../../features/prosthesis_types/presentation/pages/prosthesis_types_page.dart';
import '../../features/settings/presentation/cubit/operator_cubit.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/widgets/operator_selector.dart';
import '../../features/team/presentation/cubit/team_cubit.dart';
import '../../features/team/presentation/pages/team_page.dart';
import '../di/injection.dart';
import 'app_destination.dart';

/// Builds the page shown for [destination], with its Cubit from GetIt.
Widget buildDestinationPage(AppDestination destination) {
  return switch (destination) {
    AppDestination.team => BlocProvider(
      create: (_) => sl<TeamCubit>()..start(),
      child: const TeamPage(),
    ),
    AppDestination.prosthesisTypes => BlocProvider(
      create: (_) => sl<ProsthesisTypesCubit>()..start(),
      child: const ProsthesisTypesPage(),
    ),
    AppDestination.settings => BlocProvider(
      create: (_) => sl<SettingsCubit>()..start(),
      child: const SettingsPage(),
    ),
    _ => ComingSoonPage(
      title: destination.label,
      plannedContent: destination.plannedContent,
    ),
  };
}

/// Wraps the shell with app-wide Cubits (the operator, shown in the sidebar
/// footer and in Paramètres).
Widget buildShellScope(Widget child) =>
    BlocProvider(create: (_) => sl<OperatorCubit>()..start(), child: child);

/// Sidebar footer: the "Connecté en tant que" selector.
Widget buildSidebarFooter() => const OperatorSelector();
