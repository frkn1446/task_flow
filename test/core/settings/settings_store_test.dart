import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/settings/settings.dart';

void main() {
  late AppDatabase db;
  late FixedClock clock;
  late MemoryLogger logger;
  late SettingsStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FixedClock(DateTime.utc(2026, 12, 1, 9));
    logger = MemoryLogger();
    store = SettingsStore(db, clock, logger);
  });
  tearDown(() => db.close());

  group('SettingsStore', () {
    test('returns the default when nothing is stored', () async {
      expect(await store.read(AppSettings.theme), 'sade');
      expect(await store.read(AppSettings.dayStart), 240);
      expect(await store.loadRaw(), isEmpty);
    });

    test('stores a changed value with time and scope', () async {
      await store.write(AppSettings.theme, 'gece');
      expect(await store.read(AppSettings.theme), 'gece');
      final row = await db.select(db.settings).getSingle();
      expect(row.key, 'appearance.theme');
      expect(row.value, '"gece"');
      expect(row.scope, SettingScope.device);
      expect(row.updatedAt, clock.now().millisecondsSinceEpoch);
    });

    test('overwriting keeps one row and refreshes updated_at', () async {
      await store.write(AppSettings.defaultDuration, 45);
      clock.advance(const Duration(minutes: 1));
      await store.write(AppSettings.defaultDuration, 60);
      final row = await db.select(db.settings).getSingle();
      expect(row.value, '60');
      expect(row.updatedAt, clock.now().millisecondsSinceEpoch);
      expect(row.scope, SettingScope.synced);
    });

    test('writing the default removes the row', () async {
      await store.write(AppSettings.theme, 'gece');
      await store.write(AppSettings.theme, 'sade');
      expect(await db.select(db.settings).get(), isEmpty);
      expect(await store.read(AppSettings.theme), 'sade');
    });

    test('rejects invalid values', () async {
      await expectLater(
        store.write(AppSettings.theme, 'neon'),
        throwsArgumentError,
      );
      await expectLater(
        store.write(AppSettings.dayStart, 2000),
        throwsArgumentError,
      );
      expect(await db.select(db.settings).get(), isEmpty);
    });

    test('reset and resetAll', () async {
      await store.write(AppSettings.theme, 'gece');
      await store.write(AppSettings.dayStart, 300);
      await store.reset(AppSettings.theme);
      expect(await store.read(AppSettings.theme), 'sade');
      expect(await store.read(AppSettings.dayStart), 300);
      await store.resetAll();
      expect(await store.read(AppSettings.dayStart), 240);
    });

    test('unreadable stored JSON falls back to the default and logs', () async {
      await db
          .into(db.settings)
          .insert(
            SettingsCompanion.insert(
              key: 'appearance.theme',
              value: '{not json',
              updatedAt: 1,
              scope: SettingScope.device,
            ),
          );
      expect(await store.read(AppSettings.theme), 'sade');
      expect(logger.records.single.level, LogLevel.warning);
      expect(logger.records.single.message, contains('not JSON'));
    });

    test('invalid stored value falls back to the default and logs', () async {
      await db
          .into(db.settings)
          .insert(
            SettingsCompanion.insert(
              key: 'appearance.theme',
              value: '"neon"',
              updatedAt: 1,
              scope: SettingScope.device,
            ),
          );
      expect(await store.read(AppSettings.theme), 'sade');
      expect(logger.records.single.message, contains('invalid'));
    });

    test('watchRaw emits on every change', () async {
      final emitted = <Map<String, String>>[];
      final sub = store.watchRaw().listen(emitted.add);
      addTearDown(sub.cancel);
      await pumpEventQueue();
      await store.write(AppSettings.theme, 'belge');
      await pumpEventQueue();
      await store.reset(AppSettings.theme);
      await pumpEventQueue();
      expect(emitted.first, isEmpty);
      expect(emitted.any((m) => m['appearance.theme'] == '"belge"'), isTrue);
      expect(emitted.last, isEmpty);
    });
  });

  group('providers', () {
    ProviderContainer container({Map<String, String>? initial}) {
      final c = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
          appLoggerProvider.overrideWithValue(logger),
          if (initial != null)
            initialSettingsProvider.overrideWithValue(initial),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('setting() gives the default, then follows writes', () async {
      final c = container();
      final seen = <String>[];
      c.listen(
        settingProvider(AppSettings.theme),
        (_, next) => seen.add(next),
        fireImmediately: true,
      );
      expect(c.read(settingProvider(AppSettings.theme)), 'sade');
      await pumpEventQueue();
      await c.read(settingsStoreProvider).write(AppSettings.theme, 'pastel');
      await pumpEventQueue();
      expect(c.read(settingProvider(AppSettings.theme)), 'pastel');
      expect(seen, ['sade', 'pastel']);
    });

    test('initial rows are available before the database answers', () {
      final c = container(initial: {'appearance.theme': '"gece"'});
      expect(c.read(settingProvider(AppSettings.theme)), 'gece');
      expect(c.read(settingProvider(AppSettings.dayStart)), 240);
    });

    test('a setting does not rebuild when another one changes', () async {
      final c = container();
      var themeBuilds = 0;
      c.listen(settingProvider(AppSettings.theme), (_, _) => themeBuilds++);
      await pumpEventQueue();
      await c.read(settingsStoreProvider).write(AppSettings.dayStart, 300);
      await pumpEventQueue();
      expect(themeBuilds, 0);
    });
  });
}
