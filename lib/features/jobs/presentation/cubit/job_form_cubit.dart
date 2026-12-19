import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../shared/models/load_status.dart';
import '../../../prosthesis_types/domain/entities/prosthesis_type.dart';
import '../../../prosthesis_types/domain/repositories/prosthesis_type_repository.dart';
import '../../../prosthesis_types/domain/rules/prosthesis_type_rules.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../../team/domain/entities/team_member.dart';
import '../../../team/domain/entities/team_role.dart';
import '../../../team/domain/repositories/team_repository.dart';
import '../../domain/entities/arch_prosthesis.dart';
import '../../domain/entities/job.dart';
import '../../domain/entities/job_draft.dart';
import '../../domain/entities/job_status.dart';
import '../../domain/repositories/job_repository.dart';
import '../../domain/rules/job_draft_validator.dart';
import '../../domain/usecases/job_use_cases.dart';
import 'job_form_state.dart';
import 'member_option.dart';

/// Which arch a type or teeth change applies to.
enum Arch { upper, lower }

/// Create/edit form of a dossier (prototype `openJob`, L356–389).
class JobFormCubit extends Cubit<JobFormState> {
  JobFormCubit({
    required this._jobs,
    required this._team,
    required this._types,
    required this._settings,
    required this._nextNumber,
    required this._createJob,
    required this._updateJob,
    required this._clock,
    String? jobId,
  }) : super(JobFormState(jobId: jobId));

  final JobRepository _jobs;
  final TeamRepository _team;
  final ProsthesisTypeRepository _types;
  final SettingsRepository _settings;
  final GetNextDossierNumber _nextNumber;
  final CreateJob _createJob;
  final UpdateJob _updateJob;
  final Clock _clock;

  Future<void> load() async {
    final members = await _team.getAll();
    final types = await _types.getAll();
    final settings = await _settings.load();
    if (members case Err(:final failure)) {
      return _loadFailed(failure);
    }
    if (types case Err(:final failure)) {
      return _loadFailed(failure);
    }
    if (settings case Err(:final failure)) {
      return _loadFailed(failure);
    }
    final allMembers = members.valueOrNull!;
    final allTypes = types.valueOrNull!;

    JobDraft draft;
    if (state.jobId case final id?) {
      final found = await _jobs.getById(id);
      if (found case Err(:final failure)) {
        return _loadFailed(failure);
      }
      draft = found.valueOrNull!.job.toDraft();
    } else {
      final number = await _nextNumber();
      if (number case Err(:final failure)) {
        return _loadFailed(failure);
      }
      draft = _newDraft(
        number.valueOrNull!,
        allMembers.where((m) => m.isActive),
        allTypes.where((t) => t.isActive),
        settings.valueOrNull!.defaultDeliveryDays,
      );
    }
    emit(
      state.copyWith(
        status: LoadStatus.ready,
        draft: draft,
        initialDraft: draft,
        types: allTypes,
        practitioners: assignableMembers(
          allMembers.where((m) => m.role == TeamRole.practitioner),
          currentId: draft.practitionerId,
        ),
        prosthetists: assignableMembers(
          allMembers.where((m) => m.role == TeamRole.prosthetist),
          currentId: draft.prosthetistId,
        ),
      ),
    );
  }

  /// Prototype pre-fill: next number, first active practitioner and
  /// prosthetist, first type as upper, status Reçu, today, today + delay.
  JobDraft _newDraft(
    String number,
    Iterable<TeamMember> activeMembers,
    Iterable<ProsthesisType> activeTypes,
    int deliveryDays,
  ) {
    final today = LocalDate.today(_clock);
    String? firstOf(TeamRole role) =>
        activeMembers.where((m) => m.role == role).firstOrNull?.id;
    final firstType = activeTypes.firstOrNull;
    return JobDraft(
      dossierNumber: number,
      patientReference: '',
      practitionerId: firstOf(TeamRole.practitioner),
      prosthetistId: firstOf(TeamRole.prosthetist),
      upper: firstType == null
          ? ArchProsthesis.none
          : ArchProsthesis(typeId: firstType.id, typeLabel: firstType.label),
      status: JobStatus.received,
      receivedDate: today,
      expectedDeliveryDate: today.addDays(deliveryDays),
    );
  }

  /// Type choices for [arch]: active types plus the dossier's own label.
  List<TypeOption> typeOptions(Arch arch) {
    final current = _arch(arch);
    return buildTypeOptions(
      state.types,
      currentTypeId: current?.typeId,
      currentLabel: current?.typeLabel,
    );
  }

  ArchProsthesis? _arch(Arch arch) =>
      arch == Arch.upper ? state.draft?.upper : state.draft?.lower;

