import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/backup/backup.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/backup/presentation/backup_providers.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../support/durability.dart';
import '../support/harness.dart';

/// A device for the backup cycle: database, attachment folder and the
/// app's providers.
class _Device {
  new() : h = AppHarness() {
    c = ProviderContainer(overrides: h.overrides());
    addTearDown(c.dispose);
  }

  final AppHarness h;
  late final ProviderContainer c;

  BackupService get service => c.read(backupServiceProvider);

  /// Everything a backup carries: every table but `app_meta`.
  Future<Map<String, String>> data() async {
    final digest = await databaseDigest(h.db);
    return {
      for (final e in digest.tables.entries)
        if (!backupSkippedTables.contains(e.key)) e.key: e.value,
    };
  }

  Map<String, String> files() => folderDigest(attachmentFiles(h.root));
}

/// DNT-33 (3b): backup, wipe, restore; an old version's backup; damaged
/// and wrong files.
void main() {
  late Directory scratch;

  setUp(() {
    scratch = Directory.systemTemp.createTempSync('task_flow_cycle_');
    addTearDown(() => scratch.deleteSync(recursive: true));
  });

  group('backup cycle', () {
    test(
      'realistic data: backup, wipe the device, restore, identical',
      () async {
        final a = _Device();
        await seedRealistic(a.c, scratch);
        final data = await a.data();
        final files = a.files();
        expect(files, hasLength(1));
        final zip = await a.service.create();

        // Wipe: every table emptied and the attachment folder deleted.
        for (final t in a.h.db.allTables) {
          await a.h.db.customStatement('DELETE FROM "${t.actualTableName}"');
        }
        attachmentFiles(a.h.root).deleteSync(recursive: true);
        expect(
          (await a.data()).values.every((v) => v.startsWith('0:')),
          isTrue,
        );

        await a.service.restore(zip, ImportMode.replace);
        expect(await a.data(), data);
        expect(a.files(), files);
      },
    );

    test('restored onto a reset app (a new, empty installation)', () async {
      final a = _Device();
      await seedRealistic(a.c, scratch);
      final zip = await a.service.create();
      final b = _Device();
      final result = await b.service.restore(zip, ImportMode.replace);
      expect(result.files, 1);
      expect(await b.data(), await a.data());
      expect(b.files(), a.files());
      // And again from the restored copy: nothing drifts.
      final again = _Device();
      await again.service.restore(await b.service.create(), ImportMode.replace);
      expect(await again.data(), await a.data());
    });
  });

  group('a backup of the 1.11 app (schema 8)', () {
    // Made by the app at commit 2f1f381 itself (test/fixtures/backup/README.md).
    final fixture = File('test/fixtures/backup/backup_schema_v8.zip');

    test('loads into this version with its data intact', () async {
      final b = _Device();
      final bytes = fixture.readAsBytesSync();
      expect(b.service.validate(bytes).schemaVersion, 8);
      final result = await b.service.restore(bytes, ImportMode.replace);
      expect(result.fromSchema, 8);
      expect(result.files, 1);

      final c = b.c;
      final projects = await c.read(projectRepositoryProvider).getAll();
      expect(projects.map((p) => p.name), unorderedEquals(['Tez', 'Gitar']));
      final tez = projects.firstWhere((p) => p.name == 'Tez');
      final tasks = await c.read(taskRepositoryProvider).getForProject(tez.id);
      final draft = tasks.singleWhere((t) => t.title == 'Taslak');
      expect(draft.notes, 'İstanbul, "tırnaklı"\nüç satır');
      expect(draft.estimateMin, 30);
      // Columns added after schema 8 take their defaults.
      expect(draft.targetUnit, isNull);
      final items = await c.read(checklistRepositoryProvider).getAll(draft.id);
      expect(items.map((i) => i.title), ['Adım bir', 'Adım iki']);
      final tagIds = await c.read(tagRepositoryProvider).getTagIds(draft.id);
      final tags = await c.read(tagRepositoryProvider).getAll();
      expect(tags.where((t) => tagIds.contains(t.id)).map((t) => t.name), [
        'acil',
      ]);

      final routines = await c.read(routineRepositoryProvider).getAll();
      expect(
        routines.map((r) => r.kind),
        unorderedEquals([RoutineKind.workout, RoutineKind.check]),
      );
      final workout = routines.firstWhere((r) => r.kind == RoutineKind.workout);
      final steps = await c
          .read(routineRepositoryProvider)
          .getSteps(workout.id);
      expect(steps.single.title, 'Şınav');
      final logs = await c
          .read(routineLogRepositoryProvider)
          .getFor(workout.id, from: LogicalDate(2026, 1, 1));
      expect(logs.single.outcome, RoutineOutcome.done);
      expect(
        await c
            .read(timerRepositoryProvider)
            .forTarget(TimerTargetType.task, draft.id),
        hasLength(1),
      );
      final attachment =
          (await c
                  .read(attachmentRepositoryProvider)
                  .getFor(AttachmentOwnerType.task, draft.id))
              .single;
      expect(
        File('${b.h.root.path}/${attachment.relPath}').readAsStringSync(),
        'merhaba',
      );
      expect(
        await c.read(settingsStoreProvider).read(AppSettings.theme),
        'pastel',
      );
    });

    test('the restored data backs up and restores again unchanged', () async {
      final b = _Device();
      await b.service.restore(fixture.readAsBytesSync(), ImportMode.replace);
      final again = _Device();
      await again.service.restore(await b.service.create(), ImportMode.replace);
      expect(await again.data(), await b.data());
    });
  });

  group('a backup of the last version before DNT-34 (schema 14)', () {
    // Made by the app at commit 70ad284 itself (test/fixtures/backup/README.md).
    final fixture = File('test/fixtures/backup/backup_schema_v14.zip');

    test('nothing is lost, also after the start-up clean-up', () async {
      final b = _Device();
      final bytes = fixture.readAsBytesSync();
      expect(b.service.validate(bytes).schemaVersion, 14);
      final result = await b.service.restore(bytes, ImportMode.replace);
      expect(result.files, 1);
      final restored = await databaseDigest(b.h.db);
      expect(restored.rows('tasks'), 8);
      expect(restored.rows('routines'), 4);
      expect(restored.rows('timer_sessions'), 5);

      // The next start: old open timers end, everything else stays.
      final sessions = b.c.read(timerRepositoryProvider);
      expect(await sessions.open(), hasLength(2));
      await b.c.read(workServiceProvider).cleanUp();
      expect(await sessions.open(), isEmpty);
      final cleaned = await databaseDigest(b.h.db);
      expect(restored.differences(cleaned), ['timer_sessions']);
      expect(cleaned.rows('timer_sessions'), 5);
      final left = (await b.c.read(taskRepositoryProvider).watchAll().first)
          .singleWhere((t) => t.title == 'Bitti ama sayacı açık');
      expect(left.isDone, isTrue);
      expect(
        await sessions.workedMs(TimerTargetType.task, left.id),
        12 * minuteMs,
      );

      // Choices made on purpose are kept, those of settings that are gone
      // stay stored too.
      final store = b.c.read(settingsStoreProvider);
      expect(await store.read(AppSettings.theme), 'gece');
      expect(await store.read(AppSettings.gamificationLevel), 'medium');
      final keys = await b.h.db
          .customSelect('SELECT key FROM settings')
          .map((row) => row.read<String>('key'))
          .get();
      expect(keys, containsAll(['budget.availableMon', 'today.rowTap']));

      // And it goes round again unchanged.
      final again = _Device();
      await again.service.restore(await b.service.create(), ImportMode.replace);
      expect(await again.data(), await b.data());
    });
  });

  group('a damaged or wrong file', () {
    late _Device a;
    late Uint8List good;
    late Map<String, String> data;

    setUp(() async {
      a = _Device();
      await seedRealistic(a.c, scratch);
      good = await a.service.create();
      data = await a.data();
    });

    /// [good] with [name] replaced by [content] (or removed when `null`).
    Uint8List edited(String name, List<int>? content) {
      final source = ZipDecoder().decodeBytes(good);
      final out = Archive();
      for (final f in source.files) {
        if (f.name != name) {
          out.addFile(ArchiveFile(f.name, f.size, f.content as List<int>));
        }
      }
      if (content != null) {
        out.addFile(ArchiveFile(name, content.length, content));
      }
      return Uint8List.fromList(ZipEncoder().encode(out));
    }

    final cases = <String, Uint8List Function()>{
      'random bytes': () => Uint8List.fromList(List.generate(512, (i) => i)),
      'an empty file': () => Uint8List(0),
      'a picture': () => Uint8List.fromList([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 13, //
      ]),
      'half of a backup': () =>
          Uint8List.sublistView(good, 0, good.length ~/ 2),
      'no manifest': () => edited('manifest.json', null),
      'a table file that is not JSON': () =>
          edited('data/tasks.json', utf8.encode('[{"id": "x", "title": ')),
      'a table file that is not a list of rows': () =>
          edited('data/projects.json', utf8.encode('{"rows": 3}')),
      'a row the database refuses': () => edited(
        'data/tasks.json',
        utf8.encode(
          jsonEncode([
            {'id': null, 'title': null},
          ]),
        ),
      ),
    };

    for (final MapEntry(key: name, value: make) in cases.entries) {
      test('$name: refused, and the data stays as it was', () async {
        final bytes = make();
        for (final mode in ImportMode.values) {
          await expectLater(
            () async {
              a.service.validate(bytes);
              await a.service.restore(bytes, mode);
            },
            throwsA(isA<BackupFormatException>()),
            reason: mode.name,
          );
          expect(await a.data(), data, reason: mode.name);
        }
      });
    }
  });
}
