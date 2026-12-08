import 'package:task_flow/core/clock/logical_date.dart';

/// The first day of the week that holds [day], for weeks that start on the
/// ISO weekday [firstWeekday] (Monday unless a calendar view says otherwise).
LogicalDate weekStart(LogicalDate day, [int firstWeekday = DateTime.monday]) =>
    day.addDays(-((day.weekday - firstWeekday + 7) % 7));

/// The seven days of the week that holds [day], [firstWeekday] first.
List<LogicalDate> weekDays(
  LogicalDate day, [
  int firstWeekday = DateTime.monday,
]) {
  final first = weekStart(day, firstWeekday);
  return [for (var i = 0; i < 7; i++) first.addDays(i)];
}

/// The first day of the month [months] away from [day]'s month.
LogicalDate shiftMonth(LogicalDate day, int months) {
  final index = day.year * 12 + (day.month - 1) + months;
  return LogicalDate(index ~/ 12, index % 12 + 1, 1);
}

/// The weeks that cover the month of [day], [firstWeekday] first, padded
/// with the neighbouring months' days (4–6 rows of 7).
List<List<LogicalDate>> monthGrid(
  LogicalDate day, [
  int firstWeekday = DateTime.monday,
]) {
  final first = LogicalDate(day.year, day.month, 1);
  final next = shiftMonth(first, 1);
  final weeks = <List<LogicalDate>>[];
  var start = weekStart(first, firstWeekday);
  while (start.isBefore(next)) {
    weeks.add(weekDays(start, firstWeekday));
    start = start.addDays(7);
  }
  return weeks;
}

/// How full a day is: planned over available minutes. No time at all
/// counts as full when anything is planned (ENGINES §5 spirit), else empty.
double fillRatio({required int plannedMin, required int availableMin}) {
  if (plannedMin <= 0) return 0;
  if (availableMin <= 0) return 2;
  return plannedMin / availableMin;
}

/// The mini bar's state: `ok` up to 80%, `tight` up to 100%, `over` above.
enum FillLevel { empty, ok, tight, over }

FillLevel fillLevel(double ratio) {
  if (ratio <= 0) return FillLevel.empty;
  if (ratio <= 0.8) return FillLevel.ok;
  if (ratio <= 1) return FillLevel.tight;
  return FillLevel.over;
}

/// Whole days from [today] to [deadline] (0 = today, negative = past).
int daysLeft(LogicalDate today, LogicalDate deadline) =>
    deadline.daysSince(today);
