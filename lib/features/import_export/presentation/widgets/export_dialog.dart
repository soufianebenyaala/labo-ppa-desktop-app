import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/dialogs.dart';
import '../cubit/export_cubit.dart';

/// Opens the "Exporter / imprimer" dialog with a Cubit from [create].
Future<void> showExportDialog(
  BuildContext context, {
  required ExportCubit Function() create,
}) => showDialog<void>(
  context: context,
  builder: (_) => BlocProvider(
    create: (_) => create()..start(),
    child: const ExportDialog(),
  ),
);

/// Scope (all or one practitioner, archived or not) and the three outputs.
class ExportDialog extends StatelessWidget {
  const ExportDialog({super.key});

  static const String _all = '';

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ExportCubit, ExportState>(
      listenWhen: (a, b) => b.notice != null && a.notice != b.notice,
      listener: (context, state) => showAppSnackBar(
        context,
        state.notice!.message,
        isError: state.notice!.isError,
      ),
      builder: (context, state) {
        final cubit = context.read<ExportCubit>();
        final busy = state.busy;
        return AlertDialog(
          title: const Text('Exporter / imprimer'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: state.practitionerId ?? _all,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Dossiers'),
                  items: [
                    const DropdownMenuItem(
                      value: _all,
                      child: Text('Tous les praticiens'),
                    ),
                    for (final m in state.practitioners)
                      DropdownMenuItem(
                        value: m.id,
                        child: Text(
                          m.isActive ? m.fullName : '${m.fullName} (inactif)',
                        ),
                      ),
                  ],
                  onChanged: busy
                      ? null
                      : (v) => cubit.selectPractitioner(
                          v == null || v == _all ? null : v,
                        ),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: state.includeArchived,
                  onChanged: busy
                      ? null
                      : (v) => cubit.setIncludeArchived(v ?? false),
                  title: const Text('Inclure les dossiers archivés'),
                ),
                const SizedBox(height: 4),
                Text(
                  state.practitionerId == null
                      ? 'Le fichier Excel contient aussi l’historique des '
                            'dossiers.'
                      : 'Export d’un seul praticien : sans colonne Praticien '
                            'ni historique.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (busy) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
            OutlinedButton.icon(
              onPressed: busy ? null : cubit.printReport,
              icon: const Icon(Icons.print_outlined),
              label: const Text('Imprimer'),
            ),
            OutlinedButton.icon(
              onPressed: busy ? null : cubit.exportPdf,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('PDF'),
            ),
            FilledButton.icon(
              onPressed: busy ? null : cubit.exportExcel,
              icon: const Icon(Icons.table_view_outlined),
              label: const Text('Excel'),
            ),
          ],
        );
      },
    );
  }
}
