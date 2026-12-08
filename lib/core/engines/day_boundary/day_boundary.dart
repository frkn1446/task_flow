import 'package:task_flow/core/clock/logical_date.dart';

/// Default start of the logical day: 04:00, as minutes after midnight
/// (ENGINES §1, DECISIONS day start).
const defaultDayStartMinutes = 240;

/// The span of one logical day: [start] inclusive, [end] exclusive.
final class DayRange {
  const new(this.start, this.end);

  final DateTime start;
  final DateTime end;

  /// True when [instant] belongs to this day.
  bool contains(DateTime instant) =>
      !instant.isBefore(start) && instant.isBefore(end);
}

/// The logical date [now] belongs to (ENGINES §1).
///
/// [now] must carry the device's local wall-clock time; only its calendar
/// and clock fields are read, so the result does not depend on the machine's
/// zone or on daylight-saving shifts. [dayStartMinutes] is minutes after
/// midnight (0 = calendar day, 240 = 04:00). Before the day start the
/// previous calendar day is still "today".
LogicalDate logicalDate(
  DateTime now, {
  int dayStartMinutes = defaultDayStartMinutes,
}) {
  _checkDayStart(dayStartMinutes);
  final minuteOfDay = now.hour * 60 + now.minute;
  final calendar = LogicalDate.fromDateTime(now);
  return minuteOfDay < dayStartMinutes ? calendar.addDays(-1) : calendar;
}

/// The logical day a stored [instant] falls on. Stored instants are UTC, so
/// it is read in local time first: dating one by its own calendar fields
/// would be off for part of every night.
LogicalDate logicalDateOfInstant(
  DateTime instant, {
  int dayStartMinutes = defaultDayStartMinutes,
}) => logicalDate(instant.toLocal(), dayStartMinutes: dayStartMinutes);

/// Minutes from the midnight of [now]'s logical day: past 24:00 while it is
/// still yesterday (01:00 is minute 1500).
int minuteOfLogicalDay(
  DateTime now, {
  int dayStartMinutes = defaultDayStartMinutes,
}) {
  _checkDayStart(dayStartMinutes);
  final minute = now.hour * 60 + now.minute;
  return minute < dayStartMinutes ? minute + 24 * 60 : minute;
}

/// When the time of day [minutes] happens for the logical [date]: times
/// before the day start belong to the following night (DECISIONS C25).
DateTime timeOnLogicalDay(
  LogicalDate date,
  int minutes, {
  int dayStartMinutes = defaultDayStartMinutes,
}) {
  _checkDayStart(dayStartMinutes);
  final calendar = minutes < dayStartMinutes ? date.addDays(1) : date;
  return DateTime(
    calendar.year,
    calendar.month,
    calendar.day,
    minutes ~/ 60,
    minutes % 60,
  );
}

/// Start and end instants of the logical [date] in local time (ENGINES §1).
///
/// The end is the start of the following logical day, so the range is 23 or
/// 25 hours long across a daylight-saving change.
DayRange dayRange(
  LogicalDate date, {
  int dayStartMinutes = defaultDayStartMinutes,
}) {
  _checkDayStart(dayStartMinutes);
  return DayRange(
    _startOf(date, dayStartMinutes),
    _startOf(date.addDays(1), dayStartMinutes),
  );
}

DateTime _startOf(LogicalDate date, int dayStartMinutes) => DateTime(
  date.year,
  date.month,
  date.day,
  dayStartMinutes ~/ 60,
  dayStartMinutes % 60,
);

void _checkDayStart(int minutes) {
  if (minutes < 0 || minutes >= 24 * 60) {
    throw RangeError.range(minutes, 0, 24 * 60 - 1, 'dayStartMinutes');
  }
}
