import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';

void main() {
  group('construction', () {
    test('valid and invalid dates', () {
      expect(LogicalDate(2026, 12, 1).toIso(), '2026-12-01');
      expect(LogicalDate(2028, 2, 29).day, 29);
      expect(() => LogicalDate(2026, 2, 29), throwsArgumentError);
      expect(() => LogicalDate(2026, 13, 1), throwsArgumentError);
      expect(() => LogicalDate(2026, 4, 31), throwsArgumentError);
      expect(() => LogicalDate(0, 1, 1), throwsArgumentError);
      expect(() => LogicalDate(10000, 1, 1), throwsArgumentError);
    });

    test('fromDateTime keeps the calendar fields', () {
      expect(
        LogicalDate.fromDateTime(DateTime(2026, 3, 29, 23, 59)),
        LogicalDate(2026, 3, 29),
      );
    });
  });

  group('parse / toIso', () {
    test('round trip', () {
      for (final text in ['2026-01-05', '1999-12-31', '2028-02-29']) {
        expect(LogicalDate.parse(text).toIso(), text);
        expect(LogicalDate.parse(text).toString(), text);
      }
    });

    test('rejects malformed and non-existent dates', () {
      for (final text in ['', '2026-1-5', '2026/01/05', '2026-02-30', 'x']) {
        expect(() => LogicalDate.parse(text), throwsFormatException);
      }
    });

    test('pads small years', () {
      expect(LogicalDate(5, 1, 2).toIso(), '0005-01-02');
    });
  });

  group('addDays', () {
    test('month, year and leap-year boundaries', () {
      expect(LogicalDate(2026, 1, 31).addDays(1), LogicalDate(2026, 2, 1));
      expect(LogicalDate(2026, 12, 31).addDays(1), LogicalDate(2027, 1, 1));
      expect(LogicalDate(2027, 1, 1).addDays(-1), LogicalDate(2026, 12, 31));
      expect(LogicalDate(2028, 2, 28).addDays(1), LogicalDate(2028, 2, 29));
      expect(LogicalDate(2026, 2, 28).addDays(1), LogicalDate(2026, 3, 1));
      expect(LogicalDate(2026, 5, 5).addDays(0), LogicalDate(2026, 5, 5));
      expect(LogicalDate(2026, 1, 1).addDays(365), LogicalDate(2027, 1, 1));
    });

    test('is immune to daylight-saving transitions', () {
      // 2026-03-29 is a DST change in Europe; the day count stays exact.
      expect(LogicalDate(2026, 3, 28).addDays(2), LogicalDate(2026, 3, 30));
      expect(LogicalDate(2026, 10, 24).addDays(2), LogicalDate(2026, 10, 26));
    });
  });

  test('weekday is ISO (Monday = 1)', () {
    expect(LogicalDate(2026, 11, 30).weekday, DateTime.monday);
    expect(LogicalDate(2026, 12, 6).weekday, DateTime.sunday);
    expect(LogicalDate(2026, 12, 1).weekday, DateTime.tuesday);
  });

  test('daysSince', () {
    expect(LogicalDate(2026, 12, 1).daysSince(LogicalDate(2026, 11, 30)), 1);
    expect(LogicalDate(2026, 11, 30).daysSince(LogicalDate(2026, 12, 1)), -1);
    expect(LogicalDate(2027, 1, 1).daysSince(LogicalDate(2026, 1, 1)), 365);
  });

  test('comparison and equality', () {
    final a = LogicalDate(2026, 12, 1);
    expect(a == LogicalDate(2026, 12, 1), isTrue);
    expect(a.hashCode, LogicalDate(2026, 12, 1).hashCode);
    expect(a == Object(), isFalse);
    expect(a.isBefore(LogicalDate(2026, 12, 2)), isTrue);
    expect(a.isAfter(LogicalDate(2026, 11, 30)), isTrue);
    expect(a.isAfter(a), isFalse);
    expect(a.compareTo(LogicalDate(2025, 12, 1)), greaterThan(0));
    expect(a.compareTo(LogicalDate(2026, 11, 1)), greaterThan(0));
    expect(a.compareTo(LogicalDate(2026, 12, 9)), lessThan(0));
    expect(a.compareTo(LogicalDate(2027, 1, 1)), lessThan(0));
    final sorted = [LogicalDate(2026, 12, 2), a, LogicalDate(2026, 1, 1)]
      ..sort();
    expect(sorted.first, LogicalDate(2026, 1, 1));
  });
}
