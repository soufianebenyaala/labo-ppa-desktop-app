import 'package:equatable/equatable.dart';

import 'backup_data.dart';

/// An incoming dossier to add, and whether it must be renumbered because
/// its number is empty or already used.
final class PlannedJob extends Equatable {
  const PlannedJob({required this.job, required this.renumber});

  final BackupJob job;
  final bool renumber;

  @override
  List<Object?> get props => [job.id, renumber];
}

/// Result of comparing a backup with the current data (prototype
/// `mergePlan`, L418–425).
final class MergePlan extends Equatable {
  const MergePlan({
    required this.newMembers,
    required this.memberIdMap,
    required this.newTypeLabels,
    required this.jobs,
    required this.skippedJobs,
  });

  /// Incoming members with no match (same role and name) to create.
  final List<BackupMember> newMembers;

  /// Incoming member id → existing member id, for matched members.
  final Map<String, String> memberIdMap;

  /// Type labels not known yet (compared without accents/case).
  final List<String> newTypeLabels;
  final List<PlannedJob> jobs;

  /// Dossiers already present (same number and patient), ignored.
  final int skippedJobs;

  bool get isEmpty =>
      newMembers.isEmpty && newTypeLabels.isEmpty && jobs.isEmpty;

  /// French summary, as in the prototype (`mSum`).
  String get summary {
    String plural(int n, String one, String many) => n > 1 ? many : one;
    final text =
        '${jobs.length} ${plural(jobs.length, 'dossier nouveau', 'dossiers nouveaux')}, '
        '${newMembers.length} ${plural(newMembers.length, 'personne', 'personnes')} et '
        '${newTypeLabels.length} ${plural(newTypeLabels.length, 'type', 'types')} '
        'de prothèse à ajouter';
    return skippedJobs == 0
        ? text
        : '$text – $skippedJobs ${plural(skippedJobs, 'dossier déjà présent, ignoré', 'dossiers déjà présents, ignorés')}';
  }

  @override
  List<Object?> get props => [
    newMembers.map((m) => m.id).toList(),
    memberIdMap,
    newTypeLabels,
    jobs,
    skippedJobs,
  ];
}
