import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';

/// The ranges of the statistics screen (DESIGN §3.11).
enum StatsPeriod { day, week, month, all }

/// A range of days; [start] is `null` for "all time".
final class StatsRange {
  const new({required this.start, required this.end});

  final LogicalDate? start;
  final LogicalDate end;

  bool contains(LogicalDate day) =>
      !day.isAfter(end) && (start == null || !day.isBefore(start!));
}

/// Day = today; week = the last 7 days; month = the last 30; all = no start.
StatsRange statsRange(StatsPeriod period, LogicalDate today) =>
    switch (period) {
      StatsPeriod.day => StatsRange(start: today, end: today),
      StatsPeriod.week => StatsRange(start: today.addDays(-6), end: today),
      StatsPeriod.month => StatsRange(start: today.addDays(-29), end: today),
      StatsPeriod.all => StatsRange(start: null, end: today),
    };

/// A task closed on [doneOn]; [actualMin] is the tracked time (0 = none).
final class StatTask {
  const new({
    required this.doneOn,
    required this.actualMin,
    this.projectId,
    this.estimateMin,
  });

  final LogicalDate doneOn;
  final int actualMin;
  final String? projectId;
  final int? estimateMin;
}

/// A finished stretch of work.
final class StatSession {
  const new({
    required this.date,
    required this.minutes,
    this.projectId,
    this.startHour,
  });

  final LogicalDate date;
  final int minutes;
  final String? projectId;

  /// The local hour (0–23) the session started in.
  final int? startHour;
}

/// General numbers (ROADMAP 3.3.2).
final class Overview {
  const new({
    required this.completed,
    required this.focusMin,
    required this.plannedMin,
    required this.usedMin,
    required this.focusByDay,
  });

  final int completed;
  final int focusMin;

  /// The estimates of what was completed.
  final int plannedMin;

  /// The tracked time of the range.
  final int usedMin;

  /// Focus minutes per day with work, oldest first.
  final List<({LogicalDate date, int minutes})> focusByDay;

  /// Used over planned; `null` without planned time.
  double? get usage => plannedMin == 0 ? null : usedMin / plannedMin;
}

bool _inProject(String? id, String? filter) => filter == null || id == filter;

Overview overview({
  required StatsRange range,
  required Iterable<StatTask> tasks,
  required Iterable<StatSession> sessions,
  String? projectId,
}) {
  var completed = 0;
  var planned = 0;
  for (final t in tasks) {
    if (!range.contains(t.doneOn) || !_inProject(t.projectId, projectId)) {
      continue;
    }
    completed++;
    planned += t.estimateMin ?? 0;
  }
  final byDay = <LogicalDate, int>{};
  var focus = 0;
  for (final s in sessions) {
    if (!range.contains(s.date) || !_inProject(s.projectId, projectId)) {
      continue;
    }
    focus += s.minutes;
    byDay[s.date] = (byDay[s.date] ?? 0) + s.minutes;
  }
  final days = byDay.keys.toList()..sort();
  return Overview(
    completed: completed,
    focusMin: focus,
    plannedMin: planned,
    usedMin: focus,
    focusByDay: [for (final d in days) (date: d, minutes: byDay[d]!)],
  );
}

/// Time per project, the most first (ROADMAP 3.3.3); `null` = no project.
List<({String? projectId, int minutes})> projectTimes({
  required StatsRange range,
  required Iterable<StatSession> sessions,
}) {
  final by = <String?, int>{};
  for (final s in sessions) {
    if (!range.contains(s.date)) continue;
    by[s.projectId] = (by[s.projectId] ?? 0) + s.minutes;
  }
  final out = [for (final e in by.entries) (projectId: e.key, minutes: e.value)]
    ..sort((a, b) {
      final byMin = b.minutes.compareTo(a.minutes);
      return byMin != 0
          ? byMin
          : (a.projectId ?? '').compareTo(b.projectId ?? '');
    });
  return out;
}

/// One day of a pace chart: the straight line and what was done.
final class PacePoint {
  const new({required this.date, required this.expected, required this.actual});

  final LogicalDate date;
  final double expected;
  final double actual;
}

/// Expected against real progress per day from [start] to the earlier of
/// [today] and [deadline] (ROADMAP 3.3.3).
List<PacePoint> paceSeries({
  required double total,
  required LogicalDate start,
  required LogicalDate deadline,
  required LogicalDate today,
  required Iterable<({LogicalDate date, double amount})> logs,
}) {
  final last = today.isBefore(deadline) ? today : deadline;
  final span = deadline.daysSince(start);
  final out = <PacePoint>[];
  var day = start;
  while (!day.isAfter(last)) {
    var done = 0.0;
    for (final l in logs) {
      if (!l.date.isAfter(day)) done += l.amount;
    }
    final elapsed = day.daysSince(start);
    out.add(
      PacePoint(
        date: day,
        expected: span <= 0 ? total : total * elapsed / span,
        actual: done,
      ),
    );
    day = day.addDays(1);
  }
  return out;
}

/// How well estimates match reality (ROADMAP 3.3.4).
final class Accuracy {
  const new({
    required this.count,
    required this.percent,
    required this.estimatedMin,
    required this.actualMin,
  });

  /// Tasks with both an estimate and tracked time.
  final int count;

  /// 100 minus the mean relative error, within 0–100; `null` without data.
  final int? percent;
  final int estimatedMin;
  final int actualMin;

  /// Actual over estimated; above 1 = longer than planned.
  double? get ratio => estimatedMin == 0 ? null : actualMin / estimatedMin;
}

