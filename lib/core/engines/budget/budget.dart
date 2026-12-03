// Value objects with final fields; see the other engines.

/// One thing planned for the day, as the budget sees it (ENGINES §5).
final class BudgetItem {
  const new({
    required this.minutes,
    required this.isRoutine,
    required this.isOpen,
  });

  /// The estimate; `null` takes the default duration.
  final int? minutes;

  /// A routine or check item (shown as R), else a job (J).
  final bool isRoutine;

  /// Not closed yet. A check item closed with "Yaptım" or "Gerek yok" is
  /// not open either (DECISIONS X5).
  final bool isOpen;
}

/// The wake window of the "uyanık aralığı" mode, in minutes after midnight.
final class WakeWindow {
  const new({required this.startMinute, required this.endMinute});

  final int startMinute;
  final int endMinute;

  int get length => endMinute > startMinute ? endMinute - startMinute : 0;
}

/// The numbers of the day budget.
final class BudgetResult {
  const new({
    required this.available,
    required this.routines,
    required this.jobs,
    required this.remainingWork,
    required this.used,
    required this.remainingTime,
  });

  /// A: the time there is.
  final int available;

  /// R: routines and check items, open and closed.
  final int routines;

  /// J: project tasks and Inbox, open and closed.
  final int jobs;

  /// W: the estimates of what is still open.
  final int remainingWork;

  /// U: the time already spent.
  final int used;

  /// A − U (in wake mode: what is left of the window, never more than A − U).
  final int remainingTime;

  /// P: planned in all.
  int get planned => routines + jobs;

  /// A − P; negative when over-planned.
  int get free => available - planned;

  /// P > A: "aşırı planlama".
  bool get overPlanned => planned > available;

  /// W > remaining time: "bugün yetişmeyebilir".
  bool get mayNotFinish => remainingWork > remainingTime;
}

/// The available minutes of a day (ENGINES §5): the day's own override, else
/// the partial lock's, else the weekday setting; a fully locked day has none.
/// In wake mode the window length replaces the weekday setting.
int availableMinutes({
  required int weekdaySetting,
  int? override,
  int? partialLock,
  bool fullyLocked = false,
  WakeWindow? wake,
}) {
  if (fullyLocked) return 0;
  final value = override ?? partialLock ?? wake?.length ?? weekdaySetting;
  return value < 0 ? 0 : value;
}

/// Works the budget out. [defaultMinutes] stands in for a missing estimate;
/// [usedMinutes] is U (sessions, closed items without sessions and the
/// running timer); [wake] and [nowMinute] shorten the remaining time to the
/// rest of the window.
BudgetResult computeBudget({
  required int available,
  required Iterable<BudgetItem> items,
  required int defaultMinutes,
  required int usedMinutes,
  WakeWindow? wake,
  int? nowMinute,
}) {
  var routines = 0;
  var jobs = 0;
  var open = 0;
  for (final item in items) {
    final minutes = item.minutes ?? defaultMinutes;
    if (item.isRoutine) {
      routines += minutes;
    } else {
      jobs += minutes;
    }
    if (item.isOpen) open += minutes;
  }
  var remaining = available - usedMinutes;
  if (wake != null && nowMinute != null) {
    final left =
        wake.endMinute -
        (nowMinute < wake.startMinute ? wake.startMinute : nowMinute);
    final windowLeft = left < 0 ? 0 : left;
    if (windowLeft < remaining) remaining = windowLeft;
  }
  return BudgetResult(
    available: available,
    routines: routines,
    jobs: jobs,
    remainingWork: open,
    used: usedMinutes,
    remainingTime: remaining,
  );
}
