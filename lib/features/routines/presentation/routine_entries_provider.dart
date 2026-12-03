import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/streak/streak.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/routines/domain/routine_log.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';

part 'routine_entries_provider.g.dart';

/// How many days of results the lists look at: enough for weekly counts,
/// carry over and the streaks (ENGINES §7).
const routineLogWindowDays = 400;

/// Every live routine result of the last [routineLogWindowDays] days.
@riverpod
Stream<List<RoutineLog>> routineLogs(Ref ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(routineLogRepositoryProvider)
      .watchRange(today.addDays(-routineLogWindowDays), today);
}

/// The results grouped by routine, then by day.
@riverpod
Map<String, Map<LogicalDate, RoutineOutcome>> routineOutcomes(Ref ref) {
  final logs = ref.watch(routineLogsProvider).value ?? const [];
  final byRoutine = <String, Map<LogicalDate, RoutineOutcome>>{};
  for (final log in logs) {
    byRoutine.putIfAbsent(log.routineId, () => {})[log.date] = log.outcome;
  }
  return byRoutine;
}

/// Every routine as the list shows it today, sorted (ROADMAP 1.5.4).
@riverpod
List<RoutineEntry> routineEntries(Ref ref) {
  final routines = ref.watch(routinesProvider).value ?? const [];
  final steps = ref.watch(allRoutineStepsProvider).value ?? const {};
  final outcomes = ref.watch(routineOutcomesProvider);
  final pauses = ref.watch(routinePausesProvider).value ?? const [];
  final today = ref.watch(todayProvider);
  final locked = ref.watch(lockedDaySetProvider);
  return sortedEntries([
    for (final routine in routines)
      buildEntry(
        routine,
        today: today,
        steps: steps[routine.id] ?? const [],
        logs: outcomes[routine.id] ?? const {},
        lockedDays: locked,
        pauses: [
          for (final pause in pauses)
            if (pause.isForAll || pause.routineId == routine.id) pause.span,
        ],
      ),
  ]);
}

/// Today's open routines that count as "done" in progress (used by the
/// header of the list).
@riverpod
({int done, int total}) routineProgress(Ref ref) {
  final entries = ref.watch(routineEntriesProvider);
  var done = 0;
  var total = 0;
  for (final e in entries) {
    switch (e.status) {
      case RoutineStatus.done || RoutineStatus.notNeeded:
        done++;
        total++;
      case RoutineStatus.due || RoutineStatus.carried:
        total++;
      case _:
        break;
    }
  }
  return (done: done, total: total);
}

/// The streak of one routine today (ROADMAP 1.5.8); `null` for an unknown
/// routine.
@riverpod
StreakResult? routineStreak(Ref ref, String routineId) {
  final routine = ref
      .watch(routinesProvider)
      .value
      ?.where((r) => r.id == routineId)
      .firstOrNull;
  if (routine == null) return null;
  final pauses = ref.watch(routinePausesProvider).value ?? const [];
  return computeStreak(
    routine.schedule,
    today: ref.watch(todayProvider),
    logs: ref.watch(routineOutcomesProvider)[routineId] ?? const {},
    lockedDays: ref.watch(lockedDaySetProvider),
    pauses: [
      for (final p in pauses)
        if (p.isForAll || p.routineId == routineId) p.span,
    ],
    allowedMisses: ref.watch(settingProvider(AppSettings.allowedMisses)),
  );
}
