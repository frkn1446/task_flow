import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/settings/presentation/advanced_settings_screen.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/weekly_review/presentation/weekly_screen.dart';

import '../support/attachment_fakes.dart';
import '../support/durability.dart';

/// DNT-33 (3a): realistic data, then every theme in light and dark, every
/// font and every other appearance setting, each followed by a walk through
/// the main screens; then the app is closed and opened again on the same
/// database file. The user's data must not change by a single byte.
void main() {
  testWidgets('appearance changes and a restart leave the data untouched', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dir = Directory.systemTemp.createTempSync('task_flow_integrity_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final dbFile = File('${dir.path}/task_flow.sqlite');
    final files = Directory('${dir.path}/files')..createSync();
    final scratch = Directory('${dir.path}/scratch')..createSync();
    final clock = FixedClock(DateTime(2026, 12, 1, 9, 30));
    final logger = MemoryLogger();

    late AppDatabase db;
    late ProviderContainer container;

    Future<void> start() async {
      db = AppDatabase(NativeDatabase(dbFile));
      final stored = await tester.runAsync(
        () => SettingsStore(db, clock, logger).loadRaw(),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(clock),
            appLoggerProvider.overrideWithValue(logger),
            attachmentsRootProvider.overrideWithValue(() async => files),
            attachmentPickerProvider.overrideWithValue(FakeAttachmentPicker()),
            externalOpenerProvider.overrideWithValue(FakeExternalOpener()),
            imageShrinkerProvider.overrideWithValue(FakeImageShrinker()),
            initialSettingsProvider.overrideWithValue(stored!),
            // Database work needs real async time, which never ends while a
            // live query of a tab page is open: start on the gallery.
            appRouterProvider.overrideWith((ref) {
              final router = buildRouter(
                initialLocation: galleryLocation,
                logger: ref.watch(appLoggerProvider),
              );
              ref.onDispose(router.dispose);
              return router;
            }),
          ],
          child: const TaskFlowApp(),
        ),
      );
      await tester.pumpAndSettle();
      container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );
    }

    Future<void> stop() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
      await tester.runAsync(db.close);
    }

    void go(String location) {
      container.read(appRouterProvider).go(location);
    }

    Future<T> run<T>(Future<T> Function() action) async {
      go(galleryLocation);
      await tester.pumpAndSettle();
      return (await tester.runAsync(action)) as T;
    }

    late List<String> screens;
    Future<void> walk() async {
      for (final location in screens) {
        go(location);
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 30),
        );
        expect(tester.takeException(), isNull, reason: location);
      }
    }

    Future<DatabaseDigest> digest() => run(() => databaseDigest(db));
    await start();
    await run(() => seedRealistic(container, scratch));
    final project = (await run(
      () => container.read(projectRepositoryProvider).getAll(),
    )).firstWhere((p) => p.name == 'Tez yazımı');
    final task = (await run(
      () => container.read(taskRepositoryProvider).getForProject(project.id),
    )).firstWhere((t) => t.title == 'Giriş bölümünü yaz');
    screens = [
      '/today',
      '/calendar',
      '/projects',
      '/stats',
      '/settings',
      '/settings/advanced',
      '/routines',
      '/more',
      '/projects/${project.id}',
      '/task/${task.id}',
      weeklyLocation,
    ];

    // Opening the screens may write once (day close, points); after that
    // the data must be stable.
    await walk();
    final before = await digest();
    await walk();
    expect(
      (await digest()).userData,
      before.userData,
      reason: 'a second walk changed the data',
    );
    final filesBefore = folderDigest(attachmentFiles(files));
    expect(filesBefore, hasLength(1));
    for (final table in ['projects', 'tasks', 'routines', 'timer_sessions']) {
      expect(before.rows(table), greaterThan(0), reason: table);
    }

    final store = container.read(settingsStoreProvider);
    // One write per real-async slice: a write wakes the app's settings
    // query in fake time, which holds the database until frames are pumped,
    // so a second write in the same slice would wait for it forever.
    Future<void> apply(List<(SettingDef<Object>, Object)> writes) async {
      for (final (def, value) in writes) {
        await run(() => store.write(def, value));
        await tester.pumpAndSettle();
      }
      await walk();
    }

    // Every theme in light, dark and system mode.
    for (final theme in AppSettings.theme.choices) {
      for (final mode in AppSettings.themeMode.choices) {
        await apply([
          (AppSettings.theme, theme),
          (AppSettings.themeMode, mode),
        ]);
      }
    }
    // Then every value of every other appearance setting, one by one.
    final others = AppSettings.all.where(
      (d) =>
          d.group == SettingGroup.appearance &&
          d != AppSettings.theme &&
          d != AppSettings.themeMode,
    );
    var changes = 0;
    for (final def in others) {
      for (final value in _valuesOf(def)) {
        await apply([(def, value)]);
        changes++;
      }
    }
    expect(changes, greaterThanOrEqualTo(20));
    final afterChanges = await digest();
    expect(
      afterChanges.userData,
      before.userData,
      reason: 'changed: ${before.differences(afterChanges)}',
    );

    // Close the app and open it again on the same file.
    await stop();
    await start();
    await walk();
    final afterRestart = await digest();
    expect(
      afterRestart.userData,
      before.userData,
      reason: 'changed: ${before.differences(afterRestart)}',
    );
    expect(
      afterRestart.tables['settings'],
      afterChanges.tables['settings'],
      reason: 'the appearance settings survive the restart',
    );
    expect(folderDigest(attachmentFiles(files)), filesBefore);
    expect(logger.atLeast(LogLevel.error), isEmpty);
    await stop();
  });
}

/// Every value [def] can take, the default last.
List<Object> _valuesOf(SettingDef<Object> def) {
  final values = switch (def.type) {
    SettingType.choice => [...def.choices],
    SettingType.toggle => [true, false],
    _ => [for (var v = def.min!; v <= def.max!; v += _step(def)) v],
  };
  return [...values.where((v) => v != def.defaultValue), def.defaultValue];
}

int _step(SettingDef<Object> def) => def.type == SettingType.percent ? 10 : 1;
