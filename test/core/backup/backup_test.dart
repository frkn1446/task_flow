import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/backup/backup.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/routines/data/routine_log_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_repository.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_store.dart';
import 'package:task_flow/features/tasks/data/checklist_repository.dart';
import 'package:task_flow/features/tasks/data/tag_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/timer/data/timer_repository.dart';

import '../../support/harness.dart';

/// A device: its database, clock and attachment folder.
class _Device {
  new(this.h) {
    final ids = UuidV7Generator(h.clock);
    Future<String> device() async => 'dev';
    projects = ProjectRepository(h.db, h.clock, ids, device);
    tasks = TaskRepository(h.db, h.clock, ids, device);
    routines = RoutineRepository(h.db, h.clock, ids, device);
    logs = RoutineLogRepository(h.db, h.clock, ids, device);
    checklist = ChecklistRepository(h.db, h.clock, ids, device);
    tags = TagRepository(h.db, h.clock, ids, device);
    timers = TimerRepository(h.db, h.clock, ids, device);
    attachments = AttachmentRepository(
      h.db,
      h.clock,
      ids,
      device,
      AttachmentStore(() async => h.root),
      h.shrinker,
      h.logger,
      () => false,
    );
    meta = AppMetaStore(h.db);
    service = BackupService(h.db, h.clock, meta, () async => h.root, '1.0.0');
  }

  final AppHarness h;
  late final ProjectRepository projects;
  late final TaskRepository tasks;
  late final RoutineRepository routines;
  late final RoutineLogRepository logs;
  late final ChecklistRepository checklist;
  late final TagRepository tags;
  late final TimerRepository timers;
  late final AttachmentRepository attachments;
  late final AppMetaStore meta;
  late final BackupService service;

  /// Every table except app_meta, row by row, as sorted JSON.
  Future<Map<String, String>> snapshot() async {
    final out = <String, String>{};
    for (final t in h.db.allTables) {
      if (t.actualTableName == 'app_meta') continue;
      final rows = await h.db
          .customSelect('SELECT * FROM "${t.actualTableName}"')
          .get();
      final list = [for (final r in rows) jsonEncode(r.data)]..sort();
      out[t.actualTableName] = list.join('\n');
    }
    return out;
  }

  /// Fills every kind of table with something.
  Future<String> fill(Directory sources) async {
    final project = await projects.create(name: 'Tez');
    final task = await tasks.create(
      title: 'Taslak',
      projectId: project.id,
      notes: 'İstanbul, "tırnaklı"\nüç satır',
      estimateMin: 30,
    );
    final gone = await tasks.create(title: 'Silinmiş', projectId: project.id);
    await tasks.softDelete(gone.id);
    await checklist.add(task.id, 'Adım bir');
    final tag = await tags.getOrCreate('acil');
    await tags.setTaskTags(task.id, {tag.id});
    final routine = await routines.create(
      title: 'Spor',
      kind: RoutineKind.workout,
      startDate: LogicalDate.fromDateTime(h.clock.now()),
    );
    await routines.addStep(routine.id, title: 'Şınav', sets: 3, reps: 10);
    await logs.setOutcome(
      routine.id,
      LogicalDate.fromDateTime(h.clock.now()),
      RoutineOutcome.done,
    );
    final run = await timers.start(
      targetType: TimerTargetType.task,
      targetId: task.id,
      plannedMs: 600000,
      dayStartMinutes: 240,
    );
    await timers.finish(run.id);
    final file = File('${sources.path}/not.txt')..writeAsStringSync('merhaba');
    await attachments.add(
      ownerType: AttachmentOwnerType.task,
      ownerId: task.id,
      sourcePath: file.path,
      fileName: 'not.txt',
    );
    await SettingsStore(
      h.db,
      h.clock,
      h.logger,
    ).write(AppSettings.theme, 'pastel');
    return task.id;
  }
}

