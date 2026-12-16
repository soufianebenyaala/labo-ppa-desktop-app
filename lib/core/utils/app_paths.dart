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
  const AppPaths({required this.supportDirectory});

  /// Resolves the real folders and creates them if needed.
  static Future<AppPaths> resolve() async {
    final support = await getApplicationSupportDirectory();
    final paths = AppPaths(supportDirectory: support);
    await paths.ensureCreated();
    return paths;
  }

  /// Root folder for the database, logs and lock file.
  final Directory supportDirectory;

  /// Folder for rotating log files.
  Directory get logsDirectory =>
      Directory(p.join(supportDirectory.path, 'logs'));

  /// Creates the folders that must exist before the app starts.
  Future<void> ensureCreated() async {
    await supportDirectory.create(recursive: true);
    await logsDirectory.create(recursive: true);
  }
}
