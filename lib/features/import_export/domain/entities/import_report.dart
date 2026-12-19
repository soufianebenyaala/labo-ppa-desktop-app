import 'package:equatable/equatable.dart';

/// Outcome of an applied import.
final class ImportReport extends Equatable {
  const ImportReport({
    required this.added,
    required this.updated,
    required this.archived,
    required this.safetyCopyPath,
  });

  final int added;
  final int updated;

  /// Replace mode: dossiers archived because they were not in the file.
  final int archived;

  /// Backup written just before the import, used by "Annuler l'import".
  final String safetyCopyPath;

  @override
  List<Object?> get props => [added, updated, archived, safetyCopyPath];
}
