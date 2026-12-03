import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_repository.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_store.dart';
import 'package:task_flow/features/tasks/data/checklist_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/timer/data/timer_repository.dart';
import 'package:task_flow/features/trash/data/trash_repository.dart';
import 'package:task_flow/features/trash/domain/trash_entry.dart';

import '../../support/harness.dart';

void main() {
  late AppHarness harness;
  late TrashRepository trash;
  late ProjectRepository projects;
  late TaskRepository tasks;
  late RoutineRepository routines;
  late ChecklistRepository checklist;
  late AttachmentRepository attachments;
  late TimerRepository timers;
  late Directory sources;

  setUp(() {
    harness = AppHarness();
    sources = Directory.systemTemp.createTempSync('task_flow_trash_');
    addTearDown(() => sources.deleteSync(recursive: true));
    final ids = UuidV7Generator(harness.clock);
    Future<String> device() async => 'd';
    projects = ProjectRepository(harness.db, harness.clock, ids, device);
    tasks = TaskRepository(harness.db, harness.clock, ids, device);
    routines = RoutineRepository(harness.db, harness.clock, ids, device);
    checklist = ChecklistRepository(harness.db, harness.clock, ids, device);
    timers = TimerRepository(harness.db, harness.clock, ids, device);
    attachments = AttachmentRepository(
      harness.db,
      harness.clock,
      ids,
      device,
      AttachmentStore(() async => harness.root),
      harness.shrinker,
      harness.logger,
      () => false,
    );
    trash = TrashRepository(
      harness.db,
      harness.clock,
      projects,
      tasks,
      routines,
      attachments,
    );
  });

  void advanceDays(int days) =>
      harness.clock.jumpTo(harness.clock.now().add(Duration(days: days)));

  Future<Attachment> attach(AttachmentOwnerType type, String owner) async {
    final file = File('${sources.path}/${owner}_f.txt')
      ..writeAsStringSync('hello');
    return await attachments.add(
      ownerType: type,
      ownerId: owner,
      sourcePath: file.path,
      fileName: 'f.txt',
    );
  }

  group('what the trash lists (ROADMAP 1.9.1)', () {
    test('empty to begin with', () async {
      expect(await trash.entries(), isEmpty);
    });

    test(
      'a project stands for its tasks; its own deletions stay apart',
      () async {
        final p = await projects.create(name: 'Tez');
        final a = await tasks.create(title: 'Önce silinen', projectId: p.id);
        advanceDays(1);
        await tasks.softDelete(a.id);
        advanceDays(1);
        await tasks.create(title: 'Canlı', projectId: p.id);
        await projects.softDelete(p.id);
        final list = await trash.entries();
        expect(
          [for (final e in list) (e.kind, e.title)],
          [(TrashKind.project, 'Tez'), (TrashKind.task, 'Önce silinen')],
        );
        expect(list.last.subtitle, 'Tez');
      },
    );

    test('routines, checklist items and files are listed', () async {
      final r = await routines.create(
        title: 'Sabah',
        kind: RoutineKind.single,
        startDate: LogicalDate.fromDateTime(harness.clock.now()),
      );
      await routines.softDelete(r.id);
      final t = await tasks.create(title: 'Görev');
      final item = await checklist.add(t.id, 'Adım');
      await checklist.delete(item.id);
      final file = await attach(AttachmentOwnerType.task, t.id);
      await attachments.delete(file.id);
      final list = await trash.entries();
      expect(
        {for (final e in list) e.kind},
        {TrashKind.routine, TrashKind.checklistItem, TrashKind.attachment},
      );
      expect(
        list.firstWhere((e) => e.kind == TrashKind.attachment).subtitle,
        'Görev',
      );
    });

    test('items of a deleted task are not listed apart', () async {
      final t = await tasks.create(title: 'Görev');
      final item = await checklist.add(t.id, 'Adım');
      await checklist.delete(item.id);
      final file = await attach(AttachmentOwnerType.task, t.id);
      await attachments.delete(file.id);
      await tasks.softDelete(t.id);
      expect([for (final e in await trash.entries()) e.kind], [TrashKind.task]);
    });

    test('watch follows changes', () async {
      final t = await tasks.create(title: 'Görev');
      final lists = trash.watch().take(2).toList();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tasks.softDelete(t.id);
      final seen = await lists.timeout(const Duration(seconds: 5));
      expect([for (final l in seen) l.length], [0, 1]);
    });
  });

  group('restore', () {
    test('a project comes back with the tasks that went with it', () async {
      final p = await projects.create(name: 'Tez');
      final a = await tasks.create(title: 'A', projectId: p.id);
      await projects.softDelete(p.id);
      final entry = (await trash.entries()).single;
      await trash.restore(entry);
      expect(await trash.entries(), isEmpty);
      expect((await tasks.get(a.id))!.projectId, p.id);
    });

    test(
      'a task of a project that is still deleted goes to the Inbox',
      () async {
        final p = await projects.create(name: 'Tez');
        final a = await tasks.create(title: 'A', projectId: p.id);
        await tasks.softDelete(a.id);
        advanceDays(1);
        await projects.softDelete(p.id);
        final entry = (await trash.entries()).firstWhere(
          (e) => e.kind == TrashKind.task,
        );
        await trash.restore(entry);
        expect((await tasks.get(a.id))!.projectId, isNull);
        expect(
          [for (final e in await trash.entries()) e.kind],
          [TrashKind.project],
        );
      },
    );

    test('a task keeps its live project', () async {
      final p = await projects.create(name: 'Tez');
      final a = await tasks.create(title: 'A', projectId: p.id);
      await tasks.softDelete(a.id);
      await trash.restore((await trash.entries()).single);
      expect((await tasks.get(a.id))!.projectId, p.id);
    });

    test('routine, checklist item and file come back', () async {
      final r = await routines.create(
        title: 'Sabah',
        kind: RoutineKind.single,
        startDate: LogicalDate.fromDateTime(harness.clock.now()),
      );
      await routines.softDelete(r.id);
      final t = await tasks.create(title: 'Görev');
      final item = await checklist.add(t.id, 'Adım');
      await checklist.delete(item.id);
      final file = await attach(AttachmentOwnerType.task, t.id);
      await attachments.delete(file.id);
      for (final e in await trash.entries()) {
        await trash.restore(e);
      }
      expect(await trash.entries(), isEmpty);
      expect(await routines.get(r.id), isNotNull);
      expect(await checklist.getAll(t.id), hasLength(1));
      expect(await attachments.get(file.id), isNotNull);
    });
  });

  group('purge, empty and cleanup', () {
    test(
      'a project goes with tasks, checklist, files and time records',
      () async {
        final p = await projects.create(name: 'Tez');
        final a = await tasks.create(title: 'A', projectId: p.id);
        await checklist.add(a.id, 'Adım');
        final file = await attach(AttachmentOwnerType.task, a.id);
        final record = await timers.start(
          targetType: TimerTargetType.task,
          targetId: a.id,
          plannedMs: 60000,
          dayStartMinutes: 240,
        );
        await timers.finish(record.id);
        await projects.softDelete(p.id);
        await trash.purge((await trash.entries()).single);
        expect(await trash.entries(), isEmpty);
        expect(await tasks.get(a.id), isNull);
        expect(await tasks.getDeleted(), isEmpty);
        expect(await checklist.getAll(a.id), isEmpty);
        expect(await attachments.get(file.id), isNull);
        expect(
          File('${harness.root.path}/${file.relPath}').existsSync(),
          isFalse,
        );
        expect(await timers.get(record.id), isNull);
      },
    );

    test('a routine goes with steps, logs, files and sessions', () async {
      final r = await routines.create(
        title: 'Sabah',
        kind: RoutineKind.chain,
        startDate: LogicalDate.fromDateTime(harness.clock.now()),
      );
      final step = await routines.addStep(r.id, title: 'Su', durationSec: 60);
      final file = await attach(AttachmentOwnerType.routineStep, step.id);
      await routines.softDelete(r.id);
      await trash.purge((await trash.entries()).single);
      expect(await routines.getSteps(r.id), isEmpty);
      expect(await attachments.get(file.id), isNull);
      expect(await trash.entries(), isEmpty);
      expect(await routines.getDeleted(), isEmpty);
    });

    test('a file and a checklist item can be purged alone', () async {
      final t = await tasks.create(title: 'Görev');
      final item = await checklist.add(t.id, 'Adım');
      await checklist.delete(item.id);
      final file = await attach(AttachmentOwnerType.task, t.id);
      await attachments.delete(file.id);
      for (final e in await trash.entries()) {
        await trash.purge(e);
      }
      expect(await trash.entries(), isEmpty);
      expect(await checklist.getAll(t.id), isEmpty);
      expect(
        File('${harness.root.path}/${file.relPath}').existsSync(),
        isFalse,
      );
      expect(await tasks.get(t.id), isNotNull);
    });

    test('empty removes everything and counts it', () async {
      for (final title in ['a', 'b', 'c']) {
        final t = await tasks.create(title: title);
        await tasks.softDelete(t.id);
      }
      expect(await trash.empty(), 3);
      expect(await trash.entries(), isEmpty);
      expect(await trash.empty(), 0);
    });

    test('cleanup removes only what is older than the retention', () async {
      final old = await tasks.create(title: 'eski');
      await tasks.softDelete(old.id);
      advanceDays(20);
      final fresh = await tasks.create(title: 'yeni');
      await tasks.softDelete(fresh.id);
      advanceDays(11); // eski: 31 days, yeni: 11 days
      expect(await trash.cleanup(30), 1);
      expect([for (final e in await trash.entries()) e.title], ['yeni']);
      advanceDays(25);
      expect(await trash.cleanup(30), 1);
      expect(await trash.entries(), isEmpty);
    });
  });
}
