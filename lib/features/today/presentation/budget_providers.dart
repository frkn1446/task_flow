import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/budget/budget.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

part 'budget_providers.g.dart';

/// One line of the budget detail page.
final class BudgetLine {
  const new({
    required this.title,
    required this.minutes,
    required this.isRoutine,
    required this.isOpen,
  });

  final String title;
  final int minutes;
  final bool isRoutine;
  final bool isOpen;
}

/// The day's budget with the items behind it (ENGINES §5, ROADMAP 2.1.4).
final class DayBudget {
  const new({required this.result, required this.lines, this.override});

  final BudgetResult result;
  final List<BudgetLine> lines;

  /// The one-time "today only N minutes", if set.
  final int? override;
}

/// The budget of today for a device class.
@riverpod
DayBudget dayBudget(Ref ref, int deviceBit) {
  final today = ref.watch(todayProvider);
  final data = ref.watch(todayDataProvider(deviceBit));
  final entries = {
    for (final e in ref.watch(routineEntriesProvider)) e.routine.id: e,
  };
  final defaultMin = ref.watch(settingProvider(AppSettings.defaultDuration));
  final plan = ref.watch(dayPlanProvider(today)).value;
  final records =
      ref.watch(daySessionsProvider(today)).value ?? const <TimerRecord>[];
  final now = ref.watch(clockProvider).now();
  final nowMs = now.toUtc().millisecondsSinceEpoch;

  final lines = <BudgetLine>[];
  void routine(String id, {required bool open}) {
    final e = entries[id];
    if (e == null) return;
    lines.add(
      BudgetLine(
        title: e.routine.title,
        minutes: e.minutes ?? defaultMin,
        isRoutine: true,
        isOpen: open,
      ),
    );
  }

  void task(String id, {required bool open, int? paceMin}) {
    final t = data.tasks[id];
    if (t == null) return;
    lines.add(
      BudgetLine(
        title: t.title,
        minutes: t.estimateMin ?? paceMin ?? defaultMin,
        isRoutine: false,
        isOpen: open,
      ),
    );
  }

  for (final g in data.view.routines) {
    for (final i in g.items) {
      routine(i.routineId, open: true);
    }
  }
  for (final i in data.view.checks) {
    routine(i.routineId, open: true);
  }
  for (final b in data.view.projects) {
    // A project with a learned pace: today's quota time stands in for the
    // estimate of its first task without one (ENGINES §5/§6, ROADMAP 2.3.5).
    final project = data.projects[b.projectId];
    final pace = project == null
        ? null
        : ref.watch(projectPaceProvider(project));
    var paceMin = pace != null && !pace.quotaMet ? pace.todayEstimateMin : null;
    for (final id in b.taskIds) {
      final hasOwn = data.tasks[id]?.estimateMin != null;
      task(id, open: true, paceMin: hasOwn ? null : paceMin);
      if (!hasOwn) paceMin = null;
    }
  }
  for (final id in data.view.inbox) {
    task(id, open: true);
  }
  final closedIds = <String>{};
  for (final c in data.view.completed) {
    if (c.taskId != null) {
      task(c.taskId!, open: false);
      closedIds.add(c.taskId!);
    } else if (c.routineId != null &&
        (c.outcome == RoutineOutcome.done ||
            c.outcome == RoutineOutcome.notNeeded)) {
      routine(c.routineId!, open: false);
      closedIds.add(c.routineId!);
    }
  }

  // U: real session time, plus the estimate of what was closed without one.
  var used = 0;
  final timed = <String>{};
  for (final r in records) {
    used += (elapsedMs(r.session, nowMs) / minuteMs).round();
    if (r.targetId != null) timed.add(r.targetId!);
  }
  for (final c in data.view.completed) {
    final id = c.taskId ?? c.routineId;
    if (id == null || timed.contains(id) || !closedIds.contains(id)) continue;
    final minutes = c.taskId != null
        ? (data.tasks[id]?.estimateMin ?? defaultMin)
        : (entries[id]?.minutes ?? defaultMin);
    used += minutes;
  }

  final ranges = ref.watch(lockedRangesProvider);
  final wakeOn = ref.watch(settingProvider(AppSettings.wakeMode));
  final wake = wakeOn
      ? WakeWindow(
          startMinute: ref.watch(settingProvider(AppSettings.wakeStart)),
          endMinute: ref.watch(settingProvider(AppSettings.wakeEnd)),
        )
      : null;
  final available = availableMinutes(
    weekdaySetting: ref.watch(
      settingProvider(AppSettings.availableFor(today.weekday)),
    ),
    override: plan?.availableMinOverride,
    partialLock: partialMinutes(ranges, today),
    fullyLocked: isFullyLocked(ranges, today),
    wake: wake,
  );
  final result = computeBudget(
    available: available,
    items: [
      for (final l in lines)
        BudgetItem(
          minutes: l.minutes,
          isRoutine: l.isRoutine,
          isOpen: l.isOpen,
        ),
    ],
    defaultMinutes: defaultMin,
    usedMinutes: used,
    wake: wake,
    // After midnight the waking window of the day is behind, not ahead.
    nowMinute: minuteOfLogicalDay(
      now,
      dayStartMinutes: ref.watch(settingProvider(AppSettings.dayStart)),
    ),
  );
  return DayBudget(
    result: result,
    lines: lines,
    override: plan?.availableMinOverride,
  );
}
