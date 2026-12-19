@Tags(['performance'])
library;

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/backup/data/backup_repository_impl.dart';
import 'package:labo_ppa/features/dashboard/domain/rules/dashboard_calculator.dart';
import 'package:labo_ppa/features/jobs/data/job_repository_impl.dart';
import 'package:labo_ppa/features/jobs/domain/entities/job_filter.dart';

import '../helpers/test_database.dart';
import '../helpers/test_logger.dart';

/// TEST-03: 10 000 dossiers and 100 000 history rows.
/// Targets: list filter < 200 ms, dashboard < 300 ms, backup < 5 s.
/// CI machines vary, so the assertions allow twice the target; the
/// measured times are printed.
void main() {
  const jobCount = 10000;
  const historyPerJob = 10;
  final clock = FixedClock(DateTime.utc(2027, 6, 1, 9));
  final today = LocalDate(2027, 6, 1);
  late AppDatabase db;
  late Directory temp;

  setUpAll(() async {
    temp = await Directory.systemTemp.createTemp('labo_ppa_perf_');
    db = createTestDatabase();
    final now = DateTime.utc(2027);
    await db.batch((b) {
      for (var i = 0; i < jobCount; i++) {
        final id = 'job-$i';
        b.insert(
          db.jobs,
          JobsCompanion.insert(
            id: id,
            dossierNumber: 'PPA-${(i + 1).toString().padLeft(5, '0')}',
            patientReference: 'Patient ${i % 997} ${i % 13}',
            upperTypeLabel: const Value('PPA résine'),
            upperTeethCount: const Value(2),
            status: JobStatus.values[i % JobStatus.values.length],
            receivedDate: LocalDate(2027, 1, 1).addDays(i % 150),
            expectedDeliveryDate: LocalDate(2027, 1, 8).addDays(i % 160),
            needsRework: Value(i % 17 == 0),
            createdAt: now,
            updatedAt: now,
            archivedAt: Value(i % 10 == 0 ? now : null),
          ),
        );
        for (var h = 0; h < historyPerJob; h++) {
          b.insert(
            db.jobHistory,
            JobHistoryCompanion.insert(
              id: '$id-h$h',
              jobId: id,
              occurredAt: now.add(Duration(minutes: h)),
              actorName: 'Chef de laboratoire',
              eventType: h == 0
                  ? HistoryEventType.created
                  : HistoryEventType.statusChanged,
              message: 'Ligne $h',
            ),
          );
        }
      }
    });
  });
  tearDownAll(() async {
    await db.close();
    await temp.delete(recursive: true);
  });

  Future<Duration> time(Future<void> Function() action) async {
    final watch = Stopwatch()..start();
    await action();
    return watch.elapsed;
  }

  test('list filter', () async {
    final jobs = JobRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator(),
    );
    // Warm-up (first query compiles statements).
    await jobs.watchJobs(const JobFilter(), today: today).first;
    var count = 0;
    final elapsed = await time(() async {
      count =
          (await jobs
                  .watchJobs(
                    const JobFilter(
                      patientQuery: 'patient 42',
                      overdueOnly: true,
                    ),
                    today: today,
                  )
                  .first)
              .length;
    });
    // ignore: avoid_print
    print('list filter: ${elapsed.inMilliseconds} ms ($count results)');
    expect(elapsed, lessThan(const Duration(milliseconds: 400)));
  });

  test('dashboard', () async {
    final jobs = JobRepositoryImpl(
      db,
      silentLogger,
      clock,
      SequentialIdGenerator(),
    );
    final elapsed = await time(() async {
      final active = await jobs
          .watchJobs(const JobFilter(), today: today)
          .first;
      DashboardCalculator.compute(active, const [], today);
    });
    // ignore: avoid_print
    print('dashboard: ${elapsed.inMilliseconds} ms');
    expect(elapsed, lessThan(const Duration(milliseconds: 600)));
  });

  test('backup', () async {
    final backups = BackupRepositoryImpl(
      db,
      AppPaths(supportDirectory: temp),
      silentLogger,
      clock,
      SequentialIdGenerator(),
    );
    final elapsed = await time(() async {
      final r = await backups.createBackup(
        folder: temp.path,
        fileName: 'perf.json',
      );
      expect(r.isSuccess, isTrue);
    });
    // ignore: avoid_print
    print('backup: ${elapsed.inMilliseconds} ms');
    expect(elapsed, lessThan(const Duration(seconds: 10)));
  });
}
