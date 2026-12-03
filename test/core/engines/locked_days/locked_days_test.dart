import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';

void main() {
  LogicalDate d(int day) => LogicalDate(2026, 12, day);
  LockedRange full(int a, int b) =>
      LockedRange(start: d(a), end: d(b), full: true);
  LockedRange part(int a, int b, int min) =>
      LockedRange(start: d(a), end: d(b), full: false, availableMin: min);

  test('a range covers its first and last day', () {
    final r = full(10, 12);
    expect(r.covers(d(9)), isFalse);
    expect(r.covers(d(10)), isTrue);
    expect(r.covers(d(12)), isTrue);
    expect(r.covers(d(13)), isFalse);
  });

  test('a three-day holiday locks exactly those days', () {
    expect(fullyLockedDays([full(24, 26)]), {d(24), d(25), d(26)});
    expect(isFullyLocked([full(24, 26)], d(25)), isTrue);
    expect(isFullyLocked([full(24, 26)], d(27)), isFalse);
  });

  test('reduced days do not stop routines', () {
    expect(fullyLockedDays([part(10, 12, 120)]), isEmpty);
    expect(isFullyLocked([part(10, 12, 120)], d(11)), isFalse);
  });

  test('the smallest reduced time wins where ranges overlap', () {
    final ranges = [part(10, 14, 240), part(12, 13, 60), full(20, 21)];
    expect(partialMinutes(ranges, d(10)), 240);
    expect(partialMinutes(ranges, d(12)), 60);
    expect(partialMinutes(ranges, d(15)), isNull);
    expect(partialMinutes(ranges, d(20)), isNull); // a full day has none
    expect(
      partialMinutes([LockedRange(start: d(1), end: d(2), full: false)], d(1)),
      isNull,
    );
  });

  test('a very long range is capped', () {
    final days = fullyLockedDays([
      LockedRange(start: d(1), end: LogicalDate(2030, 1, 1), full: true),
    ]);
    expect(days, hasLength(maxLockRangeDays));
  });

  test('a lock may reach back seven days, not more, and not end early', () {
    final today = d(10);
    expect(isValidLockRange(d(3), d(10), today), isTrue);
    expect(isValidLockRange(d(2), d(10), today), isFalse);
    expect(isValidLockRange(d(10), d(9), today), isFalse);
    expect(isValidLockRange(d(11), d(11), today), isTrue);
  });

  test('a deadline on a locked day is flagged', () {
    expect(deadlineIsLocked([full(24, 26)], d(25)), isTrue);
    expect(deadlineIsLocked([full(24, 26)], d(23)), isFalse);
    expect(deadlineIsLocked([full(24, 26)], null), isFalse);
  });
}
