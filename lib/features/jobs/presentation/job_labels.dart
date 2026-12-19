import '../../../core/widgets/status_tag.dart';
import '../domain/entities/job_status.dart';

export '../domain/entities/job_status_labels.dart';

/// Colour of the status tag (prototype `tag()`: Reçu amber, En cours
/// teal, Terminé green).
extension JobStatusTone on JobStatus {
  TagTone get tone => switch (this) {
    JobStatus.received => TagTone.amber,
    JobStatus.inProgress => TagTone.teal,
    JobStatus.completed => TagTone.green,
  };
}
