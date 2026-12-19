import '../../../../core/utils/local_date.dart';
import '../../../history/domain/entities/history_event_type.dart';
import '../../../jobs/domain/entities/job_status.dart';
import '../../../team/domain/entities/team_role.dart';

/// Complete content of a backup, independent of the file format (v1 or
/// the HTML prototype's legacy format). All times are UTC.
final class BackupData {
  const BackupData({
    required this.members,
    required this.types,
    required this.jobs,
    required this.settings,
  });

  final List<BackupMember> members;
  final List<BackupType> types;
  final List<BackupJob> jobs;

  /// `app_settings` key/value pairs.
  final Map<String, String> settings;

  int get historyCount => jobs.fold(0, (n, j) => n + j.history.length);
}

final class BackupMember {
  const BackupMember({
    required this.id,
    required this.fullName,
    required this.role,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String fullName;
  final TeamRole role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
}

final class BackupType {
  const BackupType({
    required this.id,
    required this.label,
    required this.isActive,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String label;
  final bool isActive;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
}

final class BackupJob {
  const BackupJob({
    required this.id,
    required this.dossierNumber,
    required this.patientReference,
    required this.status,
    required this.receivedDate,
    required this.expectedDeliveryDate,
    required this.createdAt,
    required this.updatedAt,
    this.previousDossierNumber,
    this.practitionerId,
    this.prosthetistId,
    this.upperTypeId,
    this.upperTypeLabel,
    this.upperTeethCount = 0,
    this.lowerTypeId,
    this.lowerTypeLabel,
    this.lowerTeethCount = 0,
    this.needsRework = false,
    this.reworkReason,
    this.archivedAt,
    this.history = const [],
  });

  final String id;
  final String dossierNumber;
  final String? previousDossierNumber;
  final String patientReference;
  final String? practitionerId;
  final String? prosthetistId;
  final String? upperTypeId;
  final String? upperTypeLabel;
  final int upperTeethCount;
  final String? lowerTypeId;
  final String? lowerTypeLabel;
  final int lowerTeethCount;
  final JobStatus status;
  final LocalDate receivedDate;
  final LocalDate expectedDeliveryDate;
  final bool needsRework;
  final String? reworkReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? archivedAt;

  /// Oldest first.
  final List<BackupHistoryEntry> history;
}

final class BackupHistoryEntry {
  const BackupHistoryEntry({
    required this.id,
    required this.occurredAt,
    required this.actorName,
    required this.eventType,
    required this.message,
    this.actorMemberId,
    this.fieldName,
    this.oldValue,
    this.newValue,
  });

  final String id;
  final DateTime occurredAt;
  final String actorName;
  final String? actorMemberId;
  final HistoryEventType eventType;
  final String message;
  final String? fieldName;
  final String? oldValue;
  final String? newValue;
}
