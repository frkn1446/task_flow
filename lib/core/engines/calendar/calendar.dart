import 'package:task_flow/core/clock/logical_date.dart';

/// The Monday of the week that holds [day] (weeks start on Monday).
LogicalDate weekStart(LogicalDate day) => day.addDays(1 - day.weekday);

/// The seven days of the week that holds [day], Monday first.
List<LogicalDate> weekDays(LogicalDate day) {
  final monday = weekStart(day);
  return [for (var i = 0; i < 7; i++) monday.addDays(i)];
}

/// The first day of the month [months] away from [day]'s month.
LogicalDate shiftMonth(LogicalDate day, int months) {
  final index = day.year * 12 + (day.month - 1) + months;
  return LogicalDate(index ~/ 12, index % 12 + 1, 1);
}

/// The weeks that cover the month of [day], Monday first, padded with the
/// neighbouring months' days (4–6 rows of 7).
List<List<LogicalDate>> monthGrid(LogicalDate day) {
  final first = LogicalDate(day.year, day.month, 1);
  final next = shiftMonth(first, 1);
  final weeks = <List<LogicalDate>>[];
  var monday = weekStart(first);
  while (monday.isBefore(next)) {
    weeks.add(weekDays(monday));
    monday = monday.addDays(7);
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
