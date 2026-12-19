import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../prosthesis_types/domain/rules/prosthesis_type_rules.dart';
import '../../domain/entities/arch_prosthesis.dart';
import '../../domain/entities/job_draft.dart';
import '../../domain/entities/job_status.dart';
import '../../domain/rules/job_draft_validator.dart';
import '../cubit/job_form_cubit.dart';
import '../cubit/job_form_state.dart';
import '../cubit/member_option.dart';
import '../job_labels.dart';

/// Fields of the dossier form, in the prototype's order.
class JobFormView extends StatefulWidget {
  const JobFormView({
    required this.state,
    required this.onSave,
    required this.onCancel,
    super.key,
  });

  final JobFormState state;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  State<JobFormView> createState() => _JobFormViewState();
}

class _JobFormViewState extends State<JobFormView> {
  late final JobDraft _initial = widget.state.draft!;
  late final _number = TextEditingController(text: _initial.dossierNumber);
  late final _patient = TextEditingController(text: _initial.patientReference);
  late final _reason = TextEditingController(text: _initial.reworkReason ?? '');

  @override
  void dispose() {
    _number.dispose();
    _patient.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<JobFormCubit>();
    final state = widget.state;
    final draft = state.draft!;
    final errors = state.errors;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, control: true):
            widget.onSave,
        const SingleActivator(LogicalKeyboardKey.escape): widget.onCancel,
      },
      child: FocusScope(
        autofocus: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionCard(
              title: 'Identification et affectation',
              child: _Grid(
                children: [
                  TextField(
                    controller: _number,
                    decoration: InputDecoration(
                      labelText: 'N° de dossier',
                      errorText: errors[JobFields.dossierNumber],
                    ),
                    maxLength: JobDraftValidator.maxNumberLength,
                    onChanged: cubit.setNumber,
                  ),
                  TextField(
                    controller: _patient,
                    autofocus: !state.isEdit,
                    decoration: InputDecoration(
                      labelText: 'Patient (initiales ou n° de fiche)',
                      errorText: errors[JobFields.patientReference],
                    ),
                    maxLength: JobDraftValidator.maxPatientLength,
                    onChanged: cubit.setPatient,
                  ),
                  _MemberDropdown(
                    label: 'Praticien',
                    options: state.practitioners,
                    value: draft.practitionerId,
                    errorText: errors[JobFields.practitioner],
                    onChanged: cubit.setPractitioner,
                  ),
                  _MemberDropdown(
                    label: 'Prothésiste affecté',
                    options: state.prosthetists,
                    value: draft.prosthetistId,
                    errorText: errors[JobFields.prosthetist],
                    onChanged: cubit.setProsthetist,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: 'Prothèses',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ArchFields(
                    title: 'Prothèse supérieure (maxillaire)',
                    arch: Arch.upper,
                    value: draft.upper,
                    options: cubit.typeOptions(Arch.upper),
                    teethError: errors[JobFields.upperTeeth],
                  ),
                  const SizedBox(height: 12),
                  _ArchFields(
                    title: 'Prothèse inférieure (mandibulaire)',
                    arch: Arch.lower,
                    value: draft.lower,
                    options: cubit.typeOptions(Arch.lower),
                    teethError: errors[JobFields.lowerTeeth],
                  ),
                  if (errors[JobFields.prosthesis] case final error?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        error,
                        style: const TextStyle(color: AppColors.red),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: 'Statut et dates',
              child: _Grid(
                children: [
                  DropdownButtonFormField<JobStatus>(
                    initialValue: draft.status,
                    decoration: const InputDecoration(labelText: 'Statut'),
                    items: [
                      for (final s in JobStatus.values)
                        DropdownMenuItem(value: s, child: Text(s.label)),
                    ],
                    onChanged: (s) => s == null ? null : cubit.setStatus(s),
                  ),
                  const SizedBox.shrink(),
                  DateField(
                    label: 'Date de réception',
                    value: draft.receivedDate,
                    onChanged: cubit.setReceivedDate,
                  ),
                  DateField(
                    label: 'Livraison prévue',
                    value: draft.expectedDeliveryDate,
                    onChanged: cubit.setExpectedDate,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: 'Reprise',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CheckboxListTile(
                    value: draft.needsRework,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text('Travail à refaire'),
                    onChanged: (v) => cubit.setRework(value: v ?? false),
                  ),
                  TextField(
                    controller: _reason,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: JobDraftValidator.maxReasonLength,
                    decoration: InputDecoration(
                      labelText: 'Motif de la reprise (facultatif)',
                      errorText: errors[JobFields.reworkReason],
                    ),
                    onChanged: cubit.setReworkReason,
                  ),
                ],
              ),
            ),
            if (state.generalError case final error?)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  error,
                  style: const TextStyle(
                    color: AppColors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: widget.onCancel,
                  child: const Text('Annuler'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: state.isSaving ? null : widget.onSave,
                  child: Text(
                    state.isSaving ? 'Enregistrement…' : 'Enregistrer',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: children[i]),
              const SizedBox(width: 16),
              Expanded(
                child: i + 1 < children.length
                    ? children[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _MemberDropdown extends StatelessWidget {
  const _MemberDropdown({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final List<MemberOption> options;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String?>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label, errorText: errorText),
      items: [
        const DropdownMenuItem<String?>(child: Text('À choisir')),
        for (final option in options)
          DropdownMenuItem<String?>(
            value: option.id,
            child: Text(option.label, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

class _ArchFields extends StatelessWidget {
  const _ArchFields({
    required this.title,
    required this.arch,
    required this.value,
    required this.options,
    this.teethError,
  });

  final String title;
  final Arch arch;
  final ArchProsthesis value;
  final List<TypeOption> options;
  final String? teethError;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<JobFormCubit>();
    final selected = value.hasType
        ? options.firstWhere(
            (o) => o.label == value.typeLabel && o.typeId == value.typeId,
            orElse: () => options.firstWhere(
              (o) => o.label == value.typeLabel,
              orElse: () => options.first,
            ),
          )
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: DropdownButtonFormField<TypeOption?>(
                initialValue: selected,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Type'),
                items: [
                  const DropdownMenuItem<TypeOption?>(child: Text('Aucune')),
                  for (final option in options)
                    DropdownMenuItem<TypeOption?>(
                      value: option,
                      child: Text(
                        option.isHistorical
                            ? '${option.label} (ancien type)'
                            : option.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (o) => cubit.setType(arch, o),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<int>(
                key: ValueKey('${arch.name}-${value.hasType}'),
                initialValue: value.teethCount.clamp(
                  0,
                  ArchProsthesis.maxTeeth,
                ),
                decoration: InputDecoration(
                  labelText: 'Nombre de dents',
                  errorText: teethError,
                ),
                items: [
                  for (var n = 0; n <= ArchProsthesis.maxTeeth; n++)
                    DropdownMenuItem(value: n, child: Text('$n')),
                ],
                onChanged: value.hasType
                    ? (n) => cubit.setTeeth(arch, n ?? 0)
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
