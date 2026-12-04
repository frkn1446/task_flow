import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/settings/setting_scope.dart';

import 'support/sync_probe_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test(
    'creates the foundation, project, task, attachment and routine tables',
    () async {
      final rows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name NOT LIKE 'sqlite_%' ORDER BY name",
          )
          .get();
      expect(rows.map((r) => r.read<String>('name')), [
        'app_meta',
        'attachments',
        'badges',
        'checklist_items',
        'day_plans',
        'locked_days',
        'points_ledger',
        'progress_logs',
        'projects',
        'reminders',
        'rewards',
        'routine_logs',
        'routine_pauses',
        'routine_steps',
        'routines',
        'settings',
        'suggestion_snoozes',
        'tags',
        'task_tags',
        'tasks',
        'templates',
        'timer_sessions',
        'ui_state',
        'weekly_reviews',
        'workout_set_logs',
      ]);
    },
  );

  test('foreign keys are switched on', () async {
    final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(row.read<int>('foreign_keys'), 1);
  });

  test('app_meta, settings and ui_state round-trip rows', () async {
    await db
        .into(db.appMeta)
        .insert(AppMetaCompanion.insert(key: 'device_id', value: 'abc'));
    await db
        .into(db.uiState)
        .insert(
          UiStateCompanion.insert(key: 'project_collapsed:1', value: 'true'),
        );
    await db
        .into(db.settings)
        .insert(
          SettingsCompanion.insert(
            key: 'time.dayStart',
            value: '300',
            updatedAt: 1000,
            scope: SettingScope.device,
          ),
        );
    expect((await db.select(db.appMeta).getSingle()).value, 'abc');
    expect(
      (await db.select(db.uiState).getSingle()).key,
      'project_collapsed:1',
    );
    final setting = await db.select(db.settings).getSingle();
    expect(setting.scope, SettingScope.device);
    expect(setting.updatedAt, 1000);
  });

  test('keys are unique primary keys', () async {
    Future<void> insert(String value) => db
        .into(db.appMeta)
        .insert(AppMetaCompanion.insert(key: 'k', value: value));
    await insert('a');
    await expectLater(insert('b'), throwsA(isA<SqliteException>()));
  });

  group('SyncColumns mixin', () {
    late SyncProbeDatabase probe;
    setUp(() => probe = SyncProbeDatabase(NativeDatabase.memory()));
    tearDown(() => probe.close());

    Future<void> insert(String id) => probe
        .into(probe.syncProbe)
        .insert(
          SyncProbeCompanion.insert(
            id: id,
            createdAt: 1,
            updatedAt: 2,
            deviceId: 'dev',
            title: 'x',
          ),
        );

    test('defaults: local_only false, visible_on 15, not deleted', () async {
      await insert('id-1');
      final row = await probe.select(probe.syncProbe).getSingle();
      expect(row.localOnly, isFalse);
      expect(row.visibleOn, 15);
      expect(row.deletedAt, isNull);
      expect(row.deviceId, 'dev');
      expect(row.createdAt, 1);
      expect(row.updatedAt, 2);
    });

    test('id is the primary key', () async {
      await insert('same');
      await expectLater(insert('same'), throwsA(isA<SqliteException>()));
    });
  });
}
