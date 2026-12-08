import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/calendar/calendar.dart';

void main() {
  LogicalDate d(int y, int m, int day) => LogicalDate(y, m, day);

  test('weeks start on Monday', () {
    expect(weekStart(d(2026, 12, 4)), d(2026, 11, 30)); // Friday
    expect(weekStart(d(2026, 11, 30)), d(2026, 11, 30)); // Monday
    expect(weekStart(d(2026, 12, 6)), d(2026, 11, 30)); // Sunday
    final days = weekDays(d(2026, 12, 4));
    expect(days.length, 7);
    expect(days.first, d(2026, 11, 30));
    expect(days.last, d(2026, 12, 6));
  });

  test('shiftMonth crosses year ends both ways', () {
    expect(shiftMonth(d(2026, 12, 15), 1), d(2027, 1, 1));
    expect(shiftMonth(d(2026, 1, 31), -1), d(2025, 12, 1));
    expect(shiftMonth(d(2026, 5, 9), 0), d(2026, 5, 1));
    expect(shiftMonth(d(2026, 5, 9), 14), d(2027, 7, 1));
  });

  test('the month grid holds the whole month in Monday weeks', () {
    final dec = monthGrid(d(2026, 12, 20));
    expect(dec.length, 5);
    expect(dec.first.first, d(2026, 11, 30));
    expect(dec.last.last, d(2027, 1, 3));
    expect(dec.every((w) => w.length == 7), isTrue);
    // February 2027 starts on a Monday and has 28 days: exactly 4 rows.
    expect(monthGrid(d(2027, 2, 10)).length, 4);
    // August 2026 starts on a Saturday and has 31 days: 6 rows.
    expect(monthGrid(d(2026, 8, 1)).length, 6);
  });

  test('fill ratio and level', () {
    expect(fillRatio(plannedMin: 0, availableMin: 100), 0);
    expect(fillRatio(plannedMin: 50, availableMin: 100), 0.5);
    expect(fillRatio(plannedMin: 50, availableMin: 0), 2);
    expect(fillLevel(0), FillLevel.empty);
    expect(fillLevel(0.8), FillLevel.ok);
    expect(fillLevel(0.9), FillLevel.tight);
    expect(fillLevel(1), FillLevel.tight);
    expect(fillLevel(1.2), FillLevel.over);
  });

  test('days left counts from today', () {
    expect(daysLeft(d(2026, 12, 4), d(2026, 12, 8)), 4);
    expect(daysLeft(d(2026, 12, 4), d(2026, 12, 4)), 0);
    expect(daysLeft(d(2026, 12, 4), d(2026, 12, 1)), -3);
  });
  test('weeks can start on Sunday for the calendar views', () {
    const sunday = DateTime.sunday;
    expect(weekStart(d(2026, 12, 4), sunday), d(2026, 11, 29));
    expect(weekStart(d(2026, 12, 6), sunday), d(2026, 12, 6));
    expect(weekDays(d(2026, 12, 4), sunday).last, d(2026, 12, 5));
    final dec = monthGrid(d(2026, 12, 1), sunday);
    expect(dec.first.first, d(2026, 11, 29));
    expect(dec.last.last, d(2027, 1, 2));
    expect(dec.every((week) => week.first.weekday == sunday), isTrue);
  });
}