  void setNumber(String value) =>
      _edit((d) => d.copyWith(dossierNumber: value), JobFields.dossierNumber);

  void setPatient(String value) => _edit(
    (d) => d.copyWith(patientReference: value),
    JobFields.patientReference,
  );

  void setPractitioner(String? id) => _edit(
    (d) => d.copyWith(practitionerId: () => id),
    JobFields.practitioner,
  );

  void setProsthetist(String? id) =>
      _edit((d) => d.copyWith(prosthetistId: () => id), JobFields.prosthetist);

  /// `null` = "Aucune".
  void setType(Arch arch, TypeOption? option) {
    final current = _arch(arch) ?? ArchProsthesis.none;
    final next = option == null
        ? ArchProsthesis.none
        : ArchProsthesis(
            typeId: option.typeId,
            typeLabel: option.label,
            teethCount: current.teethCount,
          );
    _edit(
      (d) => arch == Arch.upper
          ? d.copyWith(upper: next)
          : d.copyWith(lower: next),
      JobFields.prosthesis,
    );
  }

  void setTeeth(Arch arch, int count) {
    final current = _arch(arch) ?? ArchProsthesis.none;
    final next = ArchProsthesis(
      typeId: current.typeId,
      typeLabel: current.typeLabel,
      teethCount: count,
    );
    _edit(
      (d) => arch == Arch.upper
          ? d.copyWith(upper: next)
          : d.copyWith(lower: next),
      arch == Arch.upper ? JobFields.upperTeeth : JobFields.lowerTeeth,
    );
  }

  void setStatus(JobStatus status) => _edit((d) => d.copyWith(status: status));

  void setReceivedDate(LocalDate date) =>
      _edit((d) => d.copyWith(receivedDate: date));

  void setExpectedDate(LocalDate date) =>
      _edit((d) => d.copyWith(expectedDeliveryDate: date));

  void setRework({required bool value}) =>
      _edit((d) => d.copyWith(needsRework: value));

  void setReworkReason(String value) => _edit(
    (d) => d.copyWith(reworkReason: () => value),
    JobFields.reworkReason,
  );

  Future<void> save() async {
    final draft = state.draft;
    if (draft == null || state.isSaving) {
      return;
    }
    final invalid = JobDraftValidator.validate(draft.normalized());
    if (invalid.isNotEmpty) {
      emit(
        state.copyWith(
          errors: {for (final f in invalid) f.field: fieldMessage(f)},
          generalError: () => 'Corrigez les champs signalés.',
        ),
      );
      return;
    }
    emit(state.copyWith(isSaving: true, generalError: () => null));
    final Result<Job> result = state.jobId == null
        ? await _createJob(draft)
        : await _updateJob(state.jobId!, draft);
    switch (result) {
      case Success(value: final job):
        emit(
          state.copyWith(
            isSaving: false,
            savedJobId: job.id,
            initialDraft: state.draft,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            isSaving: false,
            errors: _fieldError(failure),
            generalError: () => failureMessage(failure),
          ),
        );
    }
  }

  void _edit(JobDraft Function(JobDraft) change, [String? field]) {
    final draft = state.draft;
    if (draft == null) {
      return;
    }
    final errors = field == null || !state.errors.containsKey(field)
        ? state.errors
        : (Map.of(state.errors)..remove(field));
    emit(state.copyWith(draft: change(draft), errors: errors));
  }

  Map<String, String> _fieldError(Failure failure) => switch (failure) {
    DuplicateDossierNumberFailure() => {
      ...state.errors,
      JobFields.dossierNumber: 'Ce numéro de dossier existe déjà.',
    },
    ValidationFailure() => {
      ...state.errors,
      failure.field: fieldMessage(failure),
    },
    _ => state.errors,
  };

  void _loadFailed(Failure failure) => emit(
    state.copyWith(
      status: LoadStatus.failure,
      loadError: failureMessage(failure),
    ),
  );

  /// French message for a field error, more specific than the generic one.
  static String fieldMessage(ValidationFailure failure) => switch ((
    failure.field,
    failure.code,
  )) {
    (JobFields.dossierNumber, ValidationCode.required) =>
      'Indiquez le numéro de dossier.',
    (JobFields.patientReference, ValidationCode.required) =>
      'Indiquez le patient (initiales ou n° de fiche).',
    (JobFields.prosthesis, _) =>
      'Choisissez au moins un type de prothèse (supérieure ou '
          'inférieure).',
    (JobFields.upperTeeth || JobFields.lowerTeeth, _) => 'Entre 0 et 16 dents.',
    (
      JobFields.practitioner || JobFields.prosthetist,
      ValidationCode.inactiveReference,
    ) =>
      'Ce membre est désactivé : choisissez un membre actif.',
    _ => failureMessage(failure),
  };
}
