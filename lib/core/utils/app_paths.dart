import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Local folders used by the application.
///
/// On Windows [supportDirectory] is the per-user application-data folder
/// (`%APPDATA%\<CompanyName>\<ProductName>`, from the Windows runner's
/// version resource). It is never the installation, temporary or project
/// folder. See docs/ARCHITECTURE.md §10.
final class AppPaths {
  const AppPaths({required this.supportDirectory, this.documentsDirectory});

  /// Resolves the real folders and creates them if needed.
  static Future<AppPaths> resolve() async {
    final support = await getApplicationSupportDirectory();
    Directory? documents;
    try {
      documents = await getApplicationDocumentsDirectory();
    } on MissingPlatformDirectoryException {
      documents = null;
    }
    final paths = AppPaths(
      supportDirectory: support,
      documentsDirectory: documents,
    );
    await paths.ensureCreated();
    return paths;
  }

  /// Root folder for the database, logs and lock file.
  final Directory supportDirectory;

  /// The user's "Documents" folder, if Windows reports one.
  final Directory? documentsDirectory;

  /// Default folder for backups: `Documents\Labo PPA\Sauvegardes`, or a
  /// `backups` folder next to the database if there is no Documents folder.
  Directory get defaultBackupDirectory => documentsDirectory == null
      ? Directory(p.join(supportDirectory.path, 'backups'))
      : Directory(p.join(documentsDirectory!.path, 'Labo PPA', 'Sauvegardes'));

  /// Folder for rotating log files.
  Directory get logsDirectory =>
      Directory(p.join(supportDirectory.path, 'logs'));

  /// Creates the folders that must exist before the app starts.
  Future<void> ensureCreated() async {
    await supportDirectory.create(recursive: true);
    await logsDirectory.create(recursive: true);
  }
}
