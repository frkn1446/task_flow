import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';

/// Where a routine stands today, for the routines list (ROADMAP 1.5.4).
enum RoutineStatus {
  /// Switched off.
  inactive,

  /// A pause covers today.
  paused,

  /// Due today (or carried over) and not closed yet.
  due,

  /// Carried over from an earlier day, not closed yet.
  carried,
  done,
  notNeeded,
  skipped,
  missed,

  /// Not due today.
  later,
}

/// The sections of the list: the parts of the day, routines without a time
/// of day, and the switched-off ones.
enum RoutineSection { morning, noon, evening, night, anytime, inactive }

/// One routine as the list shows it.
final class RoutineEntry {
  const new({
    required this.routine,
    required this.status,
    required this.section,
    this.minutes,
    this.carriedFrom,
    this.next,
  });

  final Routine routine;
  final RoutineStatus status;
  final RoutineSection section;

  /// How long it takes: the estimate, or the sum of the step lengths.
  final int? minutes;

  /// The day a carried-over routine was left open on.
  final LogicalDate? carriedFrom;

  /// The next day it is scheduled (after today); `null` when none.
  final LogicalDate? next;

  /// Open today: it still wants to be done.
  bool get isOpenToday =>
      status == RoutineStatus.due || status == RoutineStatus.carried;
}

/// The section a time of day belongs to: before 12:00 morning, to 17:00
/// noon, to 21:00 evening, else night (05:00 starts the morning).
RoutineSection sectionOfClock(int minutes) {
  if (minutes < 5 * 60) return RoutineSection.night;
  if (minutes < 12 * 60) return RoutineSection.morning;
  if (minutes < 17 * 60) return RoutineSection.noon;
  if (minutes < 21 * 60) return RoutineSection.evening;
  return RoutineSection.night;
}

/// The list section of [routine].
RoutineSection sectionOf(Routine routine) {
  if (!routine.active) return RoutineSection.inactive;
  return switch (routine.timeMode) {
    TimeMode.none => RoutineSection.anytime,
    TimeMode.dayPart => switch (routine.dayPart) {
      DayPart.morning => RoutineSection.morning,
      DayPart.noon => RoutineSection.noon,
      DayPart.evening => RoutineSection.evening,
      DayPart.night => RoutineSection.night,
      null => RoutineSection.anytime,
    },
    TimeMode.exact =>
      routine.exactTime == null
          ? RoutineSection.anytime
          : sectionOfClock(routine.exactTime!),
  };
}

/// Minutes a routine takes on [weekday] (1 = Monday): its own estimate, else
/// the whole minutes (rounded up) of the steps that apply that day. `null`
/// when nothing is known; no length is made up (DNT-34).
int? routineMinutes(
  Routine routine,
  List<RoutineStep> steps, {
  required int weekday,
}) {
  if (routine.estimateMin != null || !routine.kind.hasSteps) {
    return routine.estimateMin;
  }
  final seconds = steps
      .where((s) => s.appliesOn(weekday))
      .fold<int>(0, (sum, s) => sum + (s.durationSec ?? 0));
  return seconds == 0 ? null : (seconds / 60).ceil();
}

/// Builds the list entry of [routine] for [today].
///
/// [logs] are its explicit results by day (a window around today is enough),
/// [pauses] the stretches that apply to it, [lockedDays] the locked days.
RoutineEntry buildEntry(
  Routine routine, {
  required LogicalDate today,
  List<RoutineStep> steps = const [],
  Map<LogicalDate, RoutineOutcome> logs = const {},
  List<PauseSpan> pauses = const [],
  Set<LogicalDate> lockedDays = const {},
}) {
  final minutes = routineMinutes(routine, steps, weekday: today.weekday);
  RoutineEntry entry(RoutineStatus status, {LogicalDate? carriedFrom}) =>
      RoutineEntry(
        routine: routine,
        status: status,
        section: sectionOf(routine),
        minutes: minutes,
        carriedFrom: carriedFrom,
        next: nextOccurrences(
          routine.rule,
          today.addDays(1),
          1,
          startDate: routine.startDate,
          endDate: routine.endDate,
        ).firstOrNull,
      );

  if (!routine.active) return entry(RoutineStatus.inactive);
  if (pauses.any((p) => p.contains(today))) return entry(RoutineStatus.paused);
  final outcome = logs[today];
  if (outcome != null) {
    return entry(switch (outcome) {
      RoutineOutcome.done => RoutineStatus.done,
      RoutineOutcome.notNeeded => RoutineStatus.notNeeded,
      RoutineOutcome.skipped => RoutineStatus.skipped,
      RoutineOutcome.missed => RoutineStatus.missed,
    });
  }
  final due = isDue(
    routine.schedule,
    today,
    logs: logs,
    pauses: pauses,
    lockedDays: lockedDays,
  );
  return switch (due.state) {
    DueState.due => entry(RoutineStatus.due),
    DueState.carried => entry(
      RoutineStatus.carried,
      carriedFrom: due.carriedFrom,
    ),
    DueState.notDue => entry(RoutineStatus.later),
  };
}

/// Sorts entries for display: by section, then exact times first (by time),
/// then the user's order.
List<RoutineEntry> sortedEntries(Iterable<RoutineEntry> entries) {
  int clock(RoutineEntry e) =>
      e.routine.timeMode == TimeMode.exact && e.routine.exactTime != null
      ? e.routine.exactTime!
      : 24 * 60;
  return entries.toList()..sort((a, b) {
    final bySection = a.section.index.compareTo(b.section.index);
    if (bySection != 0) return bySection;
    final byClock = clock(a).compareTo(clock(b));
    if (byClock != 0) return byClock;
    final byKey = a.routine.sortKey.compareTo(b.routine.sortKey);
    return byKey != 0 ? byKey : a.routine.id.compareTo(b.routine.id);
  });
}

/// The entries grouped by section, empty sections left out, in section
/// order.
Map<RoutineSection, List<RoutineEntry>> groupBySection(
  Iterable<RoutineEntry> entries,
) {
  final groups = <RoutineSection, List<RoutineEntry>>{};
  for (final entry in sortedEntries(entries)) {
    groups.putIfAbsent(entry.section, () => []).add(entry);
  }
  return groups;
}
