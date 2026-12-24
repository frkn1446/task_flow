import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/jobs/data/job_form_service.dart';
import 'package:task_flow/features/jobs/domain/job_draft.dart';
import 'package:task_flow/features/jobs/presentation/job_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/tasks/data/checklist_repository.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

import '../../dnt34/work_support.dart';

final LogicalDate _tomorrow = workDay.addDays(1);

void main() {
  late WorkApp app;
  late JobFormService service;
  late ChecklistRepository checklist;

  setUp(() {
    app = WorkApp();
    service = app.container.read(jobFormServiceProvider);
    checklist = app.container.read(checklistRepositoryProvider);
  });

  Future<Task> addTask({
    JobWhen when = JobWhen.today,
    int? timeMin,
    List<String> steps = const [],
  }) async {
    await service.create(
      JobDraft(title: 'İş', when: when, timeMin: timeMin, steps: steps),
      today: workDay,
    );
    return (await app.tasks.watchAll().first).single;
  }

  Future<int?> timeOn(String id, LogicalDate day) =>
      app.container.read(reminderRepositoryProvider).timeOfTask(id, day);

  group('rules from weekdays', () {
    test('are written in their shortest form and read back', () {
      expect(ruleOfDays(allDays), const RecurrenceRule.daily());
      expect(ruleOfDays({1, 2, 3, 4, 5}), const RecurrenceRule.weekdays());
      expect(ruleOfDays({6, 7}), const RecurrenceRule.weekends());
      expect(
        ruleOfDays({1, 2, 3, 4, 6}),
        RecurrenceRule.weekly([1, 2, 3, 4, 6]),
      );
      for (final days in [
        allDays,
        {1, 2, 3, 4, 5},
        {6, 7},
        {2, 7},
      ]) {
        expect(daysOfRule(ruleOfDays(days)), days);
      }
      expect(daysOfRule(RecurrenceRule.everyNDays(3)), isNull);
    });
  });

  group('the hour of a task', () {
    test(
      'moves along when the task is postponed, and back with undo',
      () async {
        final task = await addTask(timeMin: 600);
        expect(await timeOn(task.id, workDay), 600);
        final change = await app.work.postponeTask(task.id, _tomorrow);
        expect(await timeOn(task.id, _tomorrow), 600);
        expect(await timeOn(task.id, workDay), isNull);
        await change.undo();
        expect(await timeOn(task.id, workDay), 600);
      },
    );

    test('is back when the task returns to the plan by undo', () async {
      final task = await addTask(timeMin: 600);
      final change = await app.work.planTasks({task.id}, null);
      expect(await timeOn(task.id, workDay), 600); // kept, but not counted
      await change.undo();
      expect((await app.tasks.get(task.id))!.plannedDate, workDay);
      expect(await timeOn(task.id, workDay), 600);
    });

    test('changes and goes with the form', () async {
      final task = await addTask(timeMin: 600);
      await service.saveTask(
        task.id,
        const JobDraft(title: 'İş', timeMin: 660),
        today: workDay,
      );
      expect(await timeOn(task.id, workDay), 660);
      expect(
        await app.container.read(reminderRepositoryProvider).getAll(),
        hasLength(1),
      );
      await service.saveTask(
        task.id,
        const JobDraft(title: 'İş'),
        today: workDay,
      );
      expect(await timeOn(task.id, workDay), isNull);
    });
  });

  group('saving a task', () {
    test('an older day stays while the answer is still Bugün', () async {
      final task = await addTask();
      await app.tasks.plan(task.id, workDay.addDays(-2));
      await service.saveTask(
        task.id,
        const JobDraft(title: 'Yeni ad', minutes: 25),
        today: workDay,
      );
      final saved = (await app.tasks.get(task.id))!;
      expect(saved.title, 'Yeni ad');
      expect(saved.estimateMin, 25);
      expect(saved.plannedDate, workDay.addDays(-2));
    });

    test('Sonra takes it out of the plan and closes its timer', () async {
      final task = await addTask();
      await app.work.start(TimerTargetType.task, task.id);
      app.harness.clock.advance(const Duration(minutes: 5));
      await service.saveTask(
        task.id,
        const JobDraft(title: 'İş', when: JobWhen.later),
        today: workDay,
      );
      expect((await app.tasks.get(task.id))!.plannedDate, isNull);
      expect(await app.sessions.active(), isNull);
    });

    test('another day, and a task that is gone', () async {
      final task = await addTask();
      await service.saveTask(
        task.id,
        JobDraft(title: 'İş', when: JobWhen.onDate, date: _tomorrow),
        today: workDay,
      );
      expect((await app.tasks.get(task.id))!.plannedDate, _tomorrow);
      expect(
        await service.saveTask(
          'yok',
          const JobDraft(title: 'x'),
          today: workDay,
        ),
        isNull,
      );
    });
  });

  test('a task that starts to repeat becomes a routine, and back', () async {
    final task = await addTask(steps: ['a', 'b'], timeMin: 480);
    await app.tasks.edit(
      task.id,
      (t) => t.copyWith(url: 'https://x.org', emoji: '📚', priority: 1),
    );
    final change = await service.saveTask(
      task.id,
      const JobDraft(
        title: 'Tekrar',
        when: JobWhen.repeat,
        rule: RecurrenceRule.weekdays(),
        timeMin: 480,
        steps: ['c'],
        note: 'not',
      ),
      today: workDay,
    );
    expect(await app.tasks.watchAll().first, isEmpty);
    final routine = (await app.routines.getAll()).single;
    expect(routine.kind, RoutineKind.chain);
    expect(routine.rule, const RecurrenceRule.weekdays());
    expect(routine.exactTime, 480);
    expect((routine.emoji, routine.priority), ('📚', 1));
    expect(routine.notes, 'not\nhttps://x.org');
    expect((await app.routines.getSteps(routine.id)).map((s) => s.title), [
      'a',
      'b',
      'c',
    ]);

    await change!.undo();
    expect(await app.routines.getAll(), isEmpty);
    expect((await app.tasks.watchAll().first).single.id, task.id);
    expect(await checklist.getAll(task.id), hasLength(2));
  });

  test('a routine that stops repeating becomes a task, and back', () async {
    await service.create(
      const JobDraft(title: 'R', when: JobWhen.repeat, steps: ['a']),
      today: workDay,
    );
    final routine = (await app.routines.getAll()).single;
    final change = await service.saveRoutine(
      routine.copyWith(emoji: '🏃'),
      const JobDraft(title: 'Bir kez', minutes: 10),
      today: workDay,
    );
    expect(await app.routines.getAll(), isEmpty);
    final task = (await app.tasks.watchAll().first).single;
    expect((task.title, task.emoji), ('Bir kez', '🏃'));
    expect((task.plannedDate, task.estimateMin), (workDay, 10));
    expect((await checklist.getAll(task.id)).single.title, 'a');
    await change!.undo();
    expect(await app.tasks.watchAll().first, isEmpty);
    expect((await app.routines.getAll()).single.id, routine.id);
  });

  group('the kind of a routine follows from its steps', () {
    Future<Routine> saved(
      RoutineKind kind, {
      List<String> steps = const [],
    }) async {
      final r = await app.routines.create(
        title: 'R',
        kind: kind,
        startDate: workDay,
      );
      await service.saveRoutine(
        r,
        JobDraft(title: 'R', when: JobWhen.repeat, steps: steps),
        today: workDay,
      );
      return (await app.routines.get(r.id))!;
    }

    test('', () async {
      expect((await saved(RoutineKind.single)).kind, RoutineKind.single);
      expect(
        (await saved(RoutineKind.single, steps: ['a'])).kind,
        RoutineKind.chain,
      );
      expect((await saved(RoutineKind.chain)).kind, RoutineKind.single);
      expect((await saved(RoutineKind.check)).kind, RoutineKind.check);
      expect((await saved(RoutineKind.workout)).kind, RoutineKind.workout);
    });

    test('a new hour asks for a reminder, a gone hour is gone', () async {
      final r = await saved(RoutineKind.single);
      await service.saveRoutine(
        r,
        const JobDraft(title: 'R', when: JobWhen.repeat, timeMin: 450),
        today: workDay,
      );
      final timed = (await app.routines.get(r.id))!;
      expect(
        (timed.timeMode, timed.exactTime, timed.remind),
        (TimeMode.exact, 450, true),
      );
      await service.saveRoutine(
        timed,
        const JobDraft(title: 'R', when: JobWhen.repeat),
        today: workDay,
      );
      final free = (await app.routines.get(r.id))!;
      expect((free.timeMode, free.exactTime), (TimeMode.none, null));
      expect(
        await service.saveRoutine(
          r.copyWith(id: 'yok'),
          const JobDraft(title: 'x', when: JobWhen.repeat),
          today: workDay,
        ),
        isNull,
      );
    });
  });
}
