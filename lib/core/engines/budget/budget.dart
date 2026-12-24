/// How much of today is left to do, and when that ends (ENGINES §5,
/// DNT-34 C). Everything the app says about the time of a day comes from
/// here: Bugün, the plan, the notifications and the widgets.
library;

/// One minute in milliseconds.
const _minuteMs = 60000;

/// Minutes of a calendar day.
const int _dayMinutes = 24 * 60;

/// One item of the day's plan: a routine, a check item or a planned task.
final class BudgetItem {
  const new({
    required this.isRoutine,
    required this.isOpen,
    this.estimateMin,
    this.workedMs = 0,
  });

  /// `null` when nobody said how long it takes; no length is made up.
  final int? estimateMin;

  /// Time already worked on it: of all days for a task, of the day itself
  /// for a routine; a running timer included.
  final int workedMs;

  /// A routine or check item, else a job.
  final bool isRoutine;

  /// Not done, skipped or otherwise closed yet.
  final bool isOpen;

  /// What is left of it in whole minutes (a started minute counts): 0 when
  /// closed or worked longer than estimated, `null` when open without an
  /// estimate.
  int? get remainingMin {
    if (!isOpen) return 0;
    final estimate = estimateMin;
    if (estimate == null) return null;
    final left = estimate * _minuteMs - (workedMs < 0 ? 0 : workedMs);
    return left <= 0 ? 0 : (left + _minuteMs - 1) ~/ _minuteMs;
  }
}

/// The time of one day. Minutes of the day are counted from the midnight
/// before it, so 25:10 is ten past one of the night that still belongs to
/// it.
final class BudgetResult {
  const new({
    required this.routines,
    required this.jobs,
    required this.untimed,
    required this.open,
    required this.used,
    required this.remainingTime,
    required this.nowMinute,
    required this.dayEndMinute,
  });

  /// What is left of the routines and check items.
  final int routines;

  /// What is left of the planned tasks.
  final int jobs;

  /// How many open items have no estimate.
  final int untimed;

  /// How many items are open.
  final int open;

  /// Minutes really worked today.
  final int used;

  /// Minutes the day still has: until the day ends, and no more than what
  /// a limit for the day leaves.
  final int remainingTime;
  final int nowMinute;
  final int dayEndMinute;

  /// What is left to do in all.
  int get remainingWork => routines + jobs;

  /// The minute of the day everything is done, without breaks.
  int get finishMinute => nowMinute + remainingWork;

  /// "Bugüne N dk fazla": work that no longer fits; 0 when all fits.
  int get excess =>
      remainingWork > remainingTime ? remainingWork - remainingTime : 0;

  bool get mayNotFinish => excess > 0;
}

/// The end-of-day setting as a minute of the logical day: an hour at or
/// before the start of the day (01:00 with a day that starts at 04:00)
/// belongs to the night after it.
int dayEndMinuteOf(int endSetting, {required int dayStartMinutes}) =>
    endSetting <= dayStartMinutes ? endSetting + _dayMinutes : endSetting;

/// The limit of a day in minutes, or `null`: a fully locked day has none to
/// give, the day's own limit wins over that of a partial lock.
int? dayLimit({int? override, int? partialLock, bool fullyLocked = false}) {
  if (fullyLocked) return 0;
  final value = override ?? partialLock;
  return value == null || value >= 0 ? value : 0;
}

/// Works out the day. [usedMs] is the time worked today on anything; it
/// comes off [limitMinutes], the limit of the day (see [dayLimit]).
BudgetResult computeBudget({
  required Iterable<BudgetItem> items,
  required int nowMinute,
  required int dayEndMinute,
  int usedMs = 0,
  int? limitMinutes,
}) {
  var routines = 0;
  var jobs = 0;
  var untimed = 0;
  var open = 0;
  for (final item in items) {
    if (item.isOpen) open++;
    final left = item.remainingMin;
    if (left == null) {
      untimed++;
    } else if (item.isRoutine) {
      routines += left;
    } else {
      jobs += left;
    }
  }
  final used = usedMs < 0 ? 0 : usedMs ~/ _minuteMs;
  var time = dayEndMinute - nowMinute;
  if (limitMinutes != null && limitMinutes - used < time) {
    time = limitMinutes - used;
  }
  return BudgetResult(
    routines: routines,
    jobs: jobs,
    untimed: untimed,
    open: open,
    used: used,
    remainingTime: time < 0 ? 0 : time,
    nowMinute: nowMinute,
    dayEndMinute: dayEndMinute,
  );
}

/// The first minute of the day at which the work of [day] no longer fits
/// when nothing changes but the clock, or `null` when that never happens:
/// the status widget turns red then, also with the app closed.
///
/// While a timer runs ([running]), the item it runs on gets shorter as fast
/// as the clock moves, so nothing slides until its [runningLeft] minutes are
/// used up; a limit of the day ([limitMinutes]) keeps melting all the while.
int? tightFromMinute(
  BudgetResult day, {
  int? limitMinutes,
  bool running = false,
  int runningLeft = 0,
}) {
  if (day.mayNotFinish) return day.nowMinute;
  final rest = day.remainingWork - (running ? runningLeft : 0);
  if (rest <= 0) return null;
  final byDay = day.dayEndMinute - rest + 1;
  if (!running || limitMinutes == null) return byDay;
  final byLimit = day.nowMinute + limitMinutes - day.used - rest + 1;
  return byLimit < byDay ? byLimit : byDay;
}
