import '../../../../core/utils/text_normalizer.dart';
import '../../../team/domain/entities/team_role.dart';
import '../entities/backup_data.dart';
import '../entities/merge_plan.dart';

/// What the merge needs to know about the current data.
final class CurrentDataKeys {
  const CurrentDataKeys({
    required this.members,
    required this.typeLabels,
    required this.jobs,
  });

  final List<({String id, String fullName, TeamRole role})> members;
  final List<String> typeLabels;
  final List<({String number, String? previousNumber, String patient})> jobs;
}

/// Port of the prototype's `mergePlan()` (L418–425): people matched by
/// role and name (ignoring accents, case and "Dr"), types by label,
/// dossiers already present (same number and patient, also through the
/// previous number) skipped, empty or used numbers renumbered.
abstract final class MergePlanner {
  static MergePlan plan(BackupData incoming, CurrentDataKeys current) {
    final newMembers = <BackupMember>[];
    final idMap = <String, String>{};
    final known = [
      for (final m in current.members)
        (
          id: m.id,
          key: TextNormalizer.normalizePersonName(m.fullName),
          role: m.role,
        ),
    ];
    for (final member in incoming.members) {
      final key = TextNormalizer.normalizePersonName(member.fullName);
      final match = known
          .where((k) => k.role == member.role && k.key == key)
          .firstOrNull;
      if (match != null) {
        idMap[member.id] = match.id;
      } else {
        newMembers.add(member);
        known.add((id: member.id, key: key, role: member.role));
        idMap[member.id] = member.id;
      }
    }

    final typeKeys = {
      for (final label in current.typeLabels) TextNormalizer.normalize(label),
    };
    final newTypes = <String>[];
    for (final label in [
      for (final t in incoming.types) t.label,
      for (final j in incoming.jobs) ...[?j.upperTypeLabel, ?j.lowerTypeLabel],
    ]) {
      final key = TextNormalizer.normalize(label);
      if (key.isNotEmpty && typeKeys.add(key)) {
        newTypes.add(label.trim());
      }
    }

    String jobKey(String number, String patient) =>
        '${TextNormalizer.normalize(number)}|${TextNormalizer.normalize(patient)}';
    final present = <String>{
      for (final j in current.jobs) ...[
        jobKey(j.number, j.patient),
        if (j.previousNumber case final previous?) jobKey(previous, j.patient),
      ],
    };
    final usedNumbers = {
      for (final j in current.jobs) TextNormalizer.normalize(j.number),
    };
    final planned = <PlannedJob>[];
    var skipped = 0;
    for (final job in incoming.jobs) {
      final keys = [
        jobKey(job.dossierNumber, job.patientReference),
        if (job.previousDossierNumber case final previous?)
          jobKey(previous, job.patientReference),
      ];
      if (keys.any(present.contains)) {
        skipped++;
        continue;
      }
      present.addAll(keys);
      final number = TextNormalizer.normalize(job.dossierNumber);
      planned.add(
        PlannedJob(
          job: job,
          renumber: number.isEmpty || usedNumbers.contains(number),
        ),
      );
      usedNumbers.add(number);
    }
    return MergePlan(
      newMembers: newMembers,
      memberIdMap: idMap,
      newTypeLabels: newTypes,
      jobs: planned,
      skippedJobs: skipped,
    );
  }
}
