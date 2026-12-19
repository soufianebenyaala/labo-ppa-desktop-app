import 'job_status.dart';

/// French labels, identical to the prototype (`STATUS`, L111). They are
/// business vocabulary: history messages store them.
extension JobStatusLabels on JobStatus {
  String get label => switch (this) {
    JobStatus.received => 'Reçu',
    JobStatus.inProgress => 'En cours',
    JobStatus.completed => 'Terminé',
  };
}
