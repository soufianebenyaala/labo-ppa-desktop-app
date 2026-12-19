import 'dart:io';

import '../errors/failures.dart';
import '../errors/result.dart';

/// Shows a folder in the system file explorer.
abstract interface class FolderOpener {
  Future<Result<void>> open(String path);
}

/// Opens folders with Windows Explorer (or the desktop default elsewhere,
/// for development on other systems).
final class SystemFolderOpener implements FolderOpener {
  const SystemFolderOpener();

  @override
  Future<Result<void>> open(String path) async {
    if (!Directory(path).existsSync()) {
      return Result.failure(
        FileAccessFailure('Folder does not exist', path: path),
      );
    }
    try {
      final executable = Platform.isWindows
          ? 'explorer.exe'
          : Platform.isMacOS
          ? 'open'
          : 'xdg-open';
      // Explorer returns exit code 1 even on success, so only a failure to
      // start the process is reported.
      await Process.start(executable, [path], mode: ProcessStartMode.detached);
      return const Result.success(null);
    } on ProcessException catch (e, s) {
      return Result.failure(
        FileAccessFailure(
          'Cannot open folder: ${e.message}',
          path: path,
          cause: e,
          stackTrace: s,
        ),
      );
    }
  }
}
