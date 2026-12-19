import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_environment.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../shared/models/load_status.dart';
import '../../domain/entities/app_settings_snapshot.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';
import '../widgets/number_setting_field.dart';
import '../widgets/operator_selector.dart';

/// "Paramètres" page. The operator section needs an `OperatorCubit` above
/// it (provided by the shell).
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    this.onRestore,
    this.environment = AppEnvironment.prod,
    super.key,
  });

  /// Shown under Application → Environnement.
  final AppEnvironment environment;

  /// Opens "Restaurer une sauvegarde".
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: (a, b) => b.notice != null && a.notice != b.notice,
      listener: (context, state) => showAppSnackBar(
        context,
        state.notice!.message,
        isError: state.notice!.isError,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(
            title: 'Paramètres',
            subtitle:
                'Préférences de l’application. Toutes les données restent '
                'sur cet ordinateur.',
          ),
          Expanded(
            child: BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, state) => switch (state.status) {
                LoadStatus.loading => const LoadingState(),
                LoadStatus.failure => ErrorState(
                  message: state.errorMessage ?? '',
                ),
                LoadStatus.ready => _SettingsContent(
                  environment: environment,
                  state: state,
                  onRestore: onRestore,
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsContent extends StatelessWidget {
  const _SettingsContent({
    required this.state,
    required this.environment,
    this.onRestore,
  });

  final SettingsState state;
  final AppEnvironment environment;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final settings = state.settings!;
    final info = state.databaseInfo;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionCard(
                title: 'Opérateur actuel',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Hint(
                      'Nom enregistré dans l’historique de chaque '
                      'modification. Ce n’est pas un compte : aucun mot de '
                      'passe n’est demandé.',
                    ),
                    SizedBox(height: 10),
                    SizedBox(width: 360, child: OperatorSelector()),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Dossiers',
                child: NumberSettingField(
                  label: 'Délai de livraison par défaut',
                  value: settings.defaultDeliveryDays,
                  min: AppSettingsSnapshot.minDeliveryDays,
                  max: AppSettingsSnapshot.maxDeliveryDays,
                  onSave: cubit.setDefaultDeliveryDays,
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Sauvegardes',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      label: 'Dossier',
                      value: state.backupFolder,
                      note: settings.backupFolder == null ? 'par défaut' : null,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: cubit.chooseBackupFolder,
                          icon: const Icon(Icons.folder_outlined),
                          label: const Text('Choisir un dossier…'),
                        ),
                        if (settings.backupFolder != null)
                          TextButton(
                            onPressed: cubit.resetBackupFolder,
                            child: const Text('Dossier par défaut'),
                          ),
                        TextButton.icon(
                          onPressed: cubit.openBackupFolder,
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('Ouvrir le dossier'),
                        ),
                        if (onRestore != null)
                          OutlinedButton.icon(
                            onPressed: onRestore,
                            icon: const Icon(Icons.restore),
                            label: const Text('Restaurer une sauvegarde…'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    NumberSettingField(
                      label: 'Copies automatiques conservées',
                      value: settings.backupRetentionDays,
                      min: AppSettingsSnapshot.minRetentionDays,
                      max: AppSettingsSnapshot.maxRetentionDays,
                      onSave: cubit.setBackupRetentionDays,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Base de données',
                trailing: IconButton(
                  tooltip: 'Actualiser',
                  onPressed: cubit.refreshDatabaseInfo,
                  icon: const Icon(Icons.refresh),
                ),
                child: info == null
                    ? const _Hint('Lecture des informations…')
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _InfoRow(label: 'Fichier', value: info.filePath),
                          _InfoRow(
                            label: 'Taille',
                            value: formatFileSize(info.sizeBytes),
                          ),
                          _InfoRow(
                            label: 'Dossiers enregistrés',
                            value: '${info.jobCount}',
                          ),
                          _InfoRow(
                            label: 'Version du schéma',
                            value: '${info.schemaVersion}',
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: cubit.openDatabaseFolder,
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Ouvrir le dossier'),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Application',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _InfoRow(
                      label: 'Version',
                      value: AppConstants.appVersion,
                    ),
                    _InfoRow(label: 'Environnement', value: environment.label),
                    const _InfoRow(
                      label: 'Fonctionnement',
                      value: 'Entièrement hors ligne, sans compte en ligne',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.note});

  final String label;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 190,
            child: Text(label, style: const TextStyle(color: AppColors.muted)),
          ),
          Expanded(
            child: SelectableText(note == null ? value : '$value ($note)'),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: AppColors.muted),
  );
}
