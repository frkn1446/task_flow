import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/minute_provider.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/budget/budget.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

part 'budget_providers.g.dart';

/// One line of the day's time page.
final class BudgetLine {
  const new({required this.id, required this.title, required this.item});

  /// `r:` or `t:` and the id of the routine or task.
  final String id;
  final String title;
  final BudgetItem item;
}

/// The day's time with the items behind it (ENGINES §5).
final class DayBudget {
  const new({
    required this.result,
    required this.lines,
    this.override,
    this.limit,
    this.runningId,
    this.atMs = 0,
  });

  final BudgetResult result;
  final List<BudgetLine> lines;

  /// The one-time "today only N minutes", if set.
  final int? override;

  /// The limit of the day that counted (own limit or a lock), if any.
  final int? limit;

  /// The line the running timer works on, if any.
  final String? runningId;

  /// The instant the worked times were read (UTC epoch ms).
  final int atMs;
}

/// The time already worked, by task over all days and by routine today; the
/// running timer counts up to now.
@riverpod
({Map<String, int> tasks, Map<String, int> routines, int todayMs, int atMs})
workedTime(Ref ref) {
  ref.watch(minuteTickProvider);
  final now = ref.watch(clockProvider).now().toUtc().millisecondsSinceEpoch;
  final tasks = {...?ref.watch(finishedTaskWorkProvider).value};
  for (final r
      in ref.watch(openTimersProvider).value ?? const <TimerRecord>[]) {
    if (r.targetType == TimerTargetType.task && r.targetId != null) {
      tasks.update(
        r.targetId!,
        (v) => v + elapsedMs(r.session, now),
        ifAbsent: () => elapsedMs(r.session, now),
      );
    }
  }
  // Sessions of older versions ran on a single step (DNT-34 B5).
  final routineOfStep = {
    for (final steps
        in (ref.watch(allRoutineStepsProvider).value ?? const {}).values)
      for (final s in steps) s.id: s.routineId,
  };
  final routines = <String, int>{};
  var total = 0;
  final records =
      ref.watch(daySessionsProvider(ref.watch(todayProvider))).value ??
      const <TimerRecord>[];
  for (final r in records) {
    final ms = elapsedMs(r.session, now);
    total += ms;
    final routine = switch (r.targetType) {
      TimerTargetType.routine => r.targetId,
      TimerTargetType.routineStep => routineOfStep[r.targetId],
      _ => null,
    };
    if (routine != null) {
      routines.update(routine, (v) => v + ms, ifAbsent: () => ms);
    }
  }
  return (tasks: tasks, routines: routines, todayMs: total, atMs: now);
}

/// The time of today for a device class. Bugün, the plan, the notifications
/// and the widgets all take their numbers from here (DNT-34 C6).
@riverpod
DayBudget dayBudget(Ref ref, int deviceBit) {
  ref.watch(minuteTickProvider);
  final today = ref.watch(todayProvider);
  final view = ref.watch(todayDataProvider(deviceBit));
  final entries = {
    for (final e in ref.watch(routineEntriesProvider)) e.routine.id: e,
  };
  final worked = ref.watch(workedTimeProvider);

  final lines = <BudgetLine>[];
  void routine(String? id, {required bool open}) {
    final e = entries[id];
    if (e == null) return;
    lines.add(
      BudgetLine(
        id: 'r:$id',
        title: e.routine.title,
        item: BudgetItem(
          isRoutine: true,
          isOpen: open,
          estimateMin: e.minutes,
          workedMs: worked.routines[id] ?? 0,
        ),
      ),
    );
  }

  void task(String? id, {required bool open}) {
    final t = view.tasks[id];
    if (t == null) return;
    lines.add(
      BudgetLine(
        id: 't:$id',
        title: t.title,
        item: BudgetItem(
          isRoutine: false,
          isOpen: open,
          estimateMin: t.estimateMin,
          workedMs: worked.tasks[id] ?? 0,
        ),
      ),
    );
  }

  for (final i in view.view.routines) {
    routine(i.routineId, open: true);
  }
  for (final id in view.view.tasks) {
    task(id, open: true);
  }
  for (final c in view.view.completed) {
    routine(c.routineId, open: false);
    task(c.taskId, open: false);
  }

  final override = ref
      .watch(dayPlanProvider(today))
      .value
      ?.availableMinOverride;
  final ranges = ref.watch(lockedRangesProvider);
  final dayStart = ref.watch(settingProvider(AppSettings.dayStart));
  final limit = dayLimit(
    override: override,
    partialLock: partialMinutes(ranges, today),
    fullyLocked: isFullyLocked(ranges, today),
  );
  final running = (ref.watch(openTimersProvider).value ?? const <TimerRecord>[])
      .where((r) => r.isRunning)
      .firstOrNull;
  return DayBudget(
    lines: lines,
    override: override,
    limit: limit,
    runningId: switch (running?.targetType) {
      TimerTargetType.task => 't:${running!.targetId}',
      TimerTargetType.routine => 'r:${running!.targetId}',
      _ => null,
    },
    atMs: worked.atMs,
    result: computeBudget(
      items: [for (final l in lines) l.item],
      usedMs: worked.todayMs,
      limitMinutes: limit,
      nowMinute: minuteOfLogicalDay(
        ref.watch(clockProvider).now(),
        dayStartMinutes: dayStart,
      ),
      dayEndMinute: dayEndMinuteOf(
        ref.watch(settingProvider(AppSettings.wakeEnd)),
        dayStartMinutes: dayStart,
      ),
    ),
  );
}