void main() {
  late _Device a;
  late _Device b;
  late Directory sources;

  setUp(() {
    a = _Device(AppHarness());
    b = _Device(AppHarness());
    sources = Directory.systemTemp.createTempSync('task_flow_backup_');
    addTearDown(() => sources.deleteSync(recursive: true));
  });

  group('round trip (ROADMAP 1.11.7)', () {
    test(
      'backup → replace on an empty device gives the same data and files',
      () async {
        await a.fill(sources);
        final before = await a.snapshot();
        final zip = await a.service.create();

        final manifest = b.service.validate(zip);
        expect(manifest.schemaVersion, a.h.db.schemaVersion);
        expect(manifest.tableCounts['tasks'], 2); // the deleted one too
        expect(manifest.attachmentHashes, hasLength(1));

        final result = await b.service.restore(zip, ImportMode.replace);
        expect(result.files, 1);
        expect(await b.snapshot(), before);
        final rel = manifest.attachmentHashes.keys.single;
        expect(File('${b.h.root.path}/$rel').readAsStringSync(), 'merhaba');
      },
    );

    test('replace removes what was on the device', () async {
      await a.fill(sources);
      await b.projects.create(name: 'Başka cihazın projesi');
      final zip = await a.service.create();
      await b.service.restore(zip, ImportMode.replace);
      expect(await b.snapshot(), await a.snapshot());
    });

    test('the device identity stays', () async {
      await a.meta.set(AppMetaKeys.deviceId, 'A');
      await b.meta.set(AppMetaKeys.deviceId, 'B');
      final zip = await a.service.create();
      expect(b.service.validate(zip).deviceId, 'A');
      await b.service.restore(zip, ImportMode.replace);
      expect(await b.meta.get(AppMetaKeys.deviceId), 'B');
    });

    test('merge keeps both sides and the newer record wins', () async {
      final p = await a.projects.create(name: 'Ortak');
      final shared = await a.tasks.create(title: 'eski ad', projectId: p.id);
      final zipOld = await a.service.create();

      // The same records on b, then b edits the task later.
      await b.service.restore(zipOld, ImportMode.replace);
      b.h.clock.jumpTo(b.h.clock.now().add(const Duration(hours: 1)));
      await b.tasks.update(
        (await b.tasks.get(shared.id))!.copyWith(title: 'yeni ad'),
      );
      await b.tasks.create(title: 'sadece b');

      // a restores its old backup into b by merging: b's newer edit stays.
      await b.service.restore(zipOld, ImportMode.merge);
      expect((await b.tasks.get(shared.id))!.title, 'yeni ad');
      expect(
        (await b.tasks.watchAll().first).map((t) => t.title),
        containsAll(['yeni ad', 'sadece b']),
      );

      // And the other way round: a's newer change beats b's older record.
      a.h.clock.jumpTo(a.h.clock.now().add(const Duration(hours: 5)));
      await a.tasks.update(
        (await a.tasks.get(shared.id))!.copyWith(title: 'a en yeni'),
      );
      await a.tasks.create(title: 'sadece a');
      await b.service.restore(await a.service.create(), ImportMode.merge);
      final titles = (await b.tasks.watchAll().first).map((t) => t.title);
      expect(titles, containsAll(['a en yeni', 'sadece a', 'sadece b']));
      expect(titles, isNot(contains('yeni ad')));
    });

    test('merge keeps an attachment file that is already there', () async {
      await a.fill(sources);
      final zip = await a.service.create();
      await b.service.restore(zip, ImportMode.replace);
      final rel = b.service.validate(zip).attachmentHashes.keys.single;
      File('${b.h.root.path}/$rel').writeAsStringSync('yerel');
      final result = await b.service.restore(zip, ImportMode.merge);
      expect(result.files, 0);
      expect(File('${b.h.root.path}/$rel').readAsStringSync(), 'yerel');
    });
  });

  group('validation (ROADMAP 1.11.2)', () {
    Uint8List zipOf(Map<String, List<int>> files) {
      final archive = Archive();
      files.forEach((n, c) => archive.addFile(ArchiveFile(n, c.length, c)));
      return Uint8List.fromList(ZipEncoder().encode(archive));
    }

    Map<String, dynamic> manifest({
      int format = 1,
      int schema = 7,
      Map<String, int> tables = const {},
      Map<String, String> attachments = const {},
    }) => {
      'format_version': format,
      'schema_version': schema,
      'app_version': '1.0.0',
      'device_id': 'x',
      'created_at': '2026-12-03T09:00:00.000Z',
      'tables': tables,
      'attachments': attachments,
    };

    List<int> json(Object o) => utf8.encode(jsonEncode(o));

    void expectRejected(Uint8List bytes, String part) => expect(
      () => a.service.validate(bytes),
      throwsA(
        isA<BackupFormatException>().having(
          (e) => e.message,
          'message',
          contains(part),
        ),
      ),
    );

    test('not a zip, no manifest, bad manifest', () {
      expectRejected(Uint8List.fromList([1, 2, 3]), 'not a backup');
      expectRejected(
        zipOf({
          'x.txt': [1],
        }),
        'no manifest',
      );
      expectRejected(
        zipOf({'manifest.json': utf8.encode('nope')}),
        'not readable',
      );
      expectRejected(
        zipOf({
          'manifest.json': json({'a': 1}),
        }),
        'damaged',
      );
    });

    test('newer format or schema than this app', () {
      expectRejected(
        zipOf({'manifest.json': json(manifest(format: 2))}),
        'newer',
      );
      expectRejected(
        zipOf({'manifest.json': json(manifest(schema: 999))}),
        'newer',
      );
    });

    test('a missing table file or a changed attachment', () {
      expectRejected(
        zipOf({
          'manifest.json': json(manifest(tables: {'tasks': 1})),
        }),
        '"tasks"',
      );
      expectRejected(
        zipOf({
          'manifest.json': json(
            manifest(attachments: {'attachments/a.txt': 'abc'}),
          ),
        }),
        'is missing',
      );
      expectRejected(
        zipOf({
          'manifest.json': json(
            manifest(attachments: {'attachments/a.txt': 'abc'}),
          ),
          'attachments/attachments/a.txt': [1],
        }),
        'damaged',
      );
    });

    test(
      'an older schema is imported; tables and columns it lacks take defaults',
      () async {
        final rows = [
          {
            'id': 't1',
            'created_at': 1,
            'updated_at': 1,
            'device_id': 'old',
            'title': 'Eski sürüm görevi',
            'sort_key': 'a',
            'column_that_no_longer_exists': 'x',
          },
        ];
        final zip = zipOf({
          'manifest.json': json(
            manifest(tables: {'tasks': 1, 'gone_table': 0}),
          ),
          'data/tasks.json': json(rows),
          'data/gone_table.json': json([]),
        });
        final result = await b.service.restore(zip, ImportMode.replace);
        expect(result.rows, 1);
        expect(result.fromSchema, 7);
        final t = (await b.tasks.watchAll().first).single;
        expect(t.title, 'Eski sürüm görevi');
        expect(t.status.storageName, 'open');
      },
    );
  });

  group('daily backup (ROADMAP 1.11.3)', () {
    late AutoBackup auto;
    late Directory dir;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('task_flow_auto_');
      addTearDown(() => dir.deleteSync(recursive: true));
      auto = AutoBackup(
        a.service,
        a.meta,
        a.h.clock,
        a.h.logger,
        () async => dir,
      );
    });

    test('one backup a day, none again on the same day', () async {
      expect(await auto.lastBackupDay(), isNull);
      final first = await auto.runIfDue();
      expect(first, isNotNull);
      expect(first!.path, endsWith('.zip'));
      expect(
        await auto.lastBackupDay(),
        LogicalDate.fromDateTime(a.h.clock.now()),
      );
      expect(await auto.runIfDue(), isNull);
      a.h.clock.jumpTo(a.h.clock.now().add(const Duration(days: 1)));
      expect(await auto.runIfDue(), isNotNull);
      expect(dir.listSync(), hasLength(2));
    });

    test('only the newest 14 stay', () async {
      for (var i = 0; i < 16; i++) {
        await auto.backupNow();
        a.h.clock.jumpTo(a.h.clock.now().add(const Duration(days: 1)));
      }
      final names = dir.listSync().map((e) => e.uri.pathSegments.last).toList()
        ..sort();
      expect(names, hasLength(autoBackupKeep));
      expect(
        names.first,
        backupFileName(
          DateTime(2026, 12, 3, 9, 30).add(const Duration(days: 2)),
        ).replaceAll(
          RegExp(r'\d{8}'),
          RegExp(r'\d{8}').firstMatch(names.first)!.group(0)!,
        ),
      );
    });

    test('the chosen folder is used; reset goes back to the default', () async {
      final other = Directory.systemTemp.createTempSync('task_flow_auto2_');
      addTearDown(() => other.deleteSync(recursive: true));
      await auto.chooseFolder(other.path);
      expect((await auto.folder()).path, other.path);
      await auto.backupNow();
      expect(other.listSync(), hasLength(1));
      await auto.chooseFolder(null);
      expect((await auto.folder()).path, dir.path);
    });

    test('a failure is logged, never thrown', () async {
      await auto.chooseFolder('${dir.path}/file-not-folder');
      File('${dir.path}/file-not-folder').writeAsStringSync('x');
      expect(await auto.runIfDue(), isNull);
      expect(
        a.h.logger.records.any((r) => r.message == 'The daily backup failed'),
        isTrue,
      );
    });
  });

  group('before a migration (ROADMAP 1.11.6)', () {
    late Directory dir;
    late File db;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('task_flow_mig_');
      addTearDown(() => dir.deleteSync(recursive: true));
      db = File('${dir.path}/task_flow.sqlite');
    });

    void writeVersion(int v) {
      final bytes = Uint8List(100);
      bytes[60] = v >> 24;
      bytes[61] = (v >> 16) & 255;
      bytes[62] = (v >> 8) & 255;
      bytes[63] = v & 255;
      db.writeAsBytesSync(bytes);
    }

    test('reads the stored version from the header', () {
      expect(storedSchemaVersion(db), isNull);
      db.writeAsBytesSync([1, 2, 3]);
      expect(storedSchemaVersion(db), isNull);
      writeVersion(7);
      expect(storedSchemaVersion(db), 7);
      writeVersion(300);
      expect(storedSchemaVersion(db), 300);
    });

    test('an older database is copied first; a current one is not', () async {
      final backups = Directory('${dir.path}/backups');
      writeVersion(7);
      final copy = await backupBeforeMigration(
        dbFile: db,
        targetVersion: 8,
        dir: backups,
        clock: a.h.clock,
      );
      expect(copy, isNotNull);
      expect(
        copy!.uri.pathSegments.last,
        startsWith('pre_migration_v7_to_v8_'),
      );
      expect(copy.readAsBytesSync(), db.readAsBytesSync());
      expect(
        await backupBeforeMigration(
          dbFile: db,
          targetVersion: 7,
          dir: backups,
          clock: a.h.clock,
        ),
        isNull,
      );
      writeVersion(0); // a database that was never opened
      expect(
        await backupBeforeMigration(
          dbFile: db,
          targetVersion: 8,
          dir: backups,
          clock: a.h.clock,
        ),
        isNull,
      );
      File('${dir.path}/none.sqlite').existsSync();
      expect(
        await backupBeforeMigration(
          dbFile: File('${dir.path}/none.sqlite'),
          targetVersion: 8,
          dir: backups,
          clock: a.h.clock,
        ),
        isNull,
      );
    });

    test('only the newest three copies stay', () async {
      final backups = Directory('${dir.path}/backups');
      writeVersion(7);
      for (var i = 0; i < 5; i++) {
        a.h.clock.jumpTo(a.h.clock.now().add(const Duration(minutes: 1)));
        await backupBeforeMigration(
          dbFile: db,
          targetVersion: 8,
          dir: backups,
          clock: a.h.clock,
        );
      }
      expect(backups.listSync(), hasLength(3));
    });
  });

  group('CSV (ROADMAP 1.11.4)', () {
    test('fields are quoted when needed', () {
      expect(csvField(null), '');
      expect(csvField(5), '5');
      expect(csvField('a,b'), '"a,b"');
      expect(csvField('say "hi"'), '"say ""hi"""');
      expect(csvField('two\nlines'), '"two\nlines"');
    });

    test('tasks, sessions and routine results, in one zip', () async {
      await a.fill(sources);
      final csv = CsvExport(a.h.db, a.h.clock);
      final tasks = await csv.tasks();
      expect(tasks.startsWith('﻿id,title,project'), isTrue);
      expect(tasks, contains('Taslak,Tez,open,30'));
      expect(tasks, contains('"İstanbul, ""tırnaklı""\nüç satır"'));
      expect(tasks, isNot(contains('Silinmiş')));
      final sessions = await csv.sessions();
      expect(sessions, contains('task,Taslak,finished'));
      final logs = await csv.routineLogs();
      expect(logs, contains(',Spor,2026-12-01,done,'));
      final archive = ZipDecoder().decodeBytes(await csv.zip());
      expect(archive.files.map((f) => f.name).toSet(), {
        'tasks.csv',
        'timer_sessions.csv',
        'routine_logs.csv',
      });
      expect(
        csv.fileName,
        matches(RegExp(r'^task_flow_csv_\d{8}_\d{4}\.zip$')),
      );
    });
  });

  test('file names carry the time', () {
    expect(
      backupFileName(DateTime(2026, 12, 3, 9, 5)),
      'task_flow_backup_20261203_0905.zip',
    );
  });
}
