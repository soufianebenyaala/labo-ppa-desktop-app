import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/app/app.dart';
import 'package:labo_ppa/app/di/injection.dart';
import 'package:labo_ppa/app/router/app_router.dart';
import 'package:labo_ppa/core/constants/app_environment.dart';
import 'package:labo_ppa/core/database/app_database.dart';
import 'package:labo_ppa/core/utils/app_paths.dart';
import 'package:labo_ppa/core/utils/clock.dart';
import 'package:labo_ppa/core/utils/id_generator.dart';
import 'package:labo_ppa/features/jobs/domain/repositories/job_filter_memory.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_files.dart';
import 'test_database.dart';
import 'test_logger.dart';

/// Configures DI with an in-memory database and pumps the full app at
/// [location]. Returns the database for assertions.
Future<AppDatabase> pumpFullApp(
  WidgetTester tester, {
  required String location,
  DateTime? now,
  FakeFileDialogs? fileDialogs,
  FakeFolderOpener? folderOpener,
  Future<void> Function()? seed,
  AppEnvironment environment = AppEnvironment.prod,
}) async {
  // A blinking cursor in a focused field would keep pumpAndSettle busy.
  EditableText.debugDeterministicCursor = true;
  addTearDown(() => EditableText.debugDeterministicCursor = false);
  tester.view.physicalSize = const Size(1600, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = createTestDatabase();
  // Own folder: the automatic daily copy writes there.
  final support = Directory.systemTemp.createTempSync('labo_ppa_app_');
  addTearDown(() => support.deleteSync(recursive: true));
  await configureDependencies(
    paths: AppPaths(supportDirectory: support, environment: environment),
    logger: silentLogger,
    database: db,
    clock: FixedClock(now ?? DateTime(2027, 1, 5, 9)),
    ids: SequentialIdGenerator('id'),
    fileDialogs: fileDialogs ?? FakeFileDialogs(),
    folderOpener: folderOpener ?? FakeFolderOpener(),
    printer: FakeDocumentPrinter(),
    jobFilterMemory: InMemoryJobFilterMemory(),
  );
  addTearDown(() async {
    // Unmount first so stream subscriptions are cancelled, then let drift's
    // cleanup timers run before the database is closed.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await resetDependencies();
  });
  if (seed != null) {
    await seed();
  }
  await tester.pumpWidget(
    LaboPpaApp(router: createAppRouter(initialLocation: location)),
  );
  await tester.pumpAndSettle();
  return db;
}

/// Scrolls [finder] into view, then taps it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
