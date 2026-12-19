import 'package:equatable/equatable.dart';

import '../../../jobs/domain/entities/job.dart';
import '../../../jobs/domain/entities/job_draft.dart';
import '../../../team/domain/entities/team_role.dart';

/// What to do with the current dossiers (prototype import modes).
enum ImportMode {
  /// "Ajouter les nouveaux et mettre à jour ceux de même n°" (default).
  update,

  /// "Ajouter seulement les nouveaux".
  skip,

  /// "Remplacer toute la liste actuelle": dossiers absent from the file are
  /// archived, never deleted (ADR-031).
  replace,
}

/// A team member named in the file that does not exist yet.
final class ImportPerson extends Equatable {
  const ImportPerson({required this.name, required this.role});

  /// Id used in planned drafts until the member is created.
  static String placeholderIdFor(TeamRole role, String key) =>
      'new:${role.code}:$key';

  static bool isPlaceholder(String? id) => id?.startsWith('new:') ?? false;

  final String name;
  final TeamRole role;

  @override
  List<Object?> get props => [name, role];
}

/// A new dossier. An empty number gets the next `PPA-NNNN` when applied.
/// Member ids may be [ImportPerson] placeholders; type ids are resolved
/// by label when applied.
final class PlannedAdd extends Equatable {
  const PlannedAdd({required this.line, required this.draft});

  final int line;
  final JobDraft draft;

  @override
  List<Object?> get props => [line, draft];
}

/// A change to an existing dossier.
final class PlannedUpdate extends Equatable {
  const PlannedUpdate({
    required this.line,
    required this.before,
    required this.after,
    this.unarchive = false,
  });

  final int line;
  final Job before;
  final JobDraft after;

  /// Replace mode: an archived dossier present in the file comes back.
  final bool unarchive;

  @override
  List<Object?> get props => [line, before, after, unarchive];
}

/// Preview of an import (prototype `plan`, L593–625). Nothing is changed
/// until it is applied.
final class ImportPlan extends Equatable {
  const ImportPlan({
    required this.mode,
    required this.adds,
    required this.updates,
    required this.unchanged,
    required this.skipped,
    required this.rejected,
    required this.notes,
    required this.newPeople,
    required this.newTypeLabels,
    required this.unknownColumns,
    required this.toArchive,
  });

  final ImportMode mode;
  final List<PlannedAdd> adds;
  final List<PlannedUpdate> updates;

  /// Existing dossiers found in the file with nothing to change.
  final int unchanged;

  /// Existing dossiers left as they are ("Ajouter seulement les nouveaux").
  final int skipped;

  /// "Ligne n : …" for each line not imported.
  final List<String> rejected;

  /// Values ignored or replaced by a default ("Valeurs à vérifier").
  final List<String> notes;
  final List<ImportPerson> newPeople;
  final List<String> newTypeLabels;
  final List<String> unknownColumns;

  /// Replace mode: active dossiers absent from the file.
  final List<Job> toArchive;

  /// New dossiers with neither upper nor lower type, to complete later.
  int get addsWithoutType => adds
      .where((a) => !a.draft.upper.hasType && !a.draft.lower.hasType)
      .length;

  bool get hasChanges =>
      adds.isNotEmpty || updates.isNotEmpty || toArchive.isNotEmpty;

  @override
  List<Object?> get props => [
    mode,
    adds,
    updates,
    unchanged,
    skipped,
    rejected,
    notes,
    newPeople,
    newTypeLabels,
    unknownColumns,
    toArchive,
  ];
}
