import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../team/domain/entities/team_role.dart';
import '../../domain/entities/job_filter.dart';
import '../../domain/entities/job_status.dart';
import '../cubit/job_list_cubit.dart';
import '../cubit/job_list_state.dart';
import '../job_labels.dart';

/// Search fields and filters above the dossier table.
class JobFilterBar extends StatelessWidget {
  const JobFilterBar({required this.state, this.searchFocus, super.key});

  final JobListState state;

  /// Focus of the number search field (Ctrl+F).
  final FocusNode? searchFocus;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<JobListCubit>();
    final filter = state.filter;
    String memberLabel(String name, bool active) =>
        active ? name : '$name (inactif)';
    final practitioners = state.members.where(
      (m) => m.role == TeamRole.practitioner,
    );
    final prosthetists = state.members.where(
      (m) => m.role == TeamRole.prosthetist,
    );
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 190,
          child: TextFormField(
            focusNode: searchFocus,
            initialValue: filter.numberQuery,
            decoration: const InputDecoration(
              labelText: 'N° de dossier',
              prefixIcon: Icon(Icons.search, size: 18),
              isDense: true,
            ),
            onChanged: cubit.setNumberQuery,
          ),
        ),
        SizedBox(
          width: 190,
          child: TextFormField(
            initialValue: filter.patientQuery,
            decoration: const InputDecoration(
              labelText: 'Patient',
              prefixIcon: Icon(Icons.search, size: 18),
              isDense: true,
            ),
            onChanged: cubit.setPatientQuery,
          ),
        ),
        _Select<JobStatus?>(
          label: 'Statut',
          value: filter.status,
          items: {
            null: 'Tous les statuts',
            for (final s in JobStatus.values) s: s.label,
          },
          onChanged: cubit.setStatus,
        ),
        _Select<String?>(
          label: 'Praticien',
          value: filter.practitionerId,
          items: {
            null: 'Tous les praticiens',
            for (final m in practitioners)
              m.id: memberLabel(m.fullName, m.isActive),
          },
          onChanged: cubit.setPractitioner,
        ),
        _Select<String?>(
          label: 'Prothésiste',
          value: filter.prosthetistId,
          items: {
            null: 'Tous les prothésistes',
            for (final m in prosthetists)
              m.id: memberLabel(m.fullName, m.isActive),
          },
          onChanged: cubit.setProsthetist,
        ),
        _Select<ReworkFilter>(
          label: 'Reprises',
          value: filter.rework,
          items: const {
            ReworkFilter.all: 'Tous les travaux',
            ReworkFilter.only: 'À refaire seulement',
            ReworkFilter.excluded: 'Hors refaits',
          },
          onChanged: (v) => cubit.setRework(v ?? ReworkFilter.all),
        ),
        _Select<ArchiveFilter>(
          label: 'Archives',
          value: filter.archive,
          items: const {
            ArchiveFilter.active: 'Dossiers actifs',
            ArchiveFilter.archived: 'Dossiers archivés',
            ArchiveFilter.all: 'Actifs et archivés',
          },
          onChanged: (v) => cubit.setArchive(v ?? ArchiveFilter.active),
        ),
        FilterChip(
          label: const Text('En retard seulement'),
          selected: filter.overdueOnly,
          onSelected: (v) => cubit.setOverdueOnly(value: v),
        ),
        if (!filter.isDefault)
          TextButton.icon(
            onPressed: cubit.resetFilters,
            icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
            label: const Text('Effacer les filtres'),
          ),
      ],
    );
  }
}

class _Select<T> extends StatelessWidget {
  const _Select({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final Map<T, String> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: DropdownButtonFormField<T>(
        key: ValueKey('$label-$value'),
        initialValue: items.containsKey(value) ? value : null,
        isExpanded: true,
        decoration: InputDecoration(labelText: label, isDense: true),
        items: [
          for (final MapEntry(:key, value: text) in items.entries)
            DropdownMenuItem<T>(
              value: key,
              child: Text(text, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
