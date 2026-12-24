import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/app/locale.dart';
import 'package:task_flow/core/clock/minute_provider.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/budget/budget.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/calendar/presentation/day_info_provider.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/data/work_service.dart';
import 'package:task_flow/features/today/presentation/budget_providers.dart';
import 'package:task_flow/features/today/presentation/budget_text.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/features/widgets/presentation/widget_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

import 'work_support.dart';

/// Phase C of DNT-34 over the real providers and database.
void main() {
  late WorkApp app;
  final l10n = lookupAppLocalizations(appLocale);

  setUp(() {
    app = WorkApp();
    app.container
      ..listen(dayBudgetProvider(1), (_, _) {})
      ..listen(dayInfoProvider(workDay), (_, _) {})
      ..listen(widgetSnapshotProvider, (_, _) {});
  });

  Future<BudgetResult> now() async {
    app.container.read(minuteTickProvider.notifier).tick();
    await app.settle();
    return app.container.read(dayBudgetProvider(1)).result;
  }

  test('a running timer comes off live, without any change of data', () async {
    final id = await app.job(JobKind.gorev, min: 60);
    await app.start(JobKind.gorev, id);
    final before = await now();
    expect(before.remainingWork, 60);
    app.minutes(25);
    final after = await now();
    expect(after.remainingWork, 35);
    expect(after.finishMinute, before.finishMinute);
    expect(after.used, 25);
  });

  test('a task keeps the work of earlier days, a routine does not', () async {
    final task = await app.job(JobKind.gorev, min: 60);
    final routine = await app.job(JobKind.rutin);
    for (final (kind, id) in [
      (JobKind.gorev, task),
      (JobKind.rutin, routine),
    ]) {
      final s = await app.start(kind, id);
      app.minutes(20);
      await app.work.leave(s.id);
    }
    final today = await now();
    expect((today.jobs, today.routines), (40, 10));
    app.minutes(24 * 60);
    app.container.invalidate(todayProvider);
    final tomorrow = await now();
    expect((tomorrow.jobs, tomorrow.routines), (40, 30));
    expect(tomorrow.used, 0);
  });

  test('gun-sinir-butce', () async {
    await app.job(JobKind.rutin);
    final id = await app.job(JobKind.adimli);
    await app.work.closeRoutines({id}, workDay, RoutineOutcome.done);
    expect((await now()).remainingWork, 30);
    app.minutes(24 * 60);
    app.container.invalidate(todayProvider);
    expect((await now()).remainingWork, 60);
  });

  test('"Bugüne al" brings a project task into the time of today', () async {
    final id = await app.job(JobKind.proje);
    expect((await now()).remainingWork, 30);
    final change = await app.work.planTasks({id}, null);
    expect((await now()).remainingWork, 0);
    final view = app.container.read(todayDataProvider(1)).view;
    expect(view.next.single.taskId, id);
    expect(view.tasks, isEmpty);
    await change.undo();
    expect((await now()).remainingWork, 30);
  });

  test('steps of another weekday do not count (ek-gunluk-adim)', () async {
    final routines = app.container.read(routineRepositoryProvider);
    final id = await app.job(JobKind.adimli, min: null);
    await routines.addStep(id, title: 'bugün', durationSec: 600);
    await routines.addStep(
      id,
      title: 'pazartesi',
      durationSec: 3600,
      weekdayMask: 1,
    );
    final today = await now();
    expect(today.remainingWork, 10);
    // The coming Monday has both.
    final monday = workDay.addDays(6);
    app.container.listen(dayInfoProvider(monday), (_, _) {});
    await app.settle();
    expect(
      app.container.read(dayInfoProvider(monday)).budget.remainingWork,
      70,
    );
  });

  /// Everything a person can do, in a fixed random order; after each step
  /// the rules of C7 hold and every surface says the same.
  for (final seed in [1, 34, 2026]) {
    test('random days keep the rules (seed $seed)', () async {
      final random = Random(seed);
      final jobs = <(JobKind, String)>[];
      for (final kind in JobKind.values) {
        final min = random.nextInt(4) == 0 ? null : 10 + random.nextInt(50);
        jobs.add((kind, await app.job(kind, min: min)));
      }
      var workedMs = 0;
      for (var step = 0; step < 25; step++) {
        final (kind, id) = jobs[random.nextInt(jobs.length)];
        final before = await now();
        final state = await app.picture();
        final active = await app.sessions.active();
        final action = random.nextInt(8);
        WorkChange? change;
        var closes = false;
        switch (action) {
          case 0 || 1:
            await app.work.start(kind.type, id);
          case 2 when active != null:
            await app.work.timer.toggle(active.id);
          case 3 when active != null:
            change = await app.work.finish(active.id);
            closes = true;
          case 4 when active != null:
            change = await app.work.leave(active.id);
          case 5:
            change = await app.work.restart(kind.type, id);
          case 6:
            change = kind.isTask
                ? await app.work.completeTask(id)
                : await app.work.closeRoutines(
                    {id},
                    workDay,
                    random.nextBool()
                        ? RoutineOutcome.done
                        : RoutineOutcome.skipped,
                  );
            closes = true;
        }
        final after = await now();
        final reason = 'seed $seed step $step action $action ${kind.name}';
        expect(after.remainingWork, greaterThanOrEqualTo(0), reason: reason);
        if (closes) {
          expect(
            after.remainingWork,
            lessThanOrEqualTo(before.remainingWork),
            reason: reason,
          );
        }

        // One number everywhere.
        final plan = app.container.read(dayInfoProvider(workDay)).budget;
        expect(plan.remainingWork, after.remainingWork, reason: reason);
        expect(plan.finishMinute, after.finishMinute, reason: reason);
        final widget = app.container.read(widgetSnapshotProvider)!;
        expect(
          widget.remainingAt(app.now),
          after.remainingWork,
          reason: reason,
        );
        expect(
          widget.finishAt(app.now) ~/ minuteMs,
          DateTime(2026, 12, 1, 0, after.finishMinute).millisecondsSinceEpoch ~/
              minuteMs,
          reason: reason,
        );
        expect(
          widget.statusAt(app.now) == 'tight',
          after.mayNotFinish,
          reason: reason,
        );

        if (change != null && random.nextBool()) {
          await change.undo();
          final back = await now();
          expect(back.remainingWork, before.remainingWork, reason: reason);
          expect(back.used, before.used, reason: reason);
          expect(await app.picture(), state, reason: reason);
        }

        // Time passes: never counted twice, never lost.
        final running = await app.sessions.active();
        final sum = await now();
        final by = random.nextInt(9);
        app.minutes(by);
        final later = await now();
        final counts = running?.isRunning ?? false;
        expect(later.used, sum.used + (counts ? by : 0), reason: reason);
        workedMs += counts ? by * minuteMs : 0;
        expect(later.used * minuteMs, lessThanOrEqualTo(workedMs));
      }
    });
  }

  test('the task repository and the plan agree on what is planned', () async {
    final tasks = app.container.read(taskRepositoryProvider);
    await tasks.create(
      title: 'dünden',
      plannedDate: workDay.addDays(-1),
      estimateMin: 15,
    );
    await tasks.create(title: 'yarın', plannedDate: workDay.addDays(1));
    expect((await now()).remainingWork, 15);
    expect(
      app.container.read(dayInfoProvider(workDay)).planned.single.title,
      'dünden',
    );
  });

  group('texts', () {
    test('the ending follows how the time is read', () {
      String at(int h, int m) => l10n.atTime(h * 60 + m, clock12: false);
      expect(at(21, 30), "21:30'da");
      expect(at(21, 0), "21:00'de");
      expect(at(20, 5), "20:05'te");
      expect(at(14, 40), "14:40'ta");
      expect(at(18, 20), "18:20'de");
      expect(at(18, 50), "18:50'de");
      expect(at(9, 0), "09:00'da");
      expect(at(13, 0), "13:00'te");
      expect(at(24, 0), "00:00'da");
      expect(at(16, 10), "16:10'da");
      expect(at(15, 6), "15:06'da");
      expect(at(12, 0), "12:00'de");
    });

    BudgetResult day(List<BudgetItem> items) => computeBudget(
      items: items,
      nowMinute: 19 * 60 + 50,
      dayEndMinute: 21 * 60,
    );
    String? head(BudgetResult r, {bool items = true}) =>
        l10n.budgetHeadline(r, hasItems: items, clock12: false);

    test('the line, what it is made of, and the warning', () {
      final r = day(const [
        BudgetItem(isRoutine: true, isOpen: true, estimateMin: 40),
        BudgetItem(isRoutine: false, isOpen: true, estimateMin: 60),
        BudgetItem(isRoutine: false, isOpen: true),
        BudgetItem(isRoutine: false, isOpen: true),
      ]);
      expect(head(r), "Kalan 1 sa 40 dk · 21:30'da biter");
      expect(l10n.budgetDetail(r), 'Rutin 40 dk · İş 1 sa · 2 işin süresi yok');
      expect(l10n.budgetWarning(r), 'Bugüne 30 dk fazla');
    });

    test('days without a number', () {
      final untimed = day(const [BudgetItem(isRoutine: false, isOpen: true)]);
      expect(head(untimed), '1 işin süresi yok');
      expect(l10n.budgetDetail(untimed), isNull);
      expect(l10n.budgetWarning(untimed), isNull);
      final over = day(const [
        BudgetItem(
          isRoutine: false,
          isOpen: true,
          estimateMin: 5,
          workedMs: 9 * minuteMs,
        ),
      ]);
      expect(head(over), 'Kalan işlerin süresi doldu');
      final done = day(const [
        BudgetItem(isRoutine: false, isOpen: false, estimateMin: 5),
      ]);
      expect(head(done), 'Bugünün işleri bitti');
      expect(head(day(const []), items: false), isNull);
    });
  });
}
