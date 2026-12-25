import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/early_link.dart';
import 'package:task_flow/app/locale.dart';
import 'package:task_flow/core/backup/backup.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/logging/logging.dart';
// The Android code starts `surfaceActionMain` of this library in a headless
// engine; importing it here keeps it in the program (ROADMAP 1.8.4).
// ignore: unused_import
import 'package:task_flow/core/notifications/background_entry.dart';
import 'package:task_flow/core/platform/platform.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/fonts.dart';
import 'package:task_flow/features/onboarding/presentation/onboarding_providers.dart';

/// Starts everything the app needs before the first frame and returns the
/// root widget: log file and error capture, locale data, font licences,
/// database, device identity and the stored settings (so the chosen theme is
/// applied from the first frame). `main` and the Patrol tests share it;
/// a test may pass [overrides] to replace a platform service (the file
/// picker, whose system screens a test cannot drive reliably).
Future<Widget> bootstrapApp({
  List<Override> overrides = const [],
  bool showOnboarding = false,
}) async {
  const clock = SystemClock();
  final earlyLink = EarlyLink();

  final support = await getApplicationSupportDirectory();
  final logger = FileLogger(
    directory: Directory('${support.path}${Platform.pathSeparator}logs'),
    clock: clock,
  );
  await logger.init();
  installGlobalErrorHandlers(logger);
  logger.info('app', 'Starting task_flow');

  await initializeAppLocale();
  registerFontLicenses();

  // A database from an older schema is copied before it is upgraded
  // (ROADMAP 1.11.6).
  final docs = await getApplicationDocumentsDirectory();
  try {
    final copy = await backupBeforeMigration(
      dbFile: File('${docs.path}${Platform.pathSeparator}task_flow.sqlite'),
      targetVersion: currentSchemaVersion,
      dir: Directory('${docs.path}${Platform.pathSeparator}backups'),
      clock: clock,
    );
    if (copy != null) logger.info('app', 'Copied the database to ${copy.path}');
  } on Object catch (error, stack) {
    logger.error(
      'app',
      'The pre-migration copy failed',
      error: error,
      stackTrace: stack,
    );
  }

  final db = openAppDatabase();
  final identity = await ensureDeviceIdentity(
    store: AppMetaStore(db),
    ids: UuidV7Generator(clock),
    deviceClass: _detectDeviceClass(),
  );
  logger.info(
    'app',
    'Device ${identity.id} (${identity.deviceClass.storageName})',
  );
  final initialSettings = await SettingsStore(db, clock, logger).loadRaw();

  return ProviderScope(
    overrides: [
      appLoggerProvider.overrideWithValue(logger),
      appDatabaseProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue(initialSettings),
      onboardingEnabledProvider.overrideWithValue(showOnboarding),
      ...overrides,
    ],
    child: TaskFlowApp(earlyLink: earlyLink),
  );
}

DeviceClass _detectDeviceClass() {
  final view = PlatformDispatcher.instance.views.first;
  final logicalSize = view.physicalSize / view.devicePixelRatio;
  return detectDeviceClass(
    shortestSideDp: logicalSize.shortestSide,
    isDesktopPlatform: switch (defaultTargetPlatform) {
      TargetPlatform.windows ||
      TargetPlatform.linux ||
      TargetPlatform.macOS => true,
      _ => false,
    },
  );
}
