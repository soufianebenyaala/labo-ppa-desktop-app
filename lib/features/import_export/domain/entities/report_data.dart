import 'package:equatable/equatable.dart';

import '../../../../core/utils/local_date.dart';
import '../../../history/domain/entities/history_entry.dart';
import '../../../jobs/domain/entities/job_list_item.dart';

/// Which dossiers an export or a printed report covers (prototype export
/// dialog: all, or one practitioner).
final class ExportScope extends Equatable {
  const ExportScope({
    this.practitionerId,
    this.practitionerName,
    this.includeArchived = false,
  });

  final String? practitionerId;
  final String? practitionerName;
  final bool includeArchived;

  bool get isSinglePractitioner => practitionerId != null;

  @override
  List<Object?> get props => [
    practitionerId,
    practitionerName,
    includeArchived,
  ];
}

/// Everything an Excel export, a PDF or a print needs (prototype
/// `repData`, L507–510).
final class ReportData extends Equatable {
  const ReportData({
    required this.scope,
    required this.today,
    required this.items,
    required this.history,
  });

  final ExportScope scope;
  final LocalDate today;

  /// Most recently received first.
  final List<JobListItem> items;

  /// Entries per dossier id, oldest first. Empty for a single-practitioner
  /// report (the prototype exports history only for "all").
  final Map<String, List<HistoryEntry>> history;

  @override
  List<Object?> get props => [scope, today, items, history];
}
