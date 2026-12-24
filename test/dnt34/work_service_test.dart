import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine_log.dart';
import 'package:task_flow/features/routines/domain/routine_run.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/data/surface_actions.dart';
import 'package:task_flow/features/timer/data/work_service.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

import 'work_support.dart';

void main() {
  late WorkApp app;
  setUp(() => app = WorkApp());

  for (final kind in JobKind.values) {
    group(kind.name, () {
      test('Bitir ends the session and completes the job', () async {
        final id = await app.job(kind);
        final session = await app.start(kind, id);
        app.minutes(12);
        final before = await app.picture();
        final change = (await app.work.finish(session.id))!;
        expect(await app.sessions.open(), isEmpty);
        expect(await app.isOpen(kind, id), isFalse);
        expect(await app.workedMinutes(kind, id), 12);
        expect(app.port.clears, greaterThan(0));
        // A second tap finds nothing to do.
        expect(await app.work.finish(session.id), isNull);
        await change.undo();
        expect(await app.picture(), before);
        expect((await app.sessions.active())!.isRunning, isTrue);
      });

      test('Bırak keeps the time and the job open', () async {
        final id = await app.job(kind);
        final session = await app.start(kind, id);
        app.minutes(12);
        final before = await app.picture();
        final change = (await app.work.leave(session.id))!;
        expect(await app.sessions.open(), isEmpty);
        expect(await app.isOpen(kind, id), isTrue);
        expect(await app.workedMinutes(kind, id), 12);
        await change.undo();
        expect(await app.picture(), before);
      });

      test('Bırak under a minute keeps nothing', () async {
        final id = await app.job(kind);
        final session = await app.start(kind, id);
        app.advance(const Duration(seconds: 59));
        await app.work.leave(session.id);
        expect(await app.sessions.open(), isEmpty);
        expect(await app.sessions.workedMs(kind.type, id), 0);
        expect(await app.isOpen(kind, id), isTrue);
      });

      test('Baştan forgets the session and starts from zero', () async {
        final id = await app.job(kind);
        final session = await app.start(kind, id);
        app.minutes(12);
        final before = await app.picture();
        final change = await app.work.restart(kind.type, id);
        final again = (await app.sessions.open()).single;
        expect(again.id, isNot(session.id));
        expect(again.isRunning, isTrue);
        expect(again.session.plannedMs, 30 * minuteMs);
        expect(await app.sessions.workedMs(kind.type, id), 0);
        await change.undo();
        expect(await app.picture(), before);
        expect((await app.sessions.open()).single.id, session.id);
      });

      test('Baştan opens a closed job again', () async {
        final id = await app.job(kind);
        final session = await app.start(kind, id);
        app.minutes(12);
        await app.work.finish(session.id);
        final before = await app.picture();
        final change = await app.work.restart(kind.type, id);
        expect(await app.isOpen(kind, id), isTrue);
        expect((await app.sessions.open()).single.isRunning, isTrue);
        await change.undo();
        expect(await app.picture(), before);
      });

      test('starting twice keeps one session', () async {
        final id = await app.job(kind);
        final first = await app.start(kind, id);
        final second = await app.start(kind, id);
        expect(second.id, first.id);
        app.minutes(3);
        await app.work.timer.pause(first.id);
        app.minutes(3);
        expect((await app.start(kind, id)).id, first.id);
        expect((await app.sessions.open()).single.isRunning, isTrue);
        expect(await app.workedMinutes(kind, id), 3);
      });

      test('a closed or deleted job does not start', () async {
        final id = await app.job(kind);
        await runSurfaceAction(app.work, app.ui, Surface.widget, 'complete', [
          if (kind.isTask) 'task' else 'routine',
          id,
        ]);
        expect(await app.isOpen(kind, id), isFalse);
        expect(await app.work.start(kind.type, id), isNull);
        expect(await app.work.start(kind.type, 'gone'), isNull);
      });

      test('every way of closing ends the open session', () async {
        final ways = <String, Future<WorkChange?> Function(String id)>{
          if (kind.isTask) ...{
            'done': app.work.completeTask,
            'later': (id) => app.work.postponeTask(id, workDay.addDays(1)),
            'out': (id) => app.work.planTasks({id}, null),
            'wait': (id) => app.work.setWaiting(id, waiting: true),
            'trash': (id) => app.work.deleteTasks({id}),
            if (kind == JobKind.proje) 'skip': app.work.skipTask,
          } else ...{
            for (final o in [
              RoutineOutcome.done,
              RoutineOutcome.notNeeded,
              RoutineOutcome.skipped,
            ])
              o.name: (id) => app.work.closeRoutines({id}, workDay, o),
            'trash': app.work.deleteRoutine,
          },
        };
        for (final MapEntry(key: name, value: close) in ways.entries) {
          final id = await app.job(kind, title: name);
          await app.start(kind, id);
          app.minutes(7);
          final before = await app.picture();
          final change = await close(id);
          expect(await app.sessions.open(), isEmpty, reason: name);
          expect(await app.workedMinutes(kind, id), 7, reason: name);
          await change!.undo();
          expect(await app.picture(), before, reason: 'undo $name');
          await app.work.leave((await app.sessions.active())!.id);
        }
      });
    });
  }

  group('undo', () {
    test('a session comes back paused when another one runs by now', () async {
      final a = await app.job(JobKind.gorev);
      final b = await app.job(JobKind.rutin);
      final session = await app.start(JobKind.gorev, a);
      app.minutes(10);
      final change = (await app.work.finish(session.id))!;
      app.advance(const Duration(seconds: 2));
      final other = await app.start(JobKind.rutin, b);
      app.advance(const Duration(seconds: 2));
      await change.undo();
      final open = {for (final r in await app.sessions.open()) r.id: r};
      expect(open[other.id]!.isRunning, isTrue);
      expect(open[session.id]!.isRunning, isFalse);
      expect(await app.workedMinutes(JobKind.gorev, a), 10);
    });

    test('takes back the amount asked after Bitir', () async {
      final id = await app.job(JobKind.gorev);
      final session = await app.start(JobKind.gorev, id);
      app.minutes(5);
      final before = await app.picture();
      final change = (await app.work.finish(session.id))!;
      await app.container
          .read(progressLogRepositoryProvider)
          .add(
            ownerType: 'task',
            ownerId: id,
            date: workDay,
            amount: 3,
            sessionId: session.id,
          );
      await change.undo();
      expect(await app.picture(), before);
    });

    // A deleted project comes back with its tasks and the timer.
    test('ek-proje-sil', () async {
      final id = await app.job(JobKind.proje);
      final project =
          (await app.container.read(projectRepositoryProvider).getAll()).single;
      await app.start(JobKind.proje, id);
      app.minutes(4);
      final before = await app.picture();
      final change = await app.work.deleteProject(project.id);
      expect(await app.sessions.open(), isEmpty);
      expect(await app.isOpen(JobKind.proje, id), isFalse);
      await change.undo();
      expect(await app.picture(), before);
    });

    test('several routines skipped at once come back at once', () async {
      final ids = {
        for (final k in [JobKind.rutin, JobKind.adimli, JobKind.kontrol])
          await app.job(k),
      };
      final before = await app.picture();
      final change = await app.work.closeRoutines(
        ids,
        workDay,
        RoutineOutcome.skipped,
      );
      for (final id in ids) {
        expect(await app.outcome(id), RoutineOutcome.skipped);
      }
      await change.undo();
      expect(await app.picture(), before);
    });
  });

  group('a stepped routine', () {
    test('keeps its progress when closed and opened again', () async {
      final id = await app.job(JobKind.adimli);
      final steps = await app.container
          .read(routineRepositoryProvider)
          .getSteps(id);
      await app.start(JobKind.adimli, id);
      app.minutes(4);
      final progress = withDone(
        StepProgress.empty,
        steps.first.id,
        workedMs: 4 * minuteMs,
      );
      await app.work.saveRun(id, workDay, progress, finished: false);
      await app.work.closeRoutines({id}, workDay, RoutineOutcome.skipped);
      final key = routineRunKey(id, workDay);
      expect(await app.ui.get(key), isNull);
      await app.work.reopenRoutine(id, workDay);
      expect(StepProgress.parse(await app.ui.get(key)).done, [steps.first.id]);
      // "Baştan" forgets the steps too.
      await app.work.restart(TimerTargetType.routine, id);
      final fresh = StepProgress.parse(await app.ui.get(key));
      expect(fresh.done, isEmpty);
      expect(
        stepElapsedMs(
          fresh,
          await app.sessions.workedMs(TimerTargetType.routine, id),
        ),
        0,
      );
    });

    test('the last step ends the session when the step ended', () async {
      final id = await app.job(JobKind.adimli);
      await app.start(JobKind.adimli, id);
      app.minutes(50);
      final change = await app.work.saveRun(
        id,
        workDay,
        const StepProgress(done: ['a', 'b', 'c'], markMs: 30 * minuteMs),
        finished: true,
        overrunMs: 20 * minuteMs,
      );
      expect(await app.outcome(id), RoutineOutcome.done);
      expect(await app.workedMinutes(JobKind.adimli, id), 30);
      await change!.undo();
      expect(await app.outcome(id), isNull);
      expect((await app.sessions.active())!.isRunning, isTrue);
    });

    // The timer is as long as the steps of today's weekday.
    test('ek-adimli-plan', () async {
      final id = await app.job(JobKind.spor, min: null);
      final routines = app.container.read(routineRepositoryProvider);
      await routines.addStep(id, title: 'salı', durationSec: 900);
      await routines.addStep(
        id,
        title: 'pazartesi',
        durationSec: 3600,
        weekdayMask: 1,
      );
      final session = await app.start(JobKind.spor, id);
      expect(session.session.plannedMs, 15 * minuteMs);
    });
  });

  group('amounts', () {
    test('are asked for the task, else for its project, else not', () async {
      final tasks = app.container.read(taskRepositoryProvider);
      final projects = app.container.read(projectRepositoryProvider);
      final p = await projects.create(
        name: 'Kitap',
        targetUnit: 'sayfa',
        targetTotal: 30,
      );
      final own = await tasks.create(
        title: 'a',
        projectId: p.id,
        targetUnit: 'soru',
        targetTotal: 10,
      );
      final viaProject = await tasks.create(title: 'b', projectId: p.id);
      final plain = await tasks.create(title: 'c');
      Future<AmountOwner?> ask(String id) async => await app.work.amountOwner(
        (await app.work.start(TimerTargetType.task, id))!,
      );
      expect(await ask(own.id), (type: 'task', id: own.id, unit: 'soru'));
      expect(await ask(viaProject.id), (
        type: 'project',
        id: p.id,
        unit: 'sayfa',
      ));
      expect(await ask(plain.id), isNull);
    });

    test('finishing outside the app leaves a note to ask later', () async {
      final tasks = app.container.read(taskRepositoryProvider);
      final task = await tasks.create(
        title: 'a',
        targetUnit: 'soru',
        targetTotal: 10,
      );
      final session = (await app.work.start(TimerTargetType.task, task.id))!;
      app.minutes(5);
      final done = await runSurfaceAction(
        app.work,
        app.ui,
        Surface.notification,
        'finish',
        [session.id],
      );
      expect(done, isTrue);
      expect(await app.ui.get(pendingAmountKey), session.id);
    });
  });

  group('days and leftovers', () {
    Future<void> close(int days) => app.work.closeStale(workDay.addDays(days));

    test('gun-sinir-duraklatilmis', () async {
      final id = await app.job(JobKind.gorev);
      final session = await app.start(JobKind.gorev, id);
      app.minutes(8);
      await app.work.timer.pause(session.id);
      await close(0);
      expect(await app.sessions.open(), hasLength(1));
      app.minutes(24 * 60);
      await close(1);
      expect(await app.sessions.open(), isEmpty);
      expect(await app.workedMinutes(JobKind.gorev, id), 8);
      expect(await app.isOpen(JobKind.gorev, id), isTrue);
    });

    test('gun-sinir-rutinsiz', () async {
      final id = await app.job(JobKind.gorev);
      final session = await app.start(JobKind.gorev, id);
      app.minutes(8);
      await app.work.timer.pause(session.id);
      app.minutes(24 * 60);
      final sub = app.container.listen(dayCloseProvider.future, (_, _) {});
      await sub.read();
      sub.close();
      expect(await app.sessions.open(), isEmpty);
    });

    test('gun-sinir-calisan', () async {
      app.harness.clock.jumpTo(DateTime(2026, 12, 2, 3, 40));
      final id = await app.job(JobKind.gorev);
      final session = await app.start(JobKind.gorev, id);
      app.minutes(30);
      await close(1);
      final open = (await app.sessions.open()).single;
      expect(open.id, session.id);
      expect(open.isRunning, isTrue);
      expect(open.date, workDay);
      expect(await app.workedMinutes(JobKind.gorev, id), 30);
    });

    test('gun-sinir-rutin-bitir', () async {
      app.harness.clock.jumpTo(DateTime(2026, 12, 2, 3, 40));
      final id = await app.job(JobKind.rutin);
      final session = await app.start(JobKind.rutin, id);
      app.minutes(30);
      // The closing run has already written the night off.
      await app.container.read(dayCloseServiceProvider).run(workDay.addDays(1));
      expect(await app.outcome(id), RoutineOutcome.missed);
      expect(await app.sessions.open(), hasLength(1));
      await app.work.finish(session.id);
      expect(await app.outcome(id), RoutineOutcome.done);
      expect(await app.outcome(id, day: workDay.addDays(1)), isNull);
    });

    test('saat-geri', () async {
      final id = await app.job(JobKind.gorev);
      final session = await app.start(JobKind.gorev, id);
      app.minutes(-60);
      expect(await app.workedMinutes(JobKind.gorev, id), 0);
      await app.work.leave(session.id);
      expect(await app.workedMinutes(JobKind.gorev, id), 0);
    });

    test('acilis-temizlik', () async {
      final db = app.harness.db;
      final repo = app.sessions;
      final tasks = app.container.read(taskRepositoryProvider);
      final done = await tasks.create(title: 'done');
      final gone = await tasks.create(title: 'gone');
      final fine = await tasks.create(title: 'fine');
      final routine = await app.job(JobKind.adimli);
      final step =
          (await app.container
                  .read(routineRepositoryProvider)
                  .getSteps(routine))
              .first;
      final closed = await app.job(JobKind.rutin);
      await tasks.complete(done.id);
      await tasks.softDelete(gone.id);
      await app.work.closeRoutines({closed}, workDay, RoutineOutcome.done);
      final end = app.now;
      // Sessions as an older version left them: still open, on closed jobs.
      app.minutes(-20);
      for (final (type, id) in [
        (TimerTargetType.task, done.id),
        (TimerTargetType.task, gone.id),
        (TimerTargetType.task, 'purged'),
        (TimerTargetType.routine, closed),
        (TimerTargetType.routineStep, step.id),
        (TimerTargetType.task, fine.id),
        (TimerTargetType.free, null),
      ]) {
        await repo.start(
          targetType: type,
          targetId: id,
          plannedMs: 25 * minuteMs,
          dayStartMinutes: 240,
        );
      }
      app.minutes(3 * 24 * 60);
      await app.work.cleanUp();
      final open = await repo.open();
      expect(open.map((r) => r.targetId), unorderedEquals([fine.id, null]));
      // The time stops where the job did, not days later.
      final row = await (db.select(
        db.timerSessions,
      )..where((t) => t.targetId.equals(gone.id))).getSingle();
      expect(row.endedAt, lessThanOrEqualTo(end));
      final before = await app.picture();
      await app.work.cleanUp();
      expect(await app.picture(), before);
    });
  });

  group('from outside the app', () {
    test('an action a surface does not have changes nothing', () async {
      final id = await app.job(JobKind.gorev);
      final session = await app.start(JobKind.gorev, id);
      final before = await app.picture();
      for (final surface in Surface.values) {
        for (final action in ['restart', 'leave', 'skip', 'delete', '']) {
          expect(
            await runSurfaceAction(app.work, app.ui, surface, action, [
              session.id,
            ]),
            isFalse,
          );
        }
      }
      expect(await app.picture(), before);
    });

    test('a double tap does the job once', () async {
      final id = await app.job(JobKind.rutin);
      Future<bool> tap(String action) => runSurfaceAction(
        app.work,
        app.ui,
        Surface.widget,
        action,
        ['routine', id],
      );
      expect(await tap('start'), isTrue);
      final session = (await app.sessions.active())!;
      Future<bool> press(String action) => runSurfaceAction(
        app.work,
        app.ui,
        Surface.widget,
        action,
        [session.id],
      );
      expect(await press('pause'), isTrue);
      expect(await press('pause'), isFalse);
      expect(await press('resume'), isTrue);
      expect(await press('resume'), isFalse);
      expect(await tap('complete'), isTrue);
      expect(await tap('complete'), isFalse);
      expect(await press('finish'), isFalse);
      expect(await app.outcome(id), RoutineOutcome.done);
    });
  });

  test('planned time is what is left of the estimate', () async {
    final id = await app.job(JobKind.gorev);
    final first = await app.start(JobKind.gorev, id);
    app.minutes(20);
    await app.work.leave(first.id);
    final second = await app.start(JobKind.gorev, id);
    expect(second.session.plannedMs, 10 * minuteMs);
    app.minutes(15);
    await app.work.leave(second.id);
    // Nothing left of it: the default length.
    final third = await app.start(JobKind.gorev, id);
    expect(third.session.plannedMs, 25 * minuteMs);
    expect(third.date, LogicalDate(2026, 12, 1));
  });
}
