import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/engines/weekly/weekly.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

part 'weekly_providers.g.dart';

/// The week under review.
@riverpod
ReviewWeek reviewWeek(Ref ref) => reviewedWeek(ref.watch(todayProvider));

/// The numbers of the reviewed week (ROADMAP 2.7.1).
@riverpod
WeekSummary weekSummary(Ref ref) {
  final week = ref.watch(reviewWeekProvider);
  final tasks = ref.watch(allTasksProvider).value ?? const [];
  final logs = ref.watch(routineLogsProvider).value ?? const [];
  final focus = <LogicalDate, int>{};
  final nowMs = ref.watch(clockProvider).now().toUtc().millisecondsSinceEpoch;
  for (final day in week.days) {
    final records = ref.watch(daySessionsProvider(day)).value ?? const [];
    var minutes = 0;
    for (final r in records) {
      minutes += (elapsedMs(r.session, nowMs) / minuteMs).round();
    }
    focus[day] = minutes;
  }
  return summarizeWeek(
    week: week,
    completedOn: [
      for (final t in tasks)
        if (t.isDone && t.doneAt != null)
          LogicalDate.fromDateTime(t.doneAt!.toLocal()),
    ],
    focusByDay: focus,
    routines: [for (final l in logs) (date: l.date, outcome: l.outcome)],
  );
}
