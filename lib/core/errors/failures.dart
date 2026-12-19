import 'package:equatable/equatable.dart';

/// Typed failures returned by use cases and repositories.
///
/// [details] is a technical description for logs (English). User-facing
/// French messages are produced by `failureMessage()` in
/// `failure_messages.dart`, never from [details].
sealed class Failure extends Equatable {
  const Failure(this.details, {this.cause, this.stackTrace});

  /// Technical description intended for logs.
  final String details;

  /// Original error, if any. Not part of equality.
  final Object? cause;

  /// Stack trace of [cause], if any. Not part of equality.
  final StackTrace? stackTrace;

  @override
  List<Object?> get props => [details];
}

/// Input that breaks a business or form rule.
final class ValidationFailure extends Failure {
  const ValidationFailure({required this.field, required this.code})
    : super('Validation failed');

  @override
  String get details => 'Validation failed on "$field": ${code.name}';

  /// Name of the invalid field (English, e.g. `dossierNumber`).
  final String field;

  /// Machine-readable reason, mapped to a French message by the UI.
  final ValidationCode code;

  @override
  List<Object?> get props => [field, code];
}

/// Reasons a [ValidationFailure] can carry.
enum ValidationCode {
  required,
  tooLong,
  outOfRange,
  invalidFormat,
  duplicate,
  inactiveReference,
}

/// A dossier number that already exists.
final class DuplicateDossierNumberFailure extends Failure {
  const DuplicateDossierNumberFailure(this.dossierNumber, {super.cause})
    : super('Dossier number already exists: $dossierNumber');

  final String dossierNumber;

  @override
  List<Object?> get props => [dossierNumber];
}

/// A record that was expected but does not exist.
final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.details);
}

/// The local SQLite database failed (I/O, constraint, corruption).
final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.details, {super.cause, super.stackTrace});
}

/// The database file was written by a newer version of the application.
final class IncompatibleDatabaseVersionFailure extends Failure {
  const IncompatibleDatabaseVersionFailure({
    required this.foundVersion,
    required this.supportedVersion,
  }) : super(
         'Database schema v$foundVersion is newer than the supported '
         'v$supportedVersion',
       );

  final int foundVersion;
  final int supportedVersion;

  @override
  List<Object?> get props => [foundVersion, supportedVersion];
}

/// A local file or folder could not be read or written.
final class FileAccessFailure extends Failure {
  const FileAccessFailure(
    super.details, {
    this.path,
    super.cause,
    super.stackTrace,
  });

  final String? path;

  @override
  List<Object?> get props => [details, path];
}

/// Why an Excel/CSV file cannot be imported.
enum ImportProblem {
  /// Old `.xls` or password-protected file (OLE header).
  oldOrProtected,

  /// No row with a "Patient" column among the first rows.
  noPatientColumn,

  /// Anything else (corrupt zip, not a spreadsheet…).
  unreadable,
}

/// An Excel/CSV file that cannot be imported.
final class ImportFormatFailure extends Failure {
  const ImportFormatFailure(
    super.details, {
    this.problem = ImportProblem.unreadable,
    super.cause,
    super.stackTrace,
  });

  final ImportProblem problem;

  @override
  List<Object?> get props => [details, problem];
}

/// A backup file that is not a valid Labo PPA backup.
final class BackupFormatFailure extends Failure {
  const BackupFormatFailure(
    super.details, {
    this.reason,
    super.cause,
    super.stackTrace,
  });

  /// Precise French explanation for the user (e.g. which part is wrong).
  final String? reason;
}

/// A backup written by a newer, unknown format version.
final class UnsupportedBackupVersionFailure extends Failure {
  const UnsupportedBackupVersionFailure({
    required this.foundVersion,
    required this.maxSupportedVersion,
  }) : super(
         'Backup format version $foundVersion is newer than the supported '
         'version $maxSupportedVersion',
       );

  final int foundVersion;
  final int maxSupportedVersion;

  @override
  List<Object?> get props => [foundVersion, maxSupportedVersion];
}

/// Anything not covered above. Always logged with its cause.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.details, {super.cause, super.stackTrace});
}
