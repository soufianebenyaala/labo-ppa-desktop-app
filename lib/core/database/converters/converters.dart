import '../../../features/history/domain/entities/history_event_type.dart';
import '../../../features/jobs/domain/entities/job_status.dart';
import '../../../features/team/domain/entities/team_role.dart';
import 'coded_enum_converter.dart';

export 'coded_enum_converter.dart';
export 'local_date_converter.dart';

/// Converter instances used by the table definitions.
const teamRoleConverter = CodedEnumConverter<TeamRole>(TeamRole.values);
const jobStatusConverter = CodedEnumConverter<JobStatus>(JobStatus.values);
const historyEventTypeConverter = CodedEnumConverter<HistoryEventType>(
  HistoryEventType.values,
);
