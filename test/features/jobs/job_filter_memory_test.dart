import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/features/jobs/data/preferences_job_filter_memory.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_filter.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_status.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('nothing saved yet gives no filter', () async {
    final memory = await PreferencesJobFilterMemory.create();
    expect(memory.load(), isNull);
  });

  test('saved filter is read back by a new instance (restart)', () async {
    const filter = JobFilter(
      status: JobStatus.inProgress,
      practitionerId: 'p1',
      prosthetistId: 'm1',
      rework: ReworkFilter.only,
      overdueOnly: true,
      archive: ArchiveFilter.all,
    );
    await (await PreferencesJobFilterMemory.create()).save(filter);

    final restored = (await PreferencesJobFilterMemory.create()).load()!;
    expect(restored.status, JobStatus.inProgress);
    expect(restored.practitionerId, 'p1');
    expect(restored.prosthetistId, 'm1');
    expect(restored.rework, ReworkFilter.only);
    expect(restored.overdueOnly, isTrue);
    expect(restored.archive, ArchiveFilter.all);
  });

  test('cleared values are removed, not kept from before', () async {
    final memory = await PreferencesJobFilterMemory.create();
    await memory.save(
      const JobFilter(status: JobStatus.received, practitionerId: 'p1'),
    );
    await memory.save(const JobFilter());

    final restored = (await PreferencesJobFilterMemory.create()).load()!;
    expect(restored.status, isNull);
    expect(restored.practitionerId, isNull);
    expect(restored.archive, ArchiveFilter.active);
  });

  test('dev and prod copies keep separate filters', () async {
    final prod = await PreferencesJobFilterMemory.create();
    final dev = await PreferencesJobFilterMemory.create(prefix: 'dev.');
    await dev.save(const JobFilter(status: JobStatus.completed));

    expect(prod.load(), isNull);
    expect(
      (await PreferencesJobFilterMemory.create(prefix: 'dev.')).load()!.status,
      JobStatus.completed,
    );
  });
}
