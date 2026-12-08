import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/backup/backup.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/backup/presentation/backup_providers.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

import '../test/support/durability.dart';
import 'app_support.dart';

// DNT-33 (3a, 3b) on a real Android system: the database file, the
// attachment folder and the rendering of every theme are the device's own.
// (1) Realistic data, then every theme in light/dark/system and every other
// appearance setting, each with a walk through the main screens; the app is
// then closed (database closed) and started again: the user's data must not
// change. (2) Backup, wipe every table and the attachment folder, restore:
// the database and the files are identical.
void main() {
  Future<ProviderContainer> start(PatrolIntegrationTester $) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    return ProviderScope.containerOf(
      $.tester.element(find.byType(Scaffold).first),
    );
  }

  Future<void> stop(PatrolIntegrationTester $, AppDatabase db) async {
    await $.pumpWidget(const SizedBox());
    await $.pump();
    await db.close();
  }

  Future<List<String>> screensOf(ProviderContainer c) async {
    final project = (await c.read(projectRepositoryProvider).getAll())
        .firstWhere((p) => p.name == 'Tez yazımı');
    final task =
        (await c.read(taskRepositoryProvider).getForProject(project.id))
            .firstWhere((t) => t.title == 'Giriş bölümünü yaz');
    return [
      '/today',
      '/calendar',
      '/projects',
      '/stats',
      '/settings',
      '/projects/${project.id}',
      '/task/${task.id}',
    ];
  }

  Future<void> walk(
    PatrolIntegrationTester $,
    ProviderContainer c,
    List<String> screens,
  ) async {
    for (final location in screens) {
      c.read(appRouterProvider).go(location);
      await $.pumpAndSettle();
    }
    c.read(appRouterProvider).go('/today');
    await $.pumpAndSettle();
  }

  /// The digest once the app has stopped writing: opening Bugün runs the
  /// closing of past days and the points reconciliation in the background,
  /// so two equal digests two seconds apart are waited for.
  Future<DatabaseDigest> settled(
    PatrolIntegrationTester $,
    ProviderContainer c,
  ) async {
    final db = c.read(appDatabaseProvider);
    var last = await databaseDigest(db);
    for (var i = 0; i < 15; i++) {
      await $.pump(const Duration(seconds: 2));
      final next = await databaseDigest(db);
      if (next.userData.toString() == last.userData.toString()) return next;
      last = next;
    }
    fail('The data never settled');
  }

  patrolTest('appearance changes and a restart leave the data untouched', (
    $,
  ) async {
    var c = await start($);
    final scratch = Directory.systemTemp.createTempSync('durability_');
    await seedRealistic(c, scratch);
    final screens = await screensOf(c);
    final files = attachmentFiles(await c.read(attachmentsRootProvider)());

    await walk($, c, screens);
    final before = await settled($, c);
    final filesBefore = folderDigest(files);
    expect(filesBefore, isNotEmpty);

    final store = c.read(settingsStoreProvider);
    for (final theme in AppSettings.theme.choices) {
      for (final mode in AppSettings.themeMode.choices) {
        await store.write(AppSettings.theme, theme);
        await store.write(AppSettings.themeMode, mode);
        await $.pumpAndSettle();
        await walk($, c, screens);
      }
    }
    for (final def in AppSettings.all.where(
      (d) =>
          d.group == SettingGroup.appearance &&
          d != AppSettings.theme &&
          d != AppSettings.themeMode,
    )) {
      final values = switch (def.type) {
        SettingType.choice => [...def.choices],
        SettingType.toggle => [true, false],
        _ => [def.min!, def.max!],
      };
      for (final value in [...values, def.defaultValue]) {
        await store.write(def, value);
        await $.pumpAndSettle();
        await walk($, c, screens);
      }
    }
    final after = await settled($, c);
    expect(
      after.userData,
      before.userData,
      reason: 'changed: ${before.explain(after)}',
    );

    // Close the app (the database too) and start it again.
    await stop($, c.read(appDatabaseProvider));
    c = await start($);
    await walk($, c, screens);
    final restarted = await settled($, c);
    expect(
      restarted.userData,
      before.userData,
      reason: 'changed: ${before.explain(restarted)}',
    );
    expect(restarted.tables['settings'], after.tables['settings']);
    expect(folderDigest(files), filesBefore);
    scratch.deleteSync(recursive: true);
  });

  patrolTest('backup, wipe, restore: the same data and files', ($) async {
    final c = await start($);
    final scratch = Directory.systemTemp.createTempSync('durability_');
    // The first test of this file may have seeded already.
    final seeded = (await c.read(projectRepositoryProvider).getAll()).any(
      (p) => p.name == 'Tez yazımı',
    );
    if (!seeded) await seedRealistic(c, scratch);
    final db = c.read(appDatabaseProvider);
    final files = attachmentFiles(await c.read(attachmentsRootProvider)());
    c.read(appRouterProvider).go('/settings');
    await $.pumpAndSettle();
    await settled($, c);
    await $.pumpAndSettle();

    Future<Map<String, String>> data() async => {
      for (final e in (await databaseDigest(db)).tables.entries)
        if (!backupSkippedTables.contains(e.key)) e.key: e.value,
    };
    final before = await data();
    final filesBefore = folderDigest(files);
    final zip = await c.read(backupServiceProvider).create();

    for (final t in db.allTables) {
      if (backupSkippedTables.contains(t.actualTableName)) continue;
      await db.customStatement('DELETE FROM "${t.actualTableName}"');
    }
    files.deleteSync(recursive: true);
    db.markTablesUpdated(db.allTables);
    await $.pumpAndSettle();
    // Like a person who opens the backup screen afterwards: the app has
    // caught up with the empty database.
    await settled($, c);

    await c.read(backupServiceProvider).restore(zip, ImportMode.replace);
    await $.pumpAndSettle();
    // The app's own reactions to the restore (points, day close) are over.
    await settled($, c);
    expect(await data(), before);
    expect(folderDigest(files), filesBefore);
    c.read(appRouterProvider).go('/projects');
    await $.pumpAndSettle();
    // The restored project is on screen (its emoji comes before the name).
    expect(find.textContaining('Tez yazımı', findRichText: true), findsWidgets);
    scratch.deleteSync(recursive: true);
  });
}
