import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../team/domain/entities/team_role.dart';
import '../../domain/entities/import_column.dart';
import '../../domain/entities/import_plan.dart';
import '../cubit/import_cubit.dart';

/// "Importer depuis Excel" page, opened from Dossiers.
class ImportPage extends StatelessWidget {
  const ImportPage({required this.onBack, super.key});

  /// Returns to the dossier list.
  final VoidCallback onBack;

  static const Map<ImportMode, String> modeLabels = {
    ImportMode.update: 'Ajouter les nouveaux et mettre à jour ceux de même n°',
    ImportMode.skip: 'Ajouter seulement les nouveaux',
    ImportMode.replace: 'Remplacer toute la liste actuelle',
  };

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImportCubit, ImportState>(
      listenWhen: (a, b) => b.notice != null && a.notice != b.notice,
      listener: (context, state) => showAppSnackBar(
        context,
        state.notice!.message,
        isError: state.notice!.isError,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Importer depuis Excel',
            subtitle:
                'Fichier .xlsx ou .csv avec une ligne de titres de colonnes. '
                'Rien n’est modifié avant votre confirmation.',
            actions: [
              TextButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Dossiers'),
              ),
            ],
          ),
          Expanded(
            child: BlocBuilder<ImportCubit, ImportState>(
              builder: (context, state) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state.errorMessage != null) ...[
                          _Banner(text: state.errorMessage!, isError: true),
                          const SizedBox(height: 16),
                        ],
                        switch (state.step) {
                          ImportStep.choose => const _ChooseCard(),
                          ImportStep.reading || ImportStep.applying =>
                            const SizedBox(height: 200, child: LoadingState()),
                          ImportStep.preview => _PreviewCard(state: state),
                          ImportStep.done => _DoneCard(state: state),
                        },
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChooseCard extends StatelessWidget {
  const _ChooseCard();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ImportCubit>();
    final known = [
      'N°',
      'Patient',
      'Prénom',
      'Praticien',
      'Prothésiste',
      'Prothèse supérieure',
      'Dents sup.',
      'Prothèse inférieure',
      'Dents inf.',
      'Statut',
      'Reçu le',
      'Livraison prévue',
      'À refaire',
      'Motif de la reprise',
    ];
    assert(known.length == ImportColumn.values.length, 'one label per column');
    return SectionCard(
      title: '1. Choisir le fichier',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Seule la colonne Patient est obligatoire.'),
          const SizedBox(height: 4),
          Text(
            'Colonnes reconnues : ${known.join(', ')}.',
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                onPressed: cubit.chooseFile,
                icon: const Icon(Icons.file_open_outlined),
                label: const Text('Choisir un fichier…'),
              ),
              OutlinedButton.icon(
                onPressed: cubit.saveTemplate,
                icon: const Icon(Icons.download_outlined),
                label: const Text('Télécharger un modèle'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.state});

  final ImportState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ImportCubit>();
    final plan = state.plan!;
    String pl(int n, String one, String many) => '$n ${n > 1 ? many : one}';
    final lines = <(String, bool)>[
      (pl(plan.adds.length, 'dossier à ajouter', 'dossiers à ajouter'), false),
      if (plan.mode != ImportMode.skip)
        (
          '${pl(plan.updates.length, 'dossier à mettre à jour', 'dossiers à mettre à jour')}, '
              '${plan.unchanged} sans changement',
          false,
        ),
      if (plan.mode == ImportMode.skip)
        (
          pl(
            plan.skipped,
            'dossier déjà présent, non modifié',
            'dossiers déjà présents, non modifiés',
          ),
          false,
        ),
      if (plan.mode == ImportMode.replace)
        (
          '${plan.toArchive.length} dossier(s) actuel(s) absent(s) du fichier '
              'seront archivés (jamais supprimés)',
          true,
        ),
      if (plan.rejected.isNotEmpty)
        ('${plan.rejected.length} ligne(s) non importée(s)', true),
      if (plan.addsWithoutType > 0)
        (
          '${plan.addsWithoutType} sans type de prothèse, à compléter ensuite',
          false,
        ),
    ];
    return SectionCard(
      title: '2. Vérifier avant d’importer',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fichier : ${state.fileName}'),
          const SizedBox(height: 12),
          SizedBox(
            width: 520,
            child: DropdownButtonFormField<ImportMode>(
              initialValue: state.mode,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Que faire des dossiers actuels ?',
              ),
              items: [
                for (final e in ImportPage.modeLabels.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (m) => cubit.setMode(m ?? ImportMode.update),
            ),
          ),
          const SizedBox(height: 12),
          for (final (text, warn) in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                '• $text',
                style: warn ? const TextStyle(color: AppColors.red) : null,
              ),
            ),
          const SizedBox(height: 8),
          _Details(title: 'Lignes non importées', items: plan.rejected),
          _Details(title: 'Valeurs à vérifier', items: plan.notes),
          _Details(
            title: 'Personnes ajoutées à l’équipe',
            items: [
              for (final x in plan.newPeople)
                '${x.name} – ${x.role == TeamRole.practitioner ? 'praticien' : 'prothésiste'}',
            ],
          ),
          _Details(
            title: 'Types de prothèse ajoutés',
            items: plan.newTypeLabels,
          ),
          _Details(
            title: 'Colonnes non reconnues, ignorées',
            items: plan.unknownColumns,
          ),
          const SizedBox(height: 12),
          const Text(
            'Une sauvegarde de vos données est enregistrée juste avant '
            'l’import.',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: cubit.restart,
                child: const Text('Annuler'),
              ),
              FilledButton.icon(
                onPressed: plan.hasChanges ? () => _confirm(context) : null,
                icon: const Icon(Icons.upload_file),
                label: const Text('Importer'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final cubit = context.read<ImportCubit>();
    if (state.mode == ImportMode.replace) {
      final ok = await showConfirmDialog(
        context,
        title: 'Remplacer la liste actuelle ?',
        message:
            '${state.plan!.toArchive.length} dossier(s) absent(s) du fichier '
            'seront archivés. Ils restent consultables dans les archives.',
        confirmLabel: 'Importer',
        destructive: true,
      );
      if (!ok) {
        return;
      }
    }
    await cubit.apply();
  }
}

class _DoneCard extends StatelessWidget {
  const _DoneCard({required this.state});

  final ImportState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ImportCubit>();
    final report = state.report!;
    return SectionCard(
      title: '3. Import terminé',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.undone)
            const _Banner(
              text:
                  'Import annulé : les données d’avant l’import sont '
                  'rétablies.',
            )
          else ...[
            _Banner(
              text:
                  '${report.added} ajouté(s), ${report.updated} mis à jour'
                  '${report.archived > 0 ? ', ${report.archived} archivé(s)' : ''}.',
            ),
            const SizedBox(height: 8),
            const Text(
              'Vérifiez la liste des dossiers. Tant que vous restez sur cette '
              'page, l’import peut être annulé.',
            ),
          ],
          const SizedBox(height: 8),
          SelectableText(
            'Sauvegarde d’avant l’import : ${report.safetyCopyPath}',
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              if (!state.undone)
                OutlinedButton.icon(
                  onPressed: cubit.undo,
                  icon: const Icon(Icons.undo),
                  label: const Text('Annuler l’import'),
                ),
              FilledButton(
                onPressed: cubit.restart,
                child: Text(state.undone ? 'Nouvel import' : 'Garder'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.title, required this.items});

  final String title;
  final List<String> items;

  static const int _shown = 200;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(left: 12, bottom: 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      title: Text('$title (${items.length})'),
      children: [
        for (final item in items.take(_shown)) Text('• $item'),
        if (items.length > _shown) const Text('…'),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, this.isError = false});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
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
              color: isError ? AppColors.red : AppColors.green,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}
