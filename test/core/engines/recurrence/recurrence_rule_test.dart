import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';

void main() {
  group('RecurrenceRule JSON (ENGINES §2)', () {
    final rules = <RecurrenceRule, String>{
      const RecurrenceRule.daily(): '{"type":"daily"}',
      const RecurrenceRule.weekdays(): '{"type":"weekdays"}',
      const RecurrenceRule.weekends(): '{"type":"weekends"}',
      RecurrenceRule.weekly([5, 1, 3]): '{"type":"weekly","days":[1,3,5]}',
      RecurrenceRule.everyNDays(3): '{"type":"every_n_days","n":3}',
      RecurrenceRule.monthlyDay(31): '{"type":"monthly_day","day":31}',
      RecurrenceRule.timesPerWeek(3): '{"type":"times_per_week","count":3}',
    };

    test('every type encodes and parses back to an equal rule', () {
      rules.forEach((rule, text) {
        expect(rule.encode(), text);
        expect(RecurrenceRule.parse(text), rule);
        expect(RecurrenceRule.fromJson(rule.toJson()), rule);
        expect(RecurrenceRule.parse(text).hashCode, rule.hashCode);
        expect(rule.toString(), text);
      });
      expect(RuleType.values, hasLength(7));
    });

    test('different rules are not equal', () {
      expect(
        RecurrenceRule.everyNDays(2) == RecurrenceRule.everyNDays(3),
        isFalse,
      );
      expect(
        const RecurrenceRule.daily() == const RecurrenceRule.weekdays(),
        isFalse,
      );
      // Comparing with another type must be false, not an error.
      // ignore: unrelated_type_equality_checks
      expect(const RecurrenceRule.daily() == 'daily', isFalse);
    });

    test('invalid values are rejected', () {
      expect(() => RecurrenceRule.weekly([]), throwsArgumentError);
      expect(() => RecurrenceRule.weekly([0]), throwsArgumentError);
      expect(() => RecurrenceRule.weekly([8]), throwsArgumentError);
      expect(() => RecurrenceRule.everyNDays(0), throwsArgumentError);
      expect(() => RecurrenceRule.monthlyDay(0), throwsArgumentError);
      expect(() => RecurrenceRule.monthlyDay(32), throwsArgumentError);
      expect(() => RecurrenceRule.timesPerWeek(0), throwsArgumentError);
      expect(() => RecurrenceRule.timesPerWeek(8), throwsArgumentError);
    });

    test('bad stored JSON is a FormatException', () {
      for (final text in [
        '[1]',
        '{"type":"yearly"}',
        '{}',
        '{"type":"weekly"}',
        '{"type":"weekly","days":[9]}',
        '{"type":"every_n_days","n":"x"}',
        'nope',
      ]) {
        expect(
          () => RecurrenceRule.parse(text),
          throwsFormatException,
          reason: text,
        );
      }
    });

    test('a weekly rule keeps its days unmodifiable', () {
      expect(
        () => RecurrenceRule.weekly([1]).days.add(2),
        throwsUnsupportedError,
      );
    });
  });
}
