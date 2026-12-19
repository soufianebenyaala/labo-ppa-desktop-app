import 'package:equatable/equatable.dart';

/// Facts about the local database shown in Paramètres.
final class DatabaseInfo extends Equatable {
  const DatabaseInfo({
    required this.filePath,
    required this.sizeBytes,
    required this.schemaVersion,
    required this.jobCount,
  });

  final String filePath;

  /// Size of the database file plus its WAL journal.
  final int sizeBytes;
  final int schemaVersion;

  /// Dossiers stored, archived included.
  final int jobCount;

  String get folderPath {
    final index = filePath.lastIndexOf(RegExp(r'[\\/]'));
    return index < 0 ? filePath : filePath.substring(0, index);
  }

  @override
  List<Object?> get props => [filePath, sizeBytes, schemaVersion, jobCount];
}
