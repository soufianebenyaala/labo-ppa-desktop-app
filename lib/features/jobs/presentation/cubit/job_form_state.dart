import 'package:equatable/equatable.dart';

import '../../../../shared/models/load_status.dart';
import '../../../prosthesis_types/domain/entities/prosthesis_type.dart';
import '../../domain/entities/job_draft.dart';
import 'member_option.dart';

final class JobFormState extends Equatable {
  const JobFormState({
    this.status = LoadStatus.loading,
    this.jobId,
    this.draft,
    this.initialDraft,
    this.practitioners = const [],
    this.prosthetists = const [],
    this.types = const [],
    this.errors = const {},
    this.generalError,
    this.isSaving = false,
    this.savedJobId,
    this.loadError,
  });

  final LoadStatus status;

  /// `null` when creating.
  final String? jobId;
  final JobDraft? draft;
  final JobDraft? initialDraft;
  final List<MemberOption> practitioners;
  final List<MemberOption> prosthetists;

  /// All types (the form shows active ones plus the dossier's own label).
  final List<ProsthesisType> types;

  /// French error per field (see `JobFields`).
  final Map<String, String> errors;
  final String? generalError;
  final bool isSaving;

  /// Set once saved: the page closes.
  final String? savedJobId;
  final String? loadError;

  bool get isEdit => jobId != null;
  bool get isDirty => draft != initialDraft;

  JobFormState copyWith({
    LoadStatus? status,
    JobDraft? draft,
    JobDraft? initialDraft,
    List<MemberOption>? practitioners,
    List<MemberOption>? prosthetists,
    List<ProsthesisType>? types,
    Map<String, String>? errors,
    String? Function()? generalError,
    bool? isSaving,
    String? savedJobId,
    String? loadError,
  }) => JobFormState(
    status: status ?? this.status,
    jobId: jobId,
    draft: draft ?? this.draft,
    initialDraft: initialDraft ?? this.initialDraft,
    practitioners: practitioners ?? this.practitioners,
    prosthetists: prosthetists ?? this.prosthetists,
    types: types ?? this.types,
    errors: errors ?? this.errors,
    generalError: generalError == null ? this.generalError : generalError(),
    isSaving: isSaving ?? this.isSaving,
    savedJobId: savedJobId ?? this.savedJobId,
    loadError: loadError ?? this.loadError,
  );

  @override
  List<Object?> get props => [
    status,
    jobId,
    draft,
    initialDraft,
    practitioners,
    prosthetists,
    types,
    errors,
    generalError,
    isSaving,
    savedJobId,
    loadError,
  ];
}
