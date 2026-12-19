import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/app_paths.dart';
import '../../core/widgets/environment_badge.dart';
import '../../core/widgets/form_exit_guard.dart';
import '../../features/backup/presentation/cubit/backup_status_cubit.dart';
import '../../features/backup/presentation/cubit/restore_cubit.dart';
import '../../features/backup/presentation/pages/restore_page.dart';
import '../../features/backup/presentation/widgets/backup_panel.dart';
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/history/presentation/cubit/history_cubit.dart';
import '../../features/history/presentation/pages/history_page.dart';
import '../../features/import_export/presentation/cubit/export_cubit.dart';
import '../../features/import_export/presentation/cubit/import_cubit.dart';
import '../../features/import_export/presentation/pages/import_page.dart';
import '../../features/import_export/presentation/widgets/export_dialog.dart';
import '../../features/jobs/domain/entities/job_filter.dart';
import '../../features/jobs/domain/repositories/job_filter_memory.dart';
import '../../features/jobs/presentation/cubit/job_details_cubit.dart';
import '../../features/jobs/presentation/cubit/job_form_cubit.dart';
import '../../features/jobs/presentation/cubit/job_list_cubit.dart';
import '../../features/jobs/presentation/job_routes.dart';
import '../../features/jobs/presentation/pages/job_details_page.dart';
import '../../features/jobs/presentation/pages/job_form_page.dart';
import '../../features/jobs/presentation/pages/jobs_page.dart';
import '../../features/prosthesis_types/presentation/cubit/prosthesis_types_cubit.dart';
import '../../features/prosthesis_types/presentation/pages/prosthesis_types_page.dart';
import '../../features/settings/presentation/cubit/operator_cubit.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/widgets/operator_selector.dart';
import '../../features/statistics/presentation/cubit/statistics_cubit.dart';
import '../../features/statistics/presentation/pages/statistics_page.dart';
import '../../features/team/presentation/cubit/team_cubit.dart';
import '../../features/team/presentation/pages/team_page.dart';
import '../di/injection.dart';
import 'app_destination.dart';

/// Builds the page shown for [destination], with its Cubit from GetIt.
Widget buildDestinationPage(AppDestination destination, GoRouterState state) {
  return switch (destination) {
    AppDestination.dashboard => BlocProvider(
      create: (_) => sl<DashboardCubit>()..start(),
      child: const DashboardPage(),
    ),
    AppDestination.jobs => Builder(
      builder: (context) => BlocProvider(
        // A new key per query string recreates the Cubit with its filter.
        key: ValueKey(state.uri.query),
        create: (_) => sl<JobListCubit>(
          // Without parameters, the last filters used on this computer.
          param1: state.uri.queryParameters.isEmpty
              ? sl<JobFilterMemory>().load() ?? const JobFilter()
              : JobRoutes.filterFrom(state.uri.queryParameters),
        )..start(),
        child: JobsPage(
          onImport: () => context.go(JobRoutes.import),
          onExport: () =>
              showExportDialog(context, create: sl.call<ExportCubit>),
        ),
      ),
    ),
    AppDestination.team => Builder(
      builder: (context) => BlocProvider(
        create: (_) => sl<TeamCubit>()..start(),
        child: TeamPage(
          onShowJobs: (member) => context.go(JobRoutes.forMember(member.id)),
        ),
      ),
    ),
    AppDestination.prosthesisTypes => BlocProvider(
      create: (_) => sl<ProsthesisTypesCubit>()..start(),
      child: const ProsthesisTypesPage(),
    ),
    AppDestination.history => BlocProvider(
      create: (_) => sl<HistoryCubit>()..start(),
      child: const HistoryPage(),
    ),
    AppDestination.statistics => BlocProvider(
      create: (_) => sl<StatisticsCubit>()..start(),
      child: const StatisticsPage(),
    ),
    AppDestination.settings => Builder(
      builder: (context) => BlocProvider(
        create: (_) => sl<SettingsCubit>()..start(),
        child: SettingsPage(
          environment: sl<AppPaths>().environment,
          onRestore: () => context.go(settingsRestorePath),
        ),
      ),
    ),
  };
}

/// "Restaurer une sauvegarde", under Paramètres.
final String settingsRestorePath = '${AppDestination.settings.path}/restore';

Page<void> _page(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

/// Child routes of a destination (dossier form and details, restore).
List<RouteBase> buildSubRoutes(AppDestination destination) {
  if (destination == AppDestination.settings) {
    return [
      GoRoute(
        path: 'restore',
        pageBuilder: (context, state) => _page(
          state,
          BlocProvider(
            create: (_) => sl<RestoreCubit>(),
            child: RestorePage(
              onBack: () => context.go(AppDestination.settings.path),
            ),
          ),
        ),
      ),
    ];
  }
  if (destination != AppDestination.jobs) {
    return const [];
  }
  Page<void> page(GoRouterState state, Widget child) => _page(state, child);
  Widget form(String? jobId) => BlocProvider(
    create: (_) => sl<JobFormCubit>(param1: jobId)..load(),
    child: JobFormPage(exitGuard: sl<FormExitGuard>()),
  );
  Future<bool> mayLeave(BuildContext context, GoRouterState state) =>
      sl<FormExitGuard>().mayLeave();
  return [
    GoRoute(
      path: 'import',
      pageBuilder: (context, state) => page(
        state,
        BlocProvider(
          create: (_) => sl<ImportCubit>(),
          child: ImportPage(onBack: () => context.go(JobRoutes.list)),
        ),
      ),
    ),
    GoRoute(
      path: 'new',
      pageBuilder: (context, state) => page(state, form(null)),
      onExit: mayLeave,
    ),
    GoRoute(
      path: ':id',
      pageBuilder: (context, state) => page(
        state,
        BlocProvider(
          create: (_) =>
              sl<JobDetailsCubit>(param1: state.pathParameters['id'])..start(),
          child: const JobDetailsPage(),
        ),
      ),
      routes: [
        GoRoute(
          path: 'edit',
          pageBuilder: (context, state) =>
              page(state, form(state.pathParameters['id'])),
          onExit: mayLeave,
        ),
      ],
    ),
  ];
}

/// Wraps the shell with app-wide Cubits: the operator (sidebar footer and
/// Paramètres) and the backup status (button and automatic daily copy).
Widget buildShellScope(Widget child) => MultiBlocProvider(
  providers: [
    BlocProvider(create: (_) => sl<OperatorCubit>()..start()),
    BlocProvider(create: (_) => sl<BackupStatusCubit>()..start(), lazy: false),
  ],
  child: child,
);

/// Sidebar footer: backup button and "Connecté en tant que" selector.
Widget buildSidebarFooter() => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    if (sl<AppPaths>().environment.isDev) ...const [
      EnvironmentBadge(),
      SizedBox(height: 14),
    ],
    const BackupPanel(),
    const SizedBox(height: 14),
    const OperatorSelector(),
  ],
);
