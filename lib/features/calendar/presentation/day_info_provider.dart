import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/budget/budget.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/platform/device_bit_provider.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/calendar/domain/day_info.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/today/presentation/budget_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

part 'day_info_provider.g.dart';

/// What the calendar shows about [day] (ROADMAP 2.4.1–2.4.3).
@riverpod
DayInfo dayInfo(Ref ref, LogicalDate day) {
  final projects = ref.watch(projectsProvider).value ?? const [];
  final tasks = ref.watch(allTasksProvider).value ?? const [];
  final entries = ref.watch(routineEntriesProvider);
  final steps = ref.watch(allRoutineStepsProvider).value ?? const {};
  final today = ref.watch(todayProvider);
  final ranges = ref.watch(lockedRangesProvider);
  final reminders = ref.watch(remindersProvider).value ?? const [];

  final full = isFullyLocked(ranges, day);
  final partial = partialMinutes(ranges, day);
  final routines = [
    for (final e in entries)
      if (e.routine.active &&
          isScheduled(
            e.routine.schedule.rule,
            e.routine.schedule.startDate,
            e.routine.schedule.endDate,
            day,
          ) &&
          (!full || e.routine.schedule.continueOnLocked))
        e,
  ];
  final planned = [
    for (final t in tasks)
      if (t.isOpen &&
          (t.plannedDate == day ||
              // What was left over is part of today.
              (day == today && (t.plannedDate?.isBefore(day) ?? false))))
        t,
  ];
  final minutes = {
    for (final e in routines)
      e.routine.id: routineMinutes(
        e.routine,
        steps[e.routine.id] ?? const [],
        weekday: day.weekday,
      ),
  };
  return DayInfo(
    date: day,
    projectDeadlines: [
      for (final p in projects)
        if (p.status == ProjectStatus.active && p.deadline == day) p,
    ],
    taskDeadlines: [
      for (final t in tasks)
        if (t.isOpen && t.deadline == day) t,
    ],
    planned: planned,
    routines: routines,
    reminders: [
      for (final r in reminders)
        // The hour of a task is on the line of the task itself.
        if (r.date == day && r.taskId == null) r,
    ],
    lock: full
        ? DayLock.full
        : partial != null
        ? DayLock.partial
        : DayLock.none,
    minutes: minutes,
    budget: day == today
        ? ref.watch(dayBudgetProvider(ref.watch(deviceBitProvider))).result
        : _otherDay(ref, day, planned, minutes.values, full, partial),
  );
}

/// The time of a day that is not today: nothing of its routines is done,
/// and it is looked at from its start.
BudgetResult _otherDay(
  Ref ref,
  LogicalDate day,
  List<Task> planned,
  Iterable<int?> routineMinutes,
  bool full,
  int? partial,
) {
  final worked = ref.watch(workedTimeProvider).tasks;
  final dayStart = ref.watch(settingProvider(AppSettings.dayStart));
  return computeBudget(
    items: [
      for (final m in routineMinutes)
        BudgetItem(isRoutine: true, isOpen: true, estimateMin: m),
      for (final t in planned)
        BudgetItem(
          isRoutine: false,
          isOpen: true,
          estimateMin: t.estimateMin,
          workedMs: worked[t.id] ?? 0,
        ),
    ],
    limitMinutes: dayLimit(
      override: ref.watch(dayPlanProvider(day)).value?.availableMinOverride,
      partialLock: partial,
      fullyLocked: full,
    ),
    nowMinute: dayStart,
    dayEndMinute: dayEndMinuteOf(
      ref.watch(settingProvider(AppSettings.wakeEnd)),
      dayStartMinutes: dayStart,
    ),
  );
}
