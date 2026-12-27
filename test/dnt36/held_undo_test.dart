import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/engines/today_builder/today_builder.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

import '../dnt34/work_support.dart';

/// A project that comes to rest takes its jobs off Bugün; "Geri al" brings
/// back the project, the jobs and the timer that ended (DNT-36 (4)).
void main() {
  late WorkApp app;

  setUp(() => app = WorkApp());

  ProjectRepository projects() => app.container.read(projectRepositoryProvider);

  Future<List<String>> todayTasks() async {
    app.container.listen(todayDataProvider(phoneVisibleBit), (_, _) {});
    await app.settle();
    return app.container.read(todayDataProvider(phoneVisibleBit)).view.tasks;
  }

  /// A project with a job for today that runs, one left from yesterday, one
  /// for tomorrow, a closed one and one without a day.
  Future<(Project, String)> seed() async {
    final project = await projects().create(name: 'Tez');
    Future<String> task(String title, int? day) async =>
        (await app.tasks.create(
          title: title,
          projectId: project.id,
          plannedDate: day == null ? null : workDay.addDays(day),
          estimateMin: 30,
        )).id;
    final running = await task('bugün', 0);
    await task('dünden', -1);
    await task('yarın', 1);
    await app.work.completeTask(await task('biten', 0));
    await task('günsüz', null);
    return (project, running);
  }

  for (final status in [
    ProjectStatus.onHold,
    ProjectStatus.someday,
    ProjectStatus.archived,
  ]) {
    test('${status.name}: hides, ends the timer, and comes back', () async {
      final (project, id) = await seed();
      await app.start(JobKind.gorev, id);
      app.minutes(12);
      expect(await todayTasks(), hasLength(2));
      final before = await app.picture();
      final clears = app.port.clears;

      final (:change, :hidden) = await app.work.saveProject(
        project.copyWith(status: status),
        deviceBit: phoneVisibleBit,
      );
      expect(hidden, 2);
      expect(await todayTasks(), isEmpty);
      expect(await app.sessions.open(), isEmpty);
      expect(app.port.clears, greaterThan(clears));
      final shown = app.port.shown.length;
      // The time worked so far counts.
      expect(await app.workedMinutes(JobKind.gorev, id), 12);

      await change.undo();
      expect((await projects().get(project.id))!.status, ProjectStatus.active);
      expect(await todayTasks(), hasLength(2));
      expect(await app.picture(), before);
      expect((await app.sessions.open()).single.isRunning, isTrue);
      expect(app.port.shown.length, greaterThan(shown));
    });
  }

  test('a running job without a day is one of the hidden ones', () async {
    final project = await projects().create(name: 'Tez');
    final task = await app.tasks.create(title: 'oku', projectId: project.id);
    await app.work.start(TimerTargetType.task, task.id);
    final result = await app.work.saveProject(
      project.copyWith(status: ProjectStatus.onHold),
      deviceBit: phoneVisibleBit,
    );
    expect(result.hidden, 1);
  });

  test('nothing is hidden without a job today or by another edit', () async {
    final (project, id) = await seed();
    await app.start(JobKind.gorev, id);
    final renamed = await app.work.saveProject(
      project.copyWith(name: 'Tez 2'),
      deviceBit: phoneVisibleBit,
    );
    expect(renamed.hidden, 0);
    expect(await app.sessions.open(), hasLength(1));

    final empty = await projects().create(name: 'Boş');
    final held = await app.work.saveProject(
      empty.copyWith(status: ProjectStatus.onHold),
      deviceBit: phoneVisibleBit,
    );
    expect(held.hidden, 0);
    // The timer of another project goes on.
    expect(await app.sessions.open(), hasLength(1));

    // From one rest to another: they were hidden already.
    await app.work.saveProject(
      project.copyWith(status: ProjectStatus.onHold),
      deviceBit: phoneVisibleBit,
    );
    final again = await app.work.saveProject(
      project.copyWith(status: ProjectStatus.archived),
      deviceBit: phoneVisibleBit,
    );
    expect(again.hidden, 0);
  });

  test('the jobs show again when the project is active again', () async {
    final (project, _) = await seed();
    final before = await todayTasks();
    await app.work.saveProject(
      project.copyWith(status: ProjectStatus.onHold),
      deviceBit: phoneVisibleBit,
    );
    expect(await todayTasks(), isEmpty);
    final back = await app.work.saveProject(
      project,
      deviceBit: phoneVisibleBit,
    );
    expect(back.hidden, 0);
    expect(await todayTasks(), before);
  });
}
