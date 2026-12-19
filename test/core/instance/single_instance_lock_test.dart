import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/instance/single_instance_lock.dart';

/// Holds an exclusive lock on [path] from another process (POSIX locks are
/// per process, so a second lock from this process would always succeed).
Future<Process> _lockFromOtherProcess(String path) async {
  final process = await Process.start('python3', [
    '-c',
    'import fcntl,sys,time\n'
        'f=open(sys.argv[1],"a")\n'
        'fcntl.lockf(f,fcntl.LOCK_EX)\n'
        'print("locked",flush=True)\n'
        'time.sleep(60)',
    path,
  ]);
  await process.stdout
      .transform(utf8.decoder)
      .firstWhere((line) => line.contains('locked'));
  return process;
}

void main() {
  late Directory temp;
  late File lockFile;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('labo_ppa_lock_');
    lockFile = SingleInstanceLock.lockFileIn(temp);
  });

  tearDown(() => temp.delete(recursive: true));

  test('the first instance gets the lock and can release it', () async {
    final lock = await SingleInstanceLock.tryAcquire(lockFile);

    expect(lock, isNotNull);
    await lock!.release();
    await lock.release(); // idempotent

    final again = await SingleInstanceLock.tryAcquire(lockFile);
    expect(again, isNotNull);
    await again!.release();
  });

  test('a second instance is refused while the first holds the lock', () async {
    if (Platform.isWindows) {
      // Windows file locks are per handle: a second handle in this process
      // behaves like a second application instance.
      final first = await SingleInstanceLock.tryAcquire(lockFile);
      final second = await SingleInstanceLock.tryAcquire(lockFile);
      expect(first, isNotNull);
      expect(second, isNull);
      await first!.release();
    } else {
      final other = await _lockFromOtherProcess(lockFile.path);
      addTearDown(other.kill);

      expect(await SingleInstanceLock.tryAcquire(lockFile), isNull);
    }
  });
}
