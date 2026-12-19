import '../../../../core/errors/failures.dart';
import '../entities/arch_prosthesis.dart';
import '../entities/job_draft.dart';

/// Field names used in validation failures (and by the form to place
/// inline errors).
abstract final class JobFields {
  static const String dossierNumber = 'dossierNumber';
  static const String patientReference = 'patientReference';
  static const String prosthesis = 'prosthesis';
  static const String upperTeeth = 'upperTeeth';
  static const String lowerTeeth = 'lowerTeeth';
  static const String practitioner = 'practitioner';
  static const String prosthetist = 'prosthetist';
  static const String reworkReason = 'reworkReason';
}

/// Checks the rules of a dossier draft that need no database (prototype
/// analysis §8). Returns every problem, so the form can show them all.
abstract final class JobDraftValidator {
  static const int maxNumberLength = 40;
  static const int maxPatientLength = 120;
  static const int maxReasonLength = 500;

  /// [draft] must already be normalised.
  static List<ValidationFailure> validate(JobDraft draft) {
    final failures = <ValidationFailure>[];
    void fail(String field, ValidationCode code) =>
        failures.add(ValidationFailure(field: field, code: code));

    if (draft.dossierNumber.isEmpty) {
      fail(JobFields.dossierNumber, ValidationCode.required);
    } else if (draft.dossierNumber.length > maxNumberLength) {
      fail(JobFields.dossierNumber, ValidationCode.tooLong);
    }
    if (draft.patientReference.isEmpty) {
      fail(JobFields.patientReference, ValidationCode.required);
    } else if (draft.patientReference.length > maxPatientLength) {
      fail(JobFields.patientReference, ValidationCode.tooLong);
    }
    if (!draft.upper.hasType && !draft.lower.hasType) {
      fail(JobFields.prosthesis, ValidationCode.required);
    }
    if (!_teethValid(draft.upper)) {
      fail(JobFields.upperTeeth, ValidationCode.outOfRange);
    }
    if (!_teethValid(draft.lower)) {
      fail(JobFields.lowerTeeth, ValidationCode.outOfRange);
    }
    if ((draft.reworkReason?.length ?? 0) > maxReasonLength) {
      fail(JobFields.reworkReason, ValidationCode.tooLong);
    }
    return failures;
  }

  static bool _teethValid(ArchProsthesis arch) =>
      arch.teethCount >= 0 && arch.teethCount <= ArchProsthesis.maxTeeth;
}
