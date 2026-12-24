import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';

LogicalDate d(String text) => LogicalDate.parse(text);

// 2026-11-30 is a Monday.
final LogicalDate monday = d('2026-11-30');

RoutineSchedule sched(
  RecurrenceRule rule, {
  String start = '2026-01-01',
  String? end,
  bool carry = false,
  bool onLocked = false,
}) => RoutineSchedule(
  rule: rule,
  startDate: d(start),
  endDate: end == null ? null : d(end),
  carryOver: carry,
  continueOnLocked: onLocked,
);

bool scheduled(
  RecurrenceRule rule,
  String date, {
  String start = '2026-01-01',
  String? end,
}) => isScheduled(rule, d(start), end == null ? null : d(end), d(date));

List<bool> weekOf(RecurrenceRule rule) => [
  for (var i = 0; i < 7; i++)
    isScheduled(rule, d('2026-01-01'), null, monday.addDays(i)),
];

void main() {
  test('the reference Monday is a Monday', () => expect(monday.weekday, 1));

  group('isScheduled (ENGINES §2)', () {
    test('daily, weekdays, weekends over a whole week', () {
      expect(weekOf(const RecurrenceRule.daily()), everyElement(isTrue));
      expect(weekOf(const RecurrenceRule.weekdays()), [
        true, true, true, true, true, false, false, //
      ]);
      expect(weekOf(const RecurrenceRule.weekends()), [
        false, false, false, false, false, true, true, //
      ]);
    });

    test('weekly picks its days, including the week edges', () {
      expect(weekOf(RecurrenceRule.weekly([1, 7])), [
        true, false, false, false, false, false, true, //
      ]);
    });

    test('every_n_days counts from the start date', () {
      final rule = RecurrenceRule.everyNDays(3);
      expect(scheduled(rule, '2026-02-28', start: '2026-03-01'), isFalse);
      expect(scheduled(rule, '2026-03-01', start: '2026-03-01'), isTrue);
      expect(scheduled(rule, '2026-03-02', start: '2026-03-01'), isFalse);
      expect(scheduled(rule, '2026-03-03', start: '2026-03-01'), isFalse);
      expect(scheduled(rule, '2026-03-04', start: '2026-03-01'), isTrue);
      expect(scheduled(rule, '2026-03-31', start: '2026-03-01'), isTrue);
    });

    test('every_n_days with n = 1 is every day', () {
      expect(scheduled(RecurrenceRule.everyNDays(1), '2026-05-05'), isTrue);
    });

    test('monthly_day 31 falls on the last day of every month', () {
      final rule = RecurrenceRule.monthlyDay(31);
      for (final day in [
        '2026-01-31',
        '2026-02-28',
        '2026-04-30',
        '2026-12-31',
        '2028-02-29',
      ]) {
        expect(scheduled(rule, day), isTrue, reason: day);
      }
      for (final day in [
        '2026-01-30',
        '2026-02-27',
        '2026-04-29',
        '2028-02-28',
      ]) {
        expect(scheduled(rule, day), isFalse, reason: day);
      }
    });

    test('monthly_day 30 and 29 follow short February', () {
      expect(scheduled(RecurrenceRule.monthlyDay(30), '2026-02-28'), isTrue);
      expect(scheduled(RecurrenceRule.monthlyDay(30), '2028-02-29'), isTrue);
      expect(scheduled(RecurrenceRule.monthlyDay(30), '2026-03-30'), isTrue);
      expect(scheduled(RecurrenceRule.monthlyDay(29), '2026-02-28'), isTrue);
      expect(scheduled(RecurrenceRule.monthlyDay(29), '2028-02-28'), isFalse);
      expect(scheduled(RecurrenceRule.monthlyDay(29), '2028-02-29'), isTrue);
    });

    test('monthly_day 1 and 15 are ordinary days', () {
      expect(scheduled(RecurrenceRule.monthlyDay(1), '2026-03-01'), isTrue);
      expect(scheduled(RecurrenceRule.monthlyDay(1), '2026-03-02'), isFalse);
      expect(scheduled(RecurrenceRule.monthlyDay(15), '2026-02-15'), isTrue);
    });

    test('times_per_week has every day of the range', () {
      final rule = RecurrenceRule.timesPerWeek(3);
      expect(scheduled(rule, '2026-06-06'), isTrue);
      expect(scheduled(rule, '2025-12-31'), isFalse);
    });

    test('nothing before the start date or after the end date', () {
      const rule = RecurrenceRule.daily();
      expect(scheduled(rule, '2026-02-28', start: '2026-03-01'), isFalse);
      expect(
        scheduled(rule, '2026-03-01', start: '2026-03-01', end: '2026-03-10'),
        isTrue,
      );
      expect(
        scheduled(rule, '2026-03-10', start: '2026-03-01', end: '2026-03-10'),
        isTrue,
      );
      expect(
        scheduled(rule, '2026-03-11', start: '2026-03-01', end: '2026-03-10'),
        isFalse,
      );
    });
  });

  group('isDue (ENGINES §2)', () {
    final daily = sched(const RecurrenceRule.daily());

    test('an ordinary scheduled day is due', () {
      final result = isDue(daily, d('2026-12-02'));
      expect(result, DueResult.due);
      expect(result.isShown, isTrue);
      expect(DueResult.notDue.isShown, isFalse);
    });

    test('outside the start and end dates is not due', () {
      final routine = sched(
        const RecurrenceRule.daily(),
        start: '2026-03-01',
        end: '2026-03-10',
      );
      expect(isDue(routine, d('2026-02-28')), DueResult.notDue);
      expect(isDue(routine, d('2026-03-11')), DueResult.notDue);
      expect(isDue(routine, d('2026-03-05')), DueResult.due);
    });

    test('a pause covers both of its end days', () {
      final pauses = [PauseSpan(d('2026-03-10'), d('2026-03-12'))];
      for (final day in ['2026-03-10', '2026-03-11', '2026-03-12']) {
        expect(
          isDue(daily, d(day), pauses: pauses),
          DueResult.notDue,
          reason: day,
        );
      }
      expect(isDue(daily, d('2026-03-09'), pauses: pauses), DueResult.due);
      expect(isDue(daily, d('2026-03-13'), pauses: pauses), DueResult.due);
    });

    test('a missed log inside a retroactive pause is neutral (not due)', () {
      final logs = {d('2026-03-11'): RoutineOutcome.missed};
      final pauses = [PauseSpan(d('2026-03-10'), d('2026-03-12'))];
      expect(
        isDue(daily, d('2026-03-11'), logs: logs, pauses: pauses),
        DueResult.notDue,
      );
    });

    test('a locked day hides the routine unless it continues', () {
      final locked = {d('2026-03-10')};
      expect(
        isDue(daily, d('2026-03-10'), lockedDays: locked),
        DueResult.notDue,
      );
      expect(
        isDue(
          sched(const RecurrenceRule.daily(), onLocked: true),
          d('2026-03-10'),
          lockedDays: locked,
        ),
        DueResult.due,
      );
      expect(isDue(daily, d('2026-03-11'), lockedDays: locked), DueResult.due);
    });

    test('a pause and a lock on the same day both apply', () {
      final routine = sched(const RecurrenceRule.daily(), onLocked: true);
      expect(
        isDue(
          routine,
          d('2026-03-10'),
          lockedDays: {d('2026-03-10')},
          pauses: [PauseSpan(d('2026-03-10'), d('2026-03-10'))],
        ),
        DueResult.notDue,
      );
    });

    group('times_per_week', () {
      final routine = sched(RecurrenceRule.timesPerWeek(2));

      test('is due until the weekly count is done', () {
        expect(isDue(routine, d('2026-12-02')), DueResult.due);
        final one = {d('2026-11-30'): RoutineOutcome.done};
        expect(isDue(routine, d('2026-12-02'), logs: one), DueResult.due);
        final two = {...one, d('2026-12-01'): RoutineOutcome.done};
        expect(isDue(routine, d('2026-12-02'), logs: two), DueResult.notDue);
      });

      test('only done results count; the week starts on Monday', () {
        final logs = {
          d('2026-11-30'): RoutineOutcome.skipped,
          d('2026-12-01'): RoutineOutcome.done,
          // Sunday of the previous week does not count.
          d('2026-11-29'): RoutineOutcome.done,
        };
        expect(isDue(routine, d('2026-12-02'), logs: logs), DueResult.due);
        // A done Sunday ends the week and counts for it.
        final sunday = {
          d('2026-12-06'): RoutineOutcome.done,
          d('2026-12-05'): RoutineOutcome.done,
        };
        expect(isDue(routine, d('2026-12-04'), logs: sunday), DueResult.notDue);
      });

      test('a remaining right is still due on the last days of the week', () {
        final logs = {d('2026-12-01'): RoutineOutcome.done};
        expect(isDue(routine, d('2026-12-06'), logs: logs), DueResult.due);
      });

      test('a day already closed today is not due again', () {
        final logs = {d('2026-12-02'): RoutineOutcome.skipped};
        expect(isDue(routine, d('2026-12-02'), logs: logs), DueResult.notDue);
      });

      test('pause, lock and dates apply', () {
        final pauses = [PauseSpan(d('2026-12-02'), d('2026-12-02'))];
        expect(
          isDue(routine, d('2026-12-02'), pauses: pauses),
          DueResult.notDue,
        );
        expect(
          isDue(routine, d('2026-12-02'), lockedDays: {d('2026-12-02')}),
          DueResult.notDue,
        );
        final later = sched(
          RecurrenceRule.timesPerWeek(2),
          start: '2026-12-03',
        );
        expect(isDue(later, d('2026-12-02')), DueResult.notDue);
      });
    });

    group('carry over', () {
      final weekly = sched(RecurrenceRule.weekly([1]), carry: true);

      test('an open due day shows again on the following days', () {
        expect(isDue(weekly, d('2026-11-30')), DueResult.due);
        final next = isDue(weekly, d('2026-12-01'));
        expect(next.state, DueState.carried);
        expect(next.carriedFrom, d('2026-11-30'));
        expect(
          isDue(weekly, d('2026-12-05')),
          DueResult(DueState.carried, d('2026-11-30')),
        );
        expect(next.toString(), contains('carried'));
      });

      test('the next due day is simply due, not carried', () {
        expect(isDue(weekly, d('2026-12-07')), DueResult.due);
      });

      test('a closed day does not carry, whatever the outcome', () {
        for (final outcome in RoutineOutcome.values) {
          final logs = {d('2026-11-30'): outcome};
          expect(
            isDue(weekly, d('2026-12-01'), logs: logs),
            DueResult.notDue,
            reason: '$outcome',
          );
        }
      });

      test('ek-devreden-kapanan: closed while carried, it is dealt with', () {
        for (final outcome in RoutineOutcome.values) {
          final logs = {d('2026-12-01'): outcome};
          expect(
            isDue(weekly, d('2026-12-02'), logs: logs),
            DueResult.notDue,
            reason: '$outcome',
          );
          expect(isDue(weekly, d('2026-12-07'), logs: logs), DueResult.due);
        }
      });

      test('without carry_over an open day is gone', () {
        final plain = sched(RecurrenceRule.weekly([1]));
        expect(isDue(plain, d('2026-12-01')), DueResult.notDue);
      });

      test('a paused or locked previous due day does not carry', () {
        final paused = [PauseSpan(d('2026-11-30'), d('2026-11-30'))];
        expect(
          isDue(weekly, d('2026-12-01'), pauses: paused),
          DueResult.notDue,
        );
        expect(
          isDue(weekly, d('2026-12-01'), lockedDays: {d('2026-11-30')}),
          DueResult.notDue,
        );
      });

      test('nothing carries from before the start date', () {
        final late = sched(
          RecurrenceRule.weekly([1]),
          start: '2026-12-01',
          carry: true,
        );
        expect(isDue(late, d('2026-12-02')), DueResult.notDue);
      });

      test('nothing carries from beyond the lookback', () {
        final rare = sched(
          RecurrenceRule.everyNDays(500),
          start: '2020-01-01',
          carry: true,
        );
        expect(isDue(rare, d('2022-08-01')), DueResult.notDue);
      });

      test('a monthly routine carries from the previous month', () {
        final rent = sched(RecurrenceRule.monthlyDay(1), carry: true);
        expect(
          isDue(rent, d('2026-03-04')),
          DueResult(DueState.carried, d('2026-03-01')),
        );
      });

      test('after the end date nothing carries', () {
        final ended = sched(
          RecurrenceRule.weekly([1]),
          end: '2026-11-30',
          carry: true,
        );
        expect(isDue(ended, d('2026-12-01')), DueResult.notDue);
      });
    });
  });

  group('PauseSpan', () {
    test('contains is inclusive', () {
      final span = PauseSpan(d('2026-03-10'), d('2026-03-12'));
      expect(span.contains(d('2026-03-09')), isFalse);
      expect(span.contains(d('2026-03-10')), isTrue);
      expect(span.contains(d('2026-03-12')), isTrue);
      expect(span.contains(d('2026-03-13')), isFalse);
    });
  });

  group('DueResult', () {
    test('equality and hash', () {
      final copy = [DueResult.due].map((r) => DueResult(r.state)).single;
      expect(DueResult.due == copy, isTrue);
      expect(DueResult.due.hashCode, copy.hashCode);
      expect(DueResult.due == DueResult.notDue, isFalse);
      // Comparing with another type must be false, not an error.
      // ignore: unrelated_type_equality_checks
      expect(DueResult.due == 'due', isFalse);
    });
  });

  group('nextOccurrences', () {
    test('lists the next days of a weekly rule from a date', () {
      final result = nextOccurrences(
        RecurrenceRule.weekly([1, 3]),
        d('2026-12-02'),
        4,
        startDate: d('2026-01-01'),
      );
      expect(result, [
        d('2026-12-02'),
        d('2026-12-07'),
        d('2026-12-09'),
        d('2026-12-14'),
      ]);
    });

    test('starts at the start date when from is earlier', () {
      final result = nextOccurrences(
        RecurrenceRule.everyNDays(10),
        d('2026-01-01'),
        2,
        startDate: d('2026-01-05'),
      );
      expect(result, [d('2026-01-05'), d('2026-01-15')]);
    });

    test('stops at the end date', () {
      final result = nextOccurrences(
        const RecurrenceRule.daily(),
        d('2026-03-01'),
        10,
        startDate: d('2026-01-01'),
        endDate: d('2026-03-03'),
      );
      expect(result, [d('2026-03-01'), d('2026-03-02'), d('2026-03-03')]);
    });

    test('count 0 gives nothing', () {
      final result = nextOccurrences(
        const RecurrenceRule.daily(),
        d('2026-03-01'),
        0,
        startDate: d('2026-01-01'),
      );
      expect(result, isEmpty);
    });

    test('monthly 31 gives each month end', () {
      final result = nextOccurrences(
        RecurrenceRule.monthlyDay(31),
        d('2026-01-01'),
        3,
        startDate: d('2026-01-01'),
      );
      expect(result, [d('2026-01-31'), d('2026-02-28'), d('2026-03-31')]);
    });

    test('times_per_week has no fixed days', () {
      final result = nextOccurrences(
        RecurrenceRule.timesPerWeek(3),
        d('2026-03-01'),
        5,
        startDate: d('2026-01-01'),
      );
      expect(result, isEmpty);
    });

    test('a very sparse rule ends at the search limit', () {
      final result = nextOccurrences(
        RecurrenceRule.everyNDays(100000),
        d('2026-01-01'),
        5,
        startDate: d('2026-01-01'),
      );
      expect(result, [d('2026-01-01')]);
    });
  });
}
