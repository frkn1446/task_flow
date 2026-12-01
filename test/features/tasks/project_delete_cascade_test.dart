import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';

import '../../support/harness.dart';

/// A deleted project takes its tasks to the trash and brings them back on
/// "Geri al" (ROADMAP 1.2.1, carried over from 1.1.6 / DNT-19).
void main() {
  late AppHarness harness;
  late TaskRepository tasks;
  late ProjectRepository projects;

  setUp(() {
    harness = AppHarness();
    final ids = UuidV7Generator(harness.clock);
    Future<String> device() async => 'device-1';
    tasks = TaskRepository(harness.db, harness.clock, ids, device);
    projects = ProjectRepository(harness.db, harness.clock, ids, device);
  });

  test(
    'deleting a project trashes its tasks, restoring brings them back',
    () async {
      final tez = await projects.create(name: 'Tez');
      final other = await projects.create(name: 'Öteki');
      final a = await tasks.create(title: 'a', projectId: tez.id);
      await tasks.create(title: 'b', projectId: tez.id);
      await tasks.create(title: 'x', projectId: other.id);
      await tasks.create(title: 'inbox');
      await tasks.complete(a.id);

      await projects.softDelete(tez.id);
      expect(await tasks.getForProject(tez.id), isEmpty);
      expect((await tasks.getDeleted()).map((t) => t.title).toSet(), {
        'a',
        'b',
      });
      // Other projects and the Inbox are untouched.
      expect((await tasks.watchAll().first).map((t) => t.title).toSet(), {
        'x',
        'inbox',
      });

      harness.clock.advance(const Duration(minutes: 1));
      await projects.restore(tez.id);
      final back = await tasks.getForProject(tez.id);
      expect(back.map((t) => t.title), ['a', 'b']);
      // Done stays done: the state of the tasks is not touched.
      expect(back.first.isDone, isTrue);
      expect(await tasks.getDeleted(), isEmpty);
    },
  );

  test('tasks deleted before the project stay in the trash', () async {
    final tez = await projects.create(name: 'Tez');
    final a = await tasks.create(title: 'a', projectId: tez.id);
    await tasks.create(title: 'b', projectId: tez.id);
    await tasks.softDelete(a.id);
    harness.clock.advance(const Duration(minutes: 5));

    await projects.softDelete(tez.id);
    await projects.restore(tez.id);

    expect((await tasks.getForProject(tez.id)).map((t) => t.title), ['b']);
    expect((await tasks.getDeleted()).map((t) => t.title), ['a']);
  });

  test('a project without tasks deletes and restores fine', () async {
    final tez = await projects.create(name: 'Tez');
    await projects.softDelete(tez.id);
    await projects.restore(tez.id);
    expect(await projects.get(tez.id), isNotNull);
  });

  test('restoring an unknown project is refused', () async {
    await expectLater(projects.restore('nope'), throwsStateError);
  });

  test('restoring a live project changes nothing', () async {
    final tez = await projects.create(name: 'Tez');
    await tasks.create(title: 'a', projectId: tez.id);
    await projects.restore(tez.id);
    expect(await tasks.getForProject(tez.id), hasLength(1));
  });
}
