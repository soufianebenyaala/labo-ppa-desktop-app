import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_card.dart';
import '../../domain/entities/backup_preview.dart';
import '../cubit/restore_cubit.dart';

/// "Restaurer une sauvegarde" page, opened from Paramètres.
class RestorePage extends StatelessWidget {
  const RestorePage({required this.onBack, super.key});

  /// Returns to Paramètres.
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Restaurer une sauvegarde',
          subtitle:
              'Fichier de sauvegarde Labo PPA (.json), y compris ceux de '
              'l’ancienne version HTML.',
          actions: [
            TextButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Paramètres'),
            ),
          ],
        ),
        Expanded(
          child: BlocBuilder<RestoreCubit, RestoreState>(
            builder: (context, state) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
              child: Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: _RestoreContent(state: state),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RestoreContent extends StatelessWidget {
  const _RestoreContent({required this.state});

  final RestoreState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RestoreCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.errorMessage != null) ...[
          _Message(text: state.errorMessage!, isError: true),
          const SizedBox(height: 16),
        ],
        switch (state.step) {
          RestoreStep.choose => SectionCard(
            title: '1. Choisir le fichier',
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: cubit.chooseFile,
                icon: const Icon(Icons.file_open_outlined),
                label: const Text('Choisir une sauvegarde…'),
              ),
            ),
          ),
          RestoreStep.reading || RestoreStep.applying => const SizedBox(
            height: 200,
            child: LoadingState(),
          ),
          RestoreStep.preview => _PreviewCard(preview: state.preview!),
          RestoreStep.done => _DoneCard(state: state),
        },
      ],
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.preview});

  final BackupPreview preview;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RestoreCubit>();
    final data = preview.data;
    final plan = preview.mergePlan;
    return SectionCard(
      title: '2. Vérifier le contenu',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Row('Fichier', preview.path),
          _Row('Format', switch (preview.format) {
            BackupFormat.v1 => 'Sauvegarde Labo PPA',
            BackupFormat.legacyPrototype => 'Ancienne version HTML (convertie)',
          }),
          if (preview.createdAt != null)
            _Row('Créée le', formatDateTime(preview.createdAt!)),
          _Row(
            'Contenu',
            '${data.jobs.length} dossier(s), ${data.members.length} '
                'personne(s), ${data.types.length} type(s) de prothèse, '
                '${data.historyCount} ligne(s) d’historique',
          ),
          if (preview.legacyNotes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Corrections faites pendant la lecture :',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            for (final note in preview.legacyNotes) Text('• $note'),
          ],
          const Divider(height: 28),
          Text(
            'Ajouter à mes données',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            plan.isEmpty ? 'Rien de nouveau à ajouter.' : '${plan.summary}.',
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: plan.isEmpty
                ? null
                : () => _confirmMerge(context, cubit),
            icon: const Icon(Icons.playlist_add),
            label: const Text('Ajouter à mes données'),
          ),
          const Divider(height: 28),
          Text(
            'Remplacer toutes mes données',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          const Text(
            'Toutes les données actuelles sont remplacées par celles du '
            'fichier. Une copie de sécurité est enregistrée avant.',
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
                onPressed: () => _confirmReplace(context, cubit),
                icon: const Icon(Icons.restore),
                label: const Text('Remplacer toutes mes données'),
              ),
              TextButton(
                onPressed: cubit.restart,
                child: const Text('Choisir un autre fichier'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmMerge(BuildContext context, RestoreCubit cubit) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Ajouter à mes données ?',
      message:
          '${preview.mergePlan.summary}. Une copie de sécurité des données '
          'actuelles est enregistrée avant.',
      confirmLabel: 'Ajouter',
    );
    if (ok) {
      await cubit.apply(replace: false);
    }
  }

  /// Double confirmation, as in the prototype.
  Future<void> _confirmReplace(BuildContext context, RestoreCubit cubit) async {
    final first = await showConfirmDialog(
      context,
      title: 'Remplacer toutes les données ?',
      message:
          'Les ${preview.data.jobs.length} dossier(s) du fichier remplaceront '
          'toutes les données actuelles (dossiers, équipe, types, '
          'historique). Une copie de sécurité est enregistrée avant.',
      confirmLabel: 'Continuer',
      destructive: true,
    );
    if (!first || !context.mounted) {
      return;
    }
    final second = await showConfirmDialog(
      context,
      title: 'Confirmer le remplacement',
      message:
          'Dernière confirmation : les données actuelles ne seront plus '
          'visibles dans l’application. Elles resteront dans la copie de '
          'sécurité.',
      confirmLabel: 'Remplacer',
      destructive: true,
    );
    if (second) {
      await cubit.apply(replace: true);
    }
  }
}

class _DoneCard extends StatelessWidget {
  const _DoneCard({required this.state});

  final RestoreState state;

  @override
  Widget build(BuildContext context) {
    final report = state.report!;
    return SectionCard(
      title: '3. Terminé',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Message(
            text: state.replaced
                ? 'Données remplacées : ${report.jobCount} dossier(s).'
                : 'Ajout terminé : ${report.jobCount} dossier(s) ajouté(s).',
          ),
          const SizedBox(height: 12),
          _Row('Copie de sécurité', report.safetyCopyPath),
          if (report.databaseCopyPath != null)
            _Row('Copie de la base', report.databaseCopyPath!),
          const SizedBox(height: 8),
          TextButton(
            onPressed: context.read<RestoreCubit>().restart,
            child: const Text('Restaurer un autre fichier'),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.isError = false});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.red : AppColors.green;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isError ? AppColors.redTint : AppColors.greenTint,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: color,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(label, style: const TextStyle(color: AppColors.muted)),
          ),
          Expanded(child: SelectableText(value)),
        ],
      ),
    );
  }
}
