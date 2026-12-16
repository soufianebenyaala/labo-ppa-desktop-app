import '../../../../core/utils/coded_enum.dart';

/// Workflow status of a dossier, as in the prototype
/// (`Reçu`, `En cours`, `Terminé`). Transitions are unrestricted (Q5).
enum JobStatus implements CodedEnum {
  received('received'),
  inProgress('in_progress'),
  completed('completed');

  const JobStatus(this.code);

  @override
  final String code;
}
