import 'package:equatable/equatable.dart';

/// Outcome of a restore or merge.
final class RestoreReport extends Equatable {
  const RestoreReport({
    required this.jobCount,
    required this.safetyCopyPath,
    this.databaseCopyPath,
  });

  /// Dossiers restored (replace) or added (merge).
  final int jobCount;

  /// JSON copy of the data as it was before.
  final String safetyCopyPath;

  /// Copy of the database file before a replace.
  final String? databaseCopyPath;

  @override
  List<Object?> get props => [jobCount, safetyCopyPath, databaseCopyPath];
}
