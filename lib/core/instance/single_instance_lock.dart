import 'dart:io';

import 'package:path/path.dart' as p;

/// Guarantees that only one Labo PPA window writes to the database, like
/// the prototype's one-tab rule (ADR-014).
///
/// The lock is an exclusive OS lock on a file in the application-data
/// folder. The OS releases it automatically if the app crashes.
final class SingleInstanceLock {
  SingleInstanceLock._(this._handle);

  /// Name of the lock file inside the application-data folder.
  static const String fileName = 'labo_ppa.lock';

  final RandomAccessFile _handle;
  bool _released = false;

  /// Lock file path inside [directory].
  static File lockFileIn(Directory directory) =>
      File(p.join(directory.path, fileName));

  /// Takes the lock, or returns `null` if another instance holds it.
  static Future<SingleInstanceLock?> tryAcquire(File lockFile) async {
    final handle = await lockFile.open(mode: FileMode.append);
    try {
      await handle.lock(FileLock.exclusive);
      return SingleInstanceLock._(handle);
    } on FileSystemException {
      await handle.close();
      return null;
    }
  }

  /// Releases the lock (at exit).
  Future<void> release() async {
    if (_released) {
      return;
    }
    _released = true;
    await _handle.unlock();
    await _handle.close();
  }
}
