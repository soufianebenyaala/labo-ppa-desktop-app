import 'package:equatable/equatable.dart';

/// One bar of a statistics panel.
final class NamedCount extends Equatable {
  const NamedCount(this.name, this.count, {this.isInactive = false});

  final String name;
  final int count;

  /// The member is no longer active (shown with a note).
  final bool isInactive;

  @override
  List<Object?> get props => [name, count, isInactive];
}

/// A dossier flagged for rework, for the "Motifs de reprise" list.
final class ReworkReasonLine extends Equatable {
  const ReworkReasonLine({
    required this.dossierNumber,
    this.reason,
    this.prosthetistName,
    this.practitionerName,
  });

  final String dossierNumber;
  final String? reason;
  final String? prosthetistName;
  final String? practitionerName;

  @override
  List<Object?> get props => [
    dossierNumber,
    reason,
    prosthetistName,
    practitionerName,
  ];
}

/// Prosthetist × prosthesis type counts (upper and lower counted
/// separately, as in the prototype).
final class TypeMatrix extends Equatable {
  const TypeMatrix({
    required this.types,
    required this.prosthetists,
    required this.cells,
  });

  final List<String> types;
  final List<String> prosthetists;

  /// `cells[row][column]`: row = prosthetist, column = type.
  final List<List<int>> cells;

  bool get isEmpty => types.isEmpty || prosthetists.isEmpty;

  @override
  List<Object?> get props => [types, prosthetists, cells];
}

/// Every figure of the "Statistiques" page (prototype `statsView`,
/// L327–354), for the dossiers selected by a query.
final class StatisticsReport extends Equatable {
  const StatisticsReport({
    required this.total,
    required this.received,
    required this.inProgress,
    required this.completed,
    required this.rework,
    required this.overdue,
    required this.byProsthetist,
    required this.inProgressByProsthetist,
    required this.completedByProsthetist,
    required this.reworkByProsthetist,
    required this.overdueByProsthetist,
    required this.byType,
    required this.matrix,
    required this.byPractitioner,
    required this.reworkByPractitioner,
    required this.overdueByPractitioner,
    required this.byStatus,
    required this.reworkReasons,
  });

  final int total;
  final int received;
  final int inProgress;
  final int completed;
  final int rework;
  final int overdue;

  /// `round(rework / total × 100)`, 0 without dossiers.
  int get reworkPercent => total == 0 ? 0 : (rework * 100 / total).round();

  final List<NamedCount> byProsthetist;
  final List<NamedCount> inProgressByProsthetist;
  final List<NamedCount> completedByProsthetist;
  final List<NamedCount> reworkByProsthetist;
  final List<NamedCount> overdueByProsthetist;
  final List<NamedCount> byType;
  final TypeMatrix matrix;
  final List<NamedCount> byPractitioner;
  final List<NamedCount> reworkByPractitioner;
  final List<NamedCount> overdueByPractitioner;
  final List<NamedCount> byStatus;
  final List<ReworkReasonLine> reworkReasons;

  @override
  List<Object?> get props => [
    total,
    received,
    inProgress,
    completed,
    rework,
    overdue,
    byProsthetist,
    inProgressByProsthetist,
    completedByProsthetist,
    reworkByProsthetist,
    overdueByProsthetist,
    byType,
    matrix,
    byPractitioner,
    reworkByPractitioner,
    overdueByPractitioner,
    byStatus,
    reworkReasons,
  ];
}
