import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';

/// Where a target stands against the straight line to its deadline.
enum PaceStatus { done, ahead, onTrack, behind, overdue }

/// One logged amount of progress on a day.
final class PaceLog {
  const new({required this.date, required this.amount});

  final LogicalDate date;
  final double amount;
}

/// What the pace engine says (ENGINES §6).
final class PaceResult {
  const new({
    required this.done,
    required this.remaining,
    required this.availableDays,
    required this.todayQuota,
    required this.todayDone,
    required this.status,
    required this.deadlineLocked,
    this.minutesPerUnit,
    this.todayEstimateMin,
  });

  final double done;
  final double remaining;

  /// Unlocked days from today to the deadline (a reduced day counts 0.5).
  final double availableDays;

  /// What should be done today; fixed for the day.
  final int todayQuota;
  final double todayDone;
  final PaceStatus status;
  final bool deadlineLocked;

  /// Learned minutes for one unit; `null` below [minLearningSamples].
  final double? minutesPerUnit;

  /// `quota × minutesPerUnit`.
  final int? todayEstimateMin;

  /// Today's quota is reached ("bugünlük tamam").
  bool get quotaMet => todayDone >= todayQuota;
}

/// Samples needed before a time per unit is trusted.
const minLearningSamples = 3;

/// Days from [today] to [deadline] that count (full lock 0, reduced 0.5).
double availableDays(
  LogicalDate today,
  LogicalDate deadline,
  Iterable<LockedRange> locks,
) {
  var total = 0.0;
  var day = today;
  while (!day.isAfter(deadline)) {
    if (isFullyLocked(locks, day)) {
      // a full lock counts nothing
    } else if (partialMinutes(locks, day) != null) {
      total += 0.5;
    } else {
      total += 1;
    }
    day = day.addDays(1);
  }
  return total;
}

/// Minutes per unit from past sessions: total minutes over total amount,
/// or `null` with fewer than [minLearningSamples] sessions.
double? learnMinutesPerUnit(
  Iterable<({double minutes, double amount})> samples,
) {
  var minutes = 0.0;
  var amount = 0.0;
  var count = 0;
  for (final s in samples) {
    if (s.amount <= 0) continue;
    minutes += s.minutes;
    amount += s.amount;
    count++;
  }
  return count < minLearningSamples || amount <= 0 ? null : minutes / amount;
}

/// Works out the pace of a target.
PaceResult computePace({
  required double total,
  required LogicalDate start,
  required LogicalDate deadline,
  required LogicalDate today,
  required Iterable<PaceLog> logs,
  Iterable<LockedRange> locks = const [],
  double tolerance = 0.1,
  double? minutesPerUnit,
}) {
  var done = 0.0;
  var before = 0.0;
  var todayDone = 0.0;
  for (final l in logs) {
    done += l.amount;
    if (l.date.isBefore(today)) before += l.amount;
    if (l.date == today) todayDone += l.amount;
  }
  final remaining = (total - done).clamp(0, double.infinity).toDouble();
  final days = availableDays(today, deadline, locks);
  final left = (total - before).clamp(0, double.infinity).toDouble();
  final quota = left <= 0 ? 0 : (days > 0 ? (left / days).ceil() : left.ceil());

  final span = deadline.daysSince(start);
  final elapsed = today.daysSince(start).clamp(0, span <= 0 ? 0 : span);
  final expected = span <= 0 ? total : total * elapsed / span;
  final PaceStatus status;
  if (remaining <= 0) {
    status = PaceStatus.done;
  } else if (today.isAfter(deadline)) {
    status = PaceStatus.overdue;
  } else if (done - expected > tolerance * total) {
    status = PaceStatus.ahead;
  } else if (expected - done > tolerance * total) {
    status = PaceStatus.behind;
  } else {
    status = PaceStatus.onTrack;
  }
  return PaceResult(
    done: done,
    remaining: remaining,
    availableDays: days,
    todayQuota: quota,
    todayDone: todayDone,
    status: status,
    deadlineLocked: isFullyLocked(locks, deadline),
    minutesPerUnit: minutesPerUnit,
    todayEstimateMin: minutesPerUnit == null
        ? null
        : (quota * minutesPerUnit).round(),
  );
}
