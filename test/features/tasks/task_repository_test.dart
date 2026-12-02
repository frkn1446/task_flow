import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

import '../../support/harness.dart';

void main() {
  late AppHarness harness;
  late TaskRepository repo;
  late ProjectRepository projects;
  late String projectId;

  setUp(() async {
    harness = AppHarness();
    final ids = UuidV7Generator(harness.clock);
    repo = TaskRepository(
      harness.db,
      harness.clock,
      ids,
      () async => 'device-1',
    );
    projects = ProjectRepository(
      harness.db,
      harness.clock,
      ids,
      () async => 'device-1',
    );
    projectId = (await projects.create(name: 'Tez')).id;
  });

  Future<List<String>> titles([String? id]) async =>
      (await repo.getForProject(id ?? projectId)).map((t) => t.title).toList();

  Future<Task> add(String title, {String? inProject, bool? repeatable}) =>
      repo.create(
        title: title,
        projectId: inProject ?? projectId,
        repeatable: repeatable ?? false,
      );

  group('create', () {
    test('only a title is needed', () async {
      final task = await add('Kaynak tara');
      expect(task.title, 'Kaynak tara');
      expect(task.projectId, projectId);
      expect(task.status, TaskStatus.open);
      expect(task.estimateMin, isNull);
      expect(task.priority, isNull);
      expect(task.postponeCount, 0);
      expect(task.repeatable, isFalse);
      expect(task.visibleOn, DeviceVisibility.allDevices);
      expect(task.localOnly, isFalse);
      expect(isUuidV7(task.id), isTrue);
      final row = await harness.db.select(harness.db.tasks).getSingle();
      expect(row.deviceId, 'device-1');
      expect(task.createdAt, harness.clock.now().toUtc());
    });

    test('tasks go to the end, in creation order', () async {
      await add('a');
      await add('b');
      await add('c');
      expect(await titles(), ['a', 'b', 'c']);
    });

    test('trims the title; a blank one is refused', () async {
      expect((await add('  x  ')).title, 'x');
      await expectLater(add('   '), throwsArgumentError);
      expect(await titles(), ['x']);
    });

    test('the Inbox has no project and its own order', () async {
      await add('proje işi');
      final inbox = await repo.create(title: 'inbox işi');
      expect(inbox.projectId, isNull);
      expect((await repo.watchInbox().first).map((t) => t.title), [
        'inbox işi',
      ]);
    });

    test('keeps the optional values it is given and drops nonsense', () async {
      final task = await repo.create(
        title: 't',
        projectId: projectId,
        estimateMin: 30,
        priority: 2,
        deadline: LogicalDate(2026, 12, 20),
        plannedDate: LogicalDate(2026, 12, 3),
        notes: ' not ',
      );
      expect(task.estimateMin, 30);
      expect(task.priority, 2);
      expect(task.deadline, LogicalDate(2026, 12, 20));
      expect(task.plannedDate, LogicalDate(2026, 12, 3));
      expect(task.notes, 'not');
      final odd = await repo.create(
        title: 'u',
        projectId: projectId,
        estimateMin: 0,
        priority: 9,
        notes: '  ',
      );
      expect(odd.estimateMin, isNull);
      expect(odd.priority, isNull);
      expect(odd.notes, isNull);
    });

    test('only pool items can repeat (DNT-14)', () async {
      final pool = await projects.create(name: 'Hobi', type: ProjectType.pool);
      expect(
        (await add('r', inProject: pool.id, repeatable: true)).repeatable,
        isTrue,
      );
      expect((await add('n', repeatable: true)).repeatable, isFalse);
      expect(
        (await repo.create(title: 'i', repeatable: true)).repeatable,
        isFalse,
      );
    });
  });

  group('update', () {
    test('saves every editable field and stamps the write', () async {
      final task = await add('a');
      harness.clock.advance(const Duration(minutes: 5));
      await repo.update(
        task.copyWith(
          title: ' Yeni ',
          notes: 'https://x.y',
          url: 'https://x.y',
          estimateMin: 45,
          priority: 1,
          deadline: LogicalDate(2026, 12, 30),
          plannedDate: LogicalDate(2026, 12, 2),
          energy: TaskEnergy.high,
          contextMask: TaskContext.toMask({
            TaskContext.home,
            TaskContext.phone,
          }),
          color: 3,
          emoji: '📚',
          targetUnit: 'sayfa',
          targetTotal: 120,
          localOnly: true,
          visibleOn: DeviceVisibility.toMask({DeviceVisibility.phone}),
        ),
      );
      final saved = (await repo.get(task.id))!;
      expect(saved.title, 'Yeni');
      expect(saved.energy, TaskEnergy.high);
      expect(saved.contexts, {TaskContext.home, TaskContext.phone});
      expect(saved.color, 3);
      expect(saved.emoji, '📚');
      expect(saved.targetUnit, 'sayfa');
      expect(saved.targetTotal, 120);
      expect(saved.localOnly, isTrue);
      expect(saved.visibleOn, 1);
      expect(saved.updatedAt.isAfter(task.updatedAt), isTrue);
      expect(saved.createdAt, task.createdAt);
    });

    test(
      'clearing a field empties it; hidden everywhere becomes visible',
      () async {
        final task = await repo.create(
          title: 'a',
          projectId: projectId,
          estimateMin: 10,
          priority: 3,
        );
        await repo.update(
          task.copyWith(
            estimateMin: null,
            priority: null,
            contextMask: 0,
            visibleOn: 0,
          ),
        );
        final saved = (await repo.get(task.id))!;
        expect(saved.estimateMin, isNull);
        expect(saved.priority, isNull);
        expect(saved.contextMask, isNull);
        expect(saved.visibleOn, DeviceVisibility.allDevices);
      },
    );

    test('a blank title and unknown ids are refused', () async {
      final task = await add('a');
      await expectLater(
        repo.update(task.copyWith(title: ' ')),
        throwsArgumentError,
      );
      await expectLater(
        repo.update(task.copyWith(id: 'nope')),
        throwsStateError,
      );
    });

    test('the repeatable flag follows the project type', () async {
      final pool = await projects.create(name: 'Hobi', type: ProjectType.pool);
      final item = await add('r', inProject: pool.id);
      await repo.update(item.copyWith(repeatable: true));
      expect((await repo.get(item.id))!.repeatable, isTrue);
      final plain = await add('p');
      await repo.update(plain.copyWith(repeatable: true));
      expect((await repo.get(plain.id))!.repeatable, isFalse);
    });
  });

  group('complete / reopen / restoreState', () {
    test('complete marks done and keeps the key; undo restores it', () async {
      final a = await add('a');
      await add('b');
      harness.clock.advance(const Duration(minutes: 1));
      final before = await repo.complete(a.id);
      final done = (await repo.get(a.id))!;
      expect(done.status, TaskStatus.done);
      expect(done.doneAt, harness.clock.now().toUtc());
      expect(done.sortKey, a.sortKey);
      await repo.restoreState(before);
      final back = (await repo.get(a.id))!;
      expect(back.status, TaskStatus.open);
      expect(back.doneAt, isNull);
      expect(await titles(), ['a', 'b']);
    });

    test('reopen un-ticks a done task in its old place', () async {
      final a = await add('a');
      await add('b');
      await repo.complete(a.id);
      await repo.reopen(a.id);
      expect((await repo.get(a.id))!.isOpen, isTrue);
      expect(await titles(), ['a', 'b']);
    });

    test('a repeatable pool item goes to the end and stays open', () async {
      final pool = await projects.create(name: 'Hobi', type: ProjectType.pool);
      final a = await add('a', inProject: pool.id, repeatable: true);
      await add('b', inProject: pool.id);
      await add('c', inProject: pool.id);
      final before = await repo.complete(a.id);
      expect(await titles(pool.id), ['b', 'c', 'a']);
      expect((await repo.get(a.id))!.status, TaskStatus.open);
      await repo.restoreState(before);
      expect(await titles(pool.id), ['a', 'b', 'c']);
    });

    test('a lone repeatable item stays where it is', () async {
      final pool = await projects.create(name: 'Hobi', type: ProjectType.pool);
      final a = await add('a', inProject: pool.id, repeatable: true);
      await repo.complete(a.id);
      expect(await titles(pool.id), ['a']);
    });

    test('unknown ids are refused', () async {
      await expectLater(repo.complete('nope'), throwsStateError);
      await expectLater(repo.reopen('nope'), throwsStateError);
    });
  });

  group('waiting and skip', () {
    test('waiting and back keeps the place', () async {
      final a = await add('a');
      await add('b');
      await repo.setWaiting(a.id, waiting: true);
      expect((await repo.get(a.id))!.isWaiting, isTrue);
      await repo.setWaiting(a.id, waiting: false);
      expect((await repo.get(a.id))!.isOpen, isTrue);
      expect(await titles(), ['a', 'b']);
    });

    test(
      'skip moves the active task behind the next one; undo restores',
      () async {
        final a = await add('a');
        await add('b');
        await add('c');
        final before = await repo.skip(a.id);
        expect(await titles(), ['b', 'a', 'c']);
        await repo.restoreState(before!);
        expect(await titles(), ['a', 'b', 'c']);
      },
    );

    test('skipping over a waiting task leaves it in place', () async {
      final a = await add('a');
      final w = await add('w');
      await add('b');
      await repo.setWaiting(w.id, waiting: true);
      await repo.skip(a.id);
      expect(await titles(), ['w', 'b', 'a']);
    });

    test('nothing to skip to returns null', () async {
      final a = await add('a');
      expect(await repo.skip(a.id), isNull);
      await add('b');
      final b = (await repo.getForProject(projectId)).last;
      await repo.complete(b.id);
      expect(await repo.skip(a.id), isNull);
    });

    test('many skips never break the order and rebalance long keys', () async {
      final ids = [
        for (final t in ['a', 'b', 'c']) (await add(t)).id,
      ];
      for (var i = 0; i < 120; i++) {
        final first = (await repo.getForProject(projectId)).first;
        await repo.skip(first.id);
      }
      final tasks = await repo.getForProject(projectId);
      expect(tasks.map((t) => t.id).toSet(), ids.toSet());
      expect(tasks.every((t) => t.sortKey.length <= 50), isTrue);
    });
  });

  group('postpone', () {
    test('plans the day, counts it, and undo restores', () async {
      final a = await add('a');
      final before = await repo.postpone(a.id, LogicalDate(2026, 12, 3));
      final moved = (await repo.get(a.id))!;
      expect(moved.plannedDate, LogicalDate(2026, 12, 3));
      expect(moved.postponeCount, 1);
      await repo.postpone(a.id, LogicalDate(2026, 12, 9));
      expect((await repo.get(a.id))!.postponeCount, 2);
      await repo.restoreState(before);
      final back = (await repo.get(a.id))!;
      expect(back.plannedDate, isNull);
      expect(back.postponeCount, 0);
    });
  });

  group('move', () {
    test('puts a task between two others', () async {
      final a = await add('a');
      final b = await add('b');
      final c = await add('c');
      await repo.move(c.id, afterId: a.id, beforeId: b.id);
      expect(await titles(), ['a', 'c', 'b']);
      await repo.move(c.id, beforeId: a.id);
      expect(await titles(), ['c', 'a', 'b']);
      await repo.move(c.id, afterId: b.id);
      expect(await titles(), ['a', 'b', 'c']);
    });

    test('repeated moves into the same gap stay ordered', () async {
      final a = await add('a');
      final z = await add('z');
      final m = await add('m');
      for (var i = 0; i < 80; i++) {
        await repo.move(m.id, afterId: a.id, beforeId: z.id);
        await repo.move(z.id, afterId: m.id);
        await repo.move(z.id, afterId: a.id, beforeId: m.id);
        await repo.move(m.id, afterId: z.id);
      }
      expect(await titles(), ['a', 'z', 'm']);
      final keys = (await repo.getForProject(projectId)).map((t) => t.sortKey);
      expect(keys.every((k) => k.length <= 50), isTrue);
    });

    test('the Inbox can be reordered too', () async {
      final a = await repo.create(title: 'a');
      final b = await repo.create(title: 'b');
      await repo.move(b.id, beforeId: a.id);
      expect((await repo.watchInbox().first).map((t) => t.title), ['b', 'a']);
    });
  });

  group('bulk and delete', () {
    test('sets the duration of many tasks in one go', () async {
      final a = await add('a');
      final b = await add('b');
      await add('c');
      await repo.setEstimateMany([a.id, b.id], 20);
      final all = await repo.getForProject(projectId);
      expect(all.map((t) => t.estimateMin), [20, 20, null]);
      await repo.setEstimateMany([a.id], null);
      expect((await repo.get(a.id))!.estimateMin, isNull);
    });

    test('delete hides a task and restore brings it back', () async {
      final a = await add('a');
      await add('b');
      await repo.softDelete(a.id);
      expect(await titles(), ['b']);
      expect(await repo.get(a.id), isNull);
      expect((await repo.getDeleted()).map((t) => t.title), ['a']);
      await expectLater(repo.softDelete(a.id), throwsStateError);
      await repo.restore(a.id);
      expect(await titles(), ['a', 'b']);
    });

    test('many tasks go to the trash and back together', () async {
      final a = await add('a');
      final b = await add('b');
      await add('c');
      await repo.softDeleteMany([a.id, b.id]);
      expect(await titles(), ['c']);
      await repo.restoreMany([a.id, b.id]);
      expect(await titles(), ['a', 'b', 'c']);
    });
  });

  group('watching', () {
    test('streams follow the data', () async {
      final stream = repo.watchProject(projectId);
      final all = repo.watchAll();
      expect(await stream.first, isEmpty);
      final a = await add('a');
      await add('x', inProject: (await projects.create(name: 'Başka')).id);
      expect((await stream.first).map((t) => t.id), [a.id]);
      expect(await all.first, hasLength(2));
      expect((await repo.watch(a.id).first)!.title, 'a');
      await repo.softDelete(a.id);
      expect(await repo.watch(a.id).first, isNull);
    });
  });

  group('create with the import fields (ROADMAP 1.4)', () {
    test('energy, contexts and target are stored', () async {
      final task = await repo.create(
        title: 'Oku',
        projectId: projectId,
        energy: TaskEnergy.low,
        contextMask: TaskContext.toMask([TaskContext.home, TaskContext.phone]),
        targetUnit: ' sayfa ',
        targetTotal: 10,
      );
      expect(task.energy, TaskEnergy.low);
      expect(task.contexts, {TaskContext.home, TaskContext.phone});
      expect(task.targetUnit, 'sayfa');
      expect(task.targetTotal, 10);
      final plain = await repo.create(title: 'Düz', contextMask: 0);
      expect(plain.energy, isNull);
      expect(plain.contextMask, isNull);
      expect(plain.targetUnit, isNull);
    });
  });

  group('moveToProject (ROADMAP 1.4.1)', () {
    test('goes to the end of the project and keeps its state', () async {
      final other = (await projects.create(name: 'Öteki')).id;
      await add('Var', inProject: other);
      final inbox = await repo.create(title: 'Gelen', estimateMin: 20);
      final before = await repo.moveToProject(inbox.id, other);
      expect(before.projectId, isNull);
      expect(await titles(other), ['Var', 'Gelen']);
      expect(await repo.watchInbox().first, isEmpty);
      final moved = (await repo.get(inbox.id))!;
      expect(moved.estimateMin, 20);
      expect(moved.projectId, other);
    });

    test('into an empty project, and back to the Inbox', () async {
      final inbox = await repo.create(title: 'Gelen');
      await repo.moveToProject(inbox.id, projectId);
      expect(await titles(), ['Gelen']);
      await repo.moveToProject(inbox.id, null);
      expect((await repo.watchInbox().first).map((t) => t.title), ['Gelen']);
      expect(await titles(), isEmpty);
    });

    test('restoreMove puts it back where it was', () async {
      await repo.create(title: 'Önce');
      final second = await repo.create(title: 'Sonra');
      final before = await repo.moveToProject(second.id, projectId);
      await repo.restoreMove(before);
      final inbox = await repo.watchInbox().first;
      expect(inbox.map((t) => t.title), ['Önce', 'Sonra']);
      expect(inbox.last.sortKey, before.sortKey);
      expect(await titles(), isEmpty);
    });

    test('a repeatable item stops repeating outside a pool', () async {
      final pool = (await projects.create(
        name: 'Hobi',
        type: ProjectType.pool,
      )).id;
      final item = await repo.create(
        title: 'Gitar',
        projectId: pool,
        repeatable: true,
      );
      expect(item.repeatable, isTrue);
      await repo.moveToProject(item.id, projectId);
      expect((await repo.get(item.id))!.repeatable, isFalse);
      await repo.moveToProject(item.id, null);
      expect((await repo.get(item.id))!.repeatable, isFalse);
    });

    test('an unknown task is an error', () async {
      expect(() => repo.moveToProject('yok', projectId), throwsStateError);
    });
  });

  group('flow bridge', () {
    test('a task maps to the engine fact', () async {
      final task = await repo.create(
        title: 'a',
        projectId: projectId,
        estimateMin: 15,
      );
      final flow = task.flowTask;
      expect(flow.id, task.id);
      expect(flow.estimateMin, 15);
      expect(TaskStatus.fromStorage('waiting'), TaskStatus.waiting);
      expect(() => TaskStatus.fromStorage('x'), throwsFormatException);
      expect(() => TaskEnergy.fromStorage('x'), throwsFormatException);
      expect(TaskEnergy.fromStorage('low'), TaskEnergy.low);
      expect(TaskContext.toMask(const []), isNull);
      expect(DeviceVisibility.fromMask(15), DeviceVisibility.values.toSet());
    });
  });
}
