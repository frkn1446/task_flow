import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';

void main() {
  group('logicalDate', () {
    test('03:59 is still yesterday, 04:00 is today', () {
      expect(logicalDate(DateTime(2026, 12, 1, 3, 59)).toIso(), '2026-11-30');
      expect(logicalDate(DateTime(2026, 12, 1, 4)).toIso(), '2026-12-01');
      expect(logicalDate(DateTime(2026, 12, 1, 4, 1)).toIso(), '2026-12-01');
    });

    test('midnight and late evening', () {
      expect(logicalDate(DateTime(2026, 12)).toIso(), '2026-11-30');
      expect(logicalDate(DateTime(2026, 12, 1, 23, 59)).toIso(), '2026-12-01');
    });

    test('dayStart 0 is the calendar day', () {
      expect(
        logicalDate(DateTime(2026, 12, 1, 0, 0, 1), dayStartMinutes: 0).toIso(),
        '2026-12-01',
      );
      expect(
        logicalDate(DateTime(2026, 12, 1, 23, 59), dayStartMinutes: 0).toIso(),
        '2026-12-01',
      );
    });

    test('custom day start with minutes (05:30)', () {
      expect(
        logicalDate(DateTime(2026, 12, 1, 5, 29), dayStartMinutes: 330).toIso(),
        '2026-11-30',
      );
      expect(
        logicalDate(DateTime(2026, 12, 1, 5, 30), dayStartMinutes: 330).toIso(),
        '2026-12-01',
      );
    });

    test('latest possible day start (23:59)', () {
      expect(
        logicalDate(
          DateTime(2026, 12, 1, 23, 58),
          dayStartMinutes: 1439,
        ).toIso(),
        '2026-11-30',
      );
      expect(
        logicalDate(
          DateTime(2026, 12, 1, 23, 59),
          dayStartMinutes: 1439,
        ).toIso(),
        '2026-12-01',
      );
    });

    test('month and year boundaries', () {
      expect(logicalDate(DateTime(2027, 1, 1, 3)).toIso(), '2026-12-31');
      expect(logicalDate(DateTime(2026, 3, 1, 2)).toIso(), '2026-02-28');
      expect(logicalDate(DateTime(2028, 3, 1, 2)).toIso(), '2028-02-29');
    });

    test('depends only on wall-clock fields (daylight-saving days)', () {
      // 2026-03-29 02:xx does not exist in many European zones; the engine
      // must still map wall-clock fields by plain arithmetic.
      expect(
        logicalDate(DateTime.utc(2026, 3, 29, 3, 59)).toIso(),
        '2026-03-28',
      );
      expect(logicalDate(DateTime.utc(2026, 3, 29, 4)).toIso(), '2026-03-29');
      expect(
        logicalDate(DateTime.utc(2026, 10, 25, 3, 59)).toIso(),
        '2026-10-24',
      );
      expect(logicalDate(DateTime.utc(2026, 10, 25, 4)).toIso(), '2026-10-25');
    });

    test('rejects an out-of-range day start', () {
      final now = DateTime(2026, 12, 1, 10);
      expect(() => logicalDate(now, dayStartMinutes: -1), throwsRangeError);
      expect(() => logicalDate(now, dayStartMinutes: 1440), throwsRangeError);
    });
  });

  group('dayRange', () {
    test('default 04:00 range', () {
      final range = dayRange(LogicalDate(2026, 12, 1));
      expect(range.start, DateTime(2026, 12, 1, 4));
      expect(range.end, DateTime(2026, 12, 2, 4));
    });

    test('calendar day when dayStart is 0', () {
      final range = dayRange(LogicalDate(2026, 12, 31), dayStartMinutes: 0);
      expect(range.start, DateTime(2026, 12, 31));
      expect(range.end, DateTime(2027));
    });

    test('minutes in the day start (05:30)', () {
      final range = dayRange(LogicalDate(2026, 2, 28), dayStartMinutes: 330);
      expect(range.start, DateTime(2026, 2, 28, 5, 30));
      expect(range.end, DateTime(2026, 3, 1, 5, 30));
    });

    test('consecutive days are gapless', () {
      final a = dayRange(LogicalDate(2026, 3, 28));
      final b = dayRange(LogicalDate(2026, 3, 29));
      final c = dayRange(LogicalDate(2026, 3, 30));
      expect(a.end, b.start);
      expect(b.end, c.start);
    });

    test('contains is start-inclusive and end-exclusive', () {
      final range = dayRange(LogicalDate(2026, 12, 1));
      expect(range.contains(DateTime(2026, 12, 1, 3, 59)), isFalse);
      expect(range.contains(DateTime(2026, 12, 1, 4)), isTrue);
      expect(range.contains(DateTime(2026, 12, 2, 3, 59)), isTrue);
      expect(range.contains(DateTime(2026, 12, 2, 4)), isFalse);
    });

    test('agrees with logicalDate at the edges', () {
      final date = LogicalDate(2026, 12, 1);
      final range = dayRange(date);
      expect(logicalDate(range.start), date);
      expect(logicalDate(range.end.subtract(const Duration(minutes: 1))), date);
      expect(logicalDate(range.end), date.addDays(1));
    });

    test('rejects an out-of-range day start', () {
      expect(
        () => dayRange(LogicalDate(2026, 12, 1), dayStartMinutes: 1440),
        throwsRangeError,
      );
    });
  });
  group('instants and night times', () {
    final date = LogicalDate(2026, 12, 1);

    test('a stored UTC instant is dated by its local time', () {
      final night = DateTime(2026, 12, 2, 3, 30).toUtc();
      expect(logicalDateOfInstant(night), date);
      expect(
        logicalDateOfInstant(night, dayStartMinutes: 0),
        LogicalDate(2026, 12, 2),
      );
    });

    test('minutes past midnight count on from the day before', () {
      expect(minuteOfLogicalDay(DateTime(2026, 12, 2, 1)), 25 * 60);
      expect(minuteOfLogicalDay(DateTime(2026, 12, 2, 4)), 4 * 60);
      expect(
        minuteOfLogicalDay(DateTime(2026, 12, 2, 1), dayStartMinutes: 0),
        60,
      );
      expect(
        () => minuteOfLogicalDay(DateTime(2026), dayStartMinutes: -1),
        throwsRangeError,
      );
    });

    test('a time before the day start falls on the following night', () {
      expect(timeOnLogicalDay(date, 60), DateTime(2026, 12, 2, 1));
      expect(timeOnLogicalDay(date, 240), DateTime(2026, 12, 1, 4));
      expect(
        timeOnLogicalDay(date, 60, dayStartMinutes: 0),
        DateTime(2026, 12, 1, 1),
      );
      expect(
        () => timeOnLogicalDay(date, 0, dayStartMinutes: 1440),
        throwsRangeError,
      );
    });
  });
}