Accuracy estimateAccuracy({
  required StatsRange range,
  required Iterable<StatTask> tasks,
  String? projectId,
}) {
  var count = 0;
  var estimated = 0;
  var actual = 0;
  var error = 0.0;
  for (final t in tasks) {
    final e = t.estimateMin;
    if (!range.contains(t.doneOn) ||
        !_inProject(t.projectId, projectId) ||
        e == null ||
        e <= 0 ||
        t.actualMin <= 0) {
      continue;
    }
    count++;
    estimated += e;
    actual += t.actualMin;
    error += (t.actualMin - e).abs() / e;
  }
  return Accuracy(
    count: count,
    percent: count == 0
        ? null
        : (100 - 100 * error / count).clamp(0, 100).round(),
    estimatedMin: estimated,
    actualMin: actual,
  );
}

/// A routine result on a day.
typedef StatRoutineResult = ({
  String routineId,
  LogicalDate date,
  RoutineOutcome outcome,
});

/// Completion of one routine in the range.
final class RoutineRate {
  const new({required this.routineId, required this.done, required this.total});

  final String routineId;
  final int done;
  final int total;

  double get rate => total == 0 ? 0 : done / total;
}

/// Done over counted days per routine ("not needed" days are left out),
/// the highest rate first (ROADMAP 3.3.5).
List<RoutineRate> routineRates({
  required StatsRange range,
  required Iterable<StatRoutineResult> results,
}) {
  final done = <String, int>{};
  final total = <String, int>{};
  for (final r in results) {
    if (!range.contains(r.date) || r.outcome == RoutineOutcome.notNeeded) {
      continue;
    }
    total[r.routineId] = (total[r.routineId] ?? 0) + 1;
    if (r.outcome == RoutineOutcome.done) {
      done[r.routineId] = (done[r.routineId] ?? 0) + 1;
    }
  }
  final out =
      [
        for (final id in total.keys)
          RoutineRate(routineId: id, done: done[id] ?? 0, total: total[id]!),
      ]..sort((a, b) {
        final byRate = b.rate.compareTo(a.rate);
        return byRate != 0 ? byRate : a.routineId.compareTo(b.routineId);
      });
  return out;
}

/// The best value per day of a series, oldest first (workout progress,
/// ROADMAP 3.3.7).
List<({LogicalDate date, double value})> bestPerDay(
  Iterable<({LogicalDate date, double value})> points,
) {
  final best = <LogicalDate, double>{};
  for (final p in points) {
    final old = best[p.date];
    if (old == null || p.value > old) best[p.date] = p.value;
  }
  final days = best.keys.toList()..sort();
  return [for (final d in days) (date: d, value: best[d]!)];
}

/// Focus minutes by weekday (0 = Monday) and starting hour (ROADMAP 3.4.1).
List<List<int>> hourHeat({
  required StatsRange range,
  required Iterable<StatSession> sessions,
}) {
  final grid = [for (var d = 0; d < 7; d++) List<int>.filled(24, 0)];
  for (final s in sessions) {
    final h = s.startHour;
    if (h == null || h < 0 || h > 23 || !range.contains(s.date)) continue;
    grid[s.date.weekday - 1][h] += s.minutes;
  }
  return grid;
}

/// This week (the last 7 days) next to the 7 days before it (ROADMAP 3.4.2).
({Overview current, Overview previous}) weekCompare({
  required LogicalDate today,
  required Iterable<StatTask> tasks,
  required Iterable<StatSession> sessions,
  String? projectId,
}) {
  Overview of(LogicalDate end) => overview(
    range: StatsRange(start: end.addDays(-6), end: end),
    tasks: tasks,
    sessions: sessions,
    projectId: projectId,
  );
  return (current: of(today), previous: of(today.addDays(-7)));
}

/// A task that was put off.
typedef Postponed = ({String id, String title, int count});

/// The most postponed tasks, the most first, at most [limit] (ROADMAP 3.4.3).
List<Postponed> topPostponed(Iterable<Postponed> items, {int limit = 5}) {
  final list =
      [
        for (final i in items)
          if (i.count > 0) i,
      ]..sort((a, b) {
        final byCount = b.count.compareTo(a.count);
        return byCount != 0 ? byCount : a.title.compareTo(b.title);
      });
  return list.take(limit).toList();
}

/// The mean gap in days between the days something was done: "once in 3
/// days" (ROADMAP 3.4.4); `null` with fewer than two different days.
double? averageIntervalDays(Iterable<LogicalDate> doneOn) {
  final days = doneOn.toSet().toList()..sort();
  if (days.length < 2) return null;
  return days.last.daysSince(days.first) / (days.length - 1);
}

/// The CSV rows of the statistics: one per day with work or completions
/// (ROADMAP 3.4.5); header: date, completed, focus_min.
List<List<Object?>> statsCsvRows({
  required StatsRange range,
  required Iterable<StatTask> tasks,
  required Iterable<StatSession> sessions,
  String? projectId,
}) {
  final done = <LogicalDate, int>{};
  final focus = <LogicalDate, int>{};
  for (final t in tasks) {
    if (range.contains(t.doneOn) && _inProject(t.projectId, projectId)) {
      done[t.doneOn] = (done[t.doneOn] ?? 0) + 1;
    }
  }
  for (final s in sessions) {
    if (range.contains(s.date) && _inProject(s.projectId, projectId)) {
      focus[s.date] = (focus[s.date] ?? 0) + s.minutes;
    }
  }
  final days = {...done.keys, ...focus.keys}.toList()..sort();
  return [
    for (final d in days) [d.toIso(), done[d] ?? 0, focus[d] ?? 0],
  ];
}
