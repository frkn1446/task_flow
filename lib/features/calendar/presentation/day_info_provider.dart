import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/budget/budget.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/calendar/domain/day_info.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';

part 'day_info_provider.g.dart';

/// What the calendar shows about [day] (ROADMAP 2.4.1–2.4.3).
@riverpod
DayInfo dayInfo(Ref ref, LogicalDate day) {
  final projects = ref.watch(projectsProvider).value ?? const [];
  final tasks = ref.watch(allTasksProvider).value ?? const [];
  final entries = ref.watch(routineEntriesProvider);
  final ranges = ref.watch(lockedRangesProvider);
  final reminders = ref.watch(remindersProvider).value ?? const [];
  final defaultMin = ref.watch(settingProvider(AppSettings.defaultDuration));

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
      if (t.isOpen && t.plannedDate == day) t,
  ];
  var plannedMin = 0;
  for (final t in planned) {
    plannedMin += t.estimateMin ?? defaultMin;
  }
  for (final r in routines) {
    plannedMin += r.minutes ?? defaultMin;
  }
  final wakeOn = ref.watch(settingProvider(AppSettings.wakeMode));
  final available = availableMinutes(
    weekdaySetting: ref.watch(
      settingProvider(AppSettings.availableFor(day.weekday)),
    ),
    override: ref.watch(dayPlanProvider(day)).value?.availableMinOverride,
    partialLock: partial,
    fullyLocked: full,
    wake: wakeOn
        ? WakeWindow(
            startMinute: ref.watch(settingProvider(AppSettings.wakeStart)),
            endMinute: ref.watch(settingProvider(AppSettings.wakeEnd)),
          )
        : null,
  );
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
        if (r.date == day) r,
    ],
    lock: full
        ? DayLock.full
        : partial != null
        ? DayLock.partial
        : DayLock.none,
    plannedMin: plannedMin,
    availableMin: available,
  );
}
