import 'package:task_flow/core/clock/logical_date.dart';

/// How far back a day may still be locked (DECISIONS X4).
const maxLockLookbackDays = 7;

/// The longest range expanded into single days.
const maxLockRangeDays = 366;

/// A locked range as the engines see it.
final class LockedRange {
  const new({
    required this.start,
    required this.end,
    required this.full,
    this.availableMin,
  });

  final LogicalDate start;
  final LogicalDate end;

  /// A whole day off (routines stop); else a reduced day.
  final bool full;

  /// Reduced days: the minutes available.
  final int? availableMin;

  bool covers(LogicalDate day) => !day.isBefore(start) && !day.isAfter(end);
}

/// The days routines stop on: every day of every full range.
Set<LogicalDate> fullyLockedDays(Iterable<LockedRange> ranges) {
  final days = <LogicalDate>{};
  for (final r in ranges) {
    if (!r.full) continue;
    var day = r.start;
    for (var i = 0; i < maxLockRangeDays && !day.isAfter(r.end); i++) {
      days.add(day);
      day = day.addDays(1);
    }
  }
  return days;
}

/// Whether [day] is a full locked day.
bool isFullyLocked(Iterable<LockedRange> ranges, LogicalDate day) =>
    ranges.any((r) => r.full && r.covers(day));

/// The available minutes a reduced day allows (the smallest when several
/// ranges overlap), or `null` when no reduced range covers it.
int? partialMinutes(Iterable<LockedRange> ranges, LogicalDate day) {
  int? best;
  for (final r in ranges) {
    final minutes = r.availableMin;
    if (r.full || minutes == null || !r.covers(day)) continue;
    if (best == null || minutes < best) best = minutes;
  }
  return best;
}

/// A range may start at most [maxLockLookbackDays] before [today] and must
/// not end before it starts.
bool isValidLockRange(LogicalDate start, LogicalDate end, LogicalDate today) =>
    !end.isBefore(start) &&
    !start.isBefore(today.addDays(-maxLockLookbackDays));

/// A project deadline that falls on a full locked day (ROADMAP 2.2.4).
bool deadlineIsLocked(Iterable<LockedRange> ranges, LogicalDate? deadline) =>
    deadline != null && isFullyLocked(ranges, deadline);
