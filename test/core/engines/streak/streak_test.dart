import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/engines/streak/streak.dart';

LogicalDate d(String text) => LogicalDate.parse(text);

// 2026-11-30 is a Monday; weeks run Mon..Sun.
RoutineSchedule daily({
  String start = '2026-11-30',
  String? end,
  bool onLocked = false,
}) => RoutineSchedule(
  rule: const RecurrenceRule.daily(),
  startDate: d(start),
  endDate: end == null ? null : d(end),
  continueOnLocked: onLocked,
);

RoutineSchedule perWeek(int count, {String start = '2026-11-02'}) =>
    RoutineSchedule(
      rule: RecurrenceRule.timesPerWeek(count),
      startDate: d(start),
    );

Map<LogicalDate, RoutineOutcome> logs(Map<String, RoutineOutcome> byDay) => {
  for (final e in byDay.entries) d(e.key): e.value,
};

const RoutineOutcome done = RoutineOutcome.done;

/// Done on every day from [from] to [to].
Map<String, RoutineOutcome> run(String from, String to) {
  final result = <String, RoutineOutcome>{};
  for (var day = d(from); !day.isAfter(d(to)); day = day.addDays(1)) {
    result[day.toIso()] = done;
  }
  return result;
}

StreakResult streak(
  RoutineSchedule routine,
  String today,
  Map<String, RoutineOutcome> byDay, {
  List<PauseSpan> pauses = const [],
  Set<LogicalDate> locked = const {},
  int allowed = 1,
}) => computeStreak(
  routine,
  today: d(today),
  logs: logs(byDay),
  pauses: pauses,
  lockedDays: locked,
  allowedMisses: allowed,
);

void main() {
  group('computeStreak (ENGINES §7)', () {
    test('every day done counts up; today open is neutral', () {
      final result = streak(
        daily(),
        '2026-12-04',
        run('2026-11-30', '2026-12-03'),
      );
      expect(result, const StreakResult(current: 4, best: 4));
      // Today done as well.
      final withToday = streak(
        daily(),
        '2026-12-04',
        run('2026-11-30', '2026-12-04'),
      );
      expect(withToday.current, 5);
      expect(result.hashCode, const StreakResult(current: 4, best: 4).hashCode);
      expect(result.toString(), contains('best 4'));
    });

    test('one miss in a week is forgiven (default)', () {
      final byDay = run('2026-11-30', '2026-12-04')
        ..['2026-12-02'] = RoutineOutcome.skipped;
      expect(streak(daily(), '2026-12-05', byDay).current, 4);
    });

    test('an unclosed past day is a miss too', () {
      final byDay = run('2026-11-30', '2026-12-04')..remove('2026-12-02');
      expect(streak(daily(), '2026-12-05', byDay).current, 4);
    });

    test('two misses in the same week end the streak', () {
      final byDay = run('2026-11-30', '2026-12-05')
        ..['2026-12-01'] = RoutineOutcome.missed
        ..['2026-12-03'] = RoutineOutcome.skipped;
      final result = streak(daily(), '2026-12-06', byDay);
      // Done: Mon, Wed, Fri, Sat... the second miss (Thu) resets; Fri+Sat.
      expect(result.current, 2);
      expect(result.best, 2);
    });

    test('misses in different weeks are forgiven separately', () {
      final byDay = run('2026-11-30', '2026-12-13')
        ..['2026-12-02'] = RoutineOutcome
            .missed // week 1
        ..['2026-12-09'] = RoutineOutcome.missed; // week 2
      expect(streak(daily(), '2026-12-14', byDay).current, 12);
    });

    test('the week boundary resets the allowance (Sunday vs Monday)', () {
      final byDay = run('2026-11-30', '2026-12-13')
        ..['2026-12-06'] = RoutineOutcome
            .missed // Sunday of week 1
        ..['2026-12-07'] = RoutineOutcome.missed; // Monday of week 2
      expect(streak(daily(), '2026-12-14', byDay).current, 12);
    });

    test('allowedMisses 0 breaks on the first miss', () {
      final byDay = run('2026-11-30', '2026-12-04')
        ..['2026-12-02'] = RoutineOutcome.skipped;
      final result = streak(daily(), '2026-12-05', byDay, allowed: 0);
      expect(result.current, 2);
      expect(result.best, 2);
    });

    test('allowedMisses 2 forgives two in a week', () {
      final byDay = run('2026-11-30', '2026-12-05')
        ..['2026-12-01'] = RoutineOutcome.missed
        ..['2026-12-03'] = RoutineOutcome.skipped;
      expect(streak(daily(), '2026-12-06', byDay, allowed: 2).current, 4);
    });

    test('not_needed is neutral', () {
      final byDay = run('2026-11-30', '2026-12-04')
        ..['2026-12-02'] = RoutineOutcome.notNeeded;
      expect(streak(daily(), '2026-12-05', byDay, allowed: 0).current, 4);
    });

    test('best keeps the longest run after a break', () {
      final byDay = {
        ...run('2026-11-30', '2026-12-02'),
        '2026-12-03': RoutineOutcome.missed,
        '2026-12-04': RoutineOutcome.missed,
        ...run('2026-12-05', '2026-12-05'),
      };
      final result = streak(daily(), '2026-12-06', byDay, allowed: 0);
      expect(result.best, 3);
      expect(result.current, 1);
    });

    test('days the rule does not name are neutral', () {
      final weekdays = RoutineSchedule(
        rule: const RecurrenceRule.weekdays(),
        startDate: d('2026-11-30'),
      );
      final byDay = run('2026-11-30', '2026-12-04'); // Mon–Fri done
      // Saturday and Sunday are not due: no miss without a log.
      expect(streak(weekdays, '2026-12-07', byDay, allowed: 0).current, 5);
    });

    test('a retroactive pause makes a missed stretch neutral again', () {
      final byDay = run('2026-11-30', '2026-12-01')
        ..['2026-12-02'] = RoutineOutcome.missed
        ..['2026-12-03'] = RoutineOutcome.missed
        ..addAll(run('2026-12-04', '2026-12-05'));
      expect(streak(daily(), '2026-12-06', byDay).current, 2);
      final paused = streak(
        daily(),
        '2026-12-06',
        byDay,
        pauses: [PauseSpan(d('2026-12-02'), d('2026-12-03'))],
      );
      expect(paused.current, 4);
    });

    test('locked days are neutral unless the routine continues on them', () {
      final byDay = run('2026-11-30', '2026-12-04')..remove('2026-12-02');
      final locked = {d('2026-12-02'), d('2026-12-03')};
      byDay.remove('2026-12-03');
      expect(streak(daily(), '2026-12-05', byDay, locked: locked).current, 3);
      // Continuing on locked days: both are real misses, the second breaks.
      final cont = streak(
        daily(onLocked: true),
        '2026-12-05',
        byDay,
        locked: locked,
      );
      expect(cont.current, 1);
    });

    test('before the start date and after the end date nothing counts', () {
      final result = streak(
        daily(start: '2026-12-02', end: '2026-12-03'),
        '2026-12-10',
        run('2026-12-02', '2026-12-03'),
      );
      expect(result.current, 2);
    });

    test('a start date older than the lookback is clipped', () {
      final result = computeStreak(
        RoutineSchedule(
          rule: const RecurrenceRule.daily(),
          startDate: d('2020-01-01'),
        ),
        today: d('2026-12-02'),
        logs: logs(run('2026-12-01', '2026-12-01')),
        allowedMisses: 0,
      );
      expect(result.current, 1);
    });
  });

  group('times_per_week streaks count weeks', () {
    test('weeks with enough done days add up', () {
      final byDay = {
        ...run('2026-11-02', '2026-11-03'), // week 1: 2
        ...run('2026-11-09', '2026-11-10'), // week 2: 2
        ...run('2026-11-16', '2026-11-17'), // week 3: 2
      };
      final result = streak(perWeek(2), '2026-11-23', byDay);
      expect(result.weekly, isTrue);
      expect(result.current, 3);
      expect(result.best, 3);
    });

    test('a short finished week ends the streak', () {
      final byDay = {
        ...run('2026-11-02', '2026-11-03'),
        ...run('2026-11-09', '2026-11-09'), // week 2: only 1
        ...run('2026-11-16', '2026-11-17'),
      };
      final result = streak(perWeek(2), '2026-11-23', byDay);
      expect(result.current, 1);
      expect(result.best, 1);
    });

    test('the running week is neutral until it reaches the count', () {
      final byDay = run('2026-11-02', '2026-11-03');
      expect(streak(perWeek(2), '2026-11-04', byDay).current, 1);
      final empty = streak(perWeek(2), '2026-11-04', {});
      expect(empty.current, 0);
      final partial = streak(perWeek(3), '2026-11-04', byDay);
      expect(partial.current, 0);
    });

    test('a paused week or the start week that is short stays neutral', () {
      final byDay = {
        ...run('2026-11-02', '2026-11-03'),
        ...run('2026-11-16', '2026-11-17'),
      };
      final paused = streak(
        perWeek(2),
        '2026-11-23',
        byDay,
        pauses: [PauseSpan(d('2026-11-10'), d('2026-11-12'))],
      );
      expect(paused.current, 2);
      final locked = streak(
        perWeek(2),
        '2026-11-23',
        byDay,
        locked: {d('2026-11-11')},
      );
      expect(locked.current, 2);
      // The start week (from Wednesday) with a single done day.
      final late = streak(perWeek(2, start: '2026-11-04'), '2026-11-16', {
        ...run('2026-11-04', '2026-11-04'),
        ...run('2026-11-09', '2026-11-10'),
      });
      expect(late.current, 1);
    });

    test(
      'a locked day does not excuse a routine that continues on locked days',
      () {
        final routine = RoutineSchedule(
          rule: RecurrenceRule.timesPerWeek(2),
          startDate: d('2026-11-02'),
          continueOnLocked: true,
        );
        final byDay = run('2026-11-02', '2026-11-03');
        final result = streak(
          routine,
          '2026-11-16',
          byDay,
          locked: {d('2026-11-11')},
        );
        // Week 2 has no done day and the lock does not count: streak ends.
        expect(result.current, 0);
      },
    );
  });

  group('completionRate', () {
    double? rate(
      RoutineSchedule routine,
      String from,
      String to,
      String today,
      Map<String, RoutineOutcome> byDay, {
      List<PauseSpan> pauses = const [],
      Set<LogicalDate> locked = const {},
    }) => completionRate(
      routine,
      from: d(from),
      to: d(to),
      today: d(today),
      logs: logs(byDay),
      pauses: pauses,
      lockedDays: locked,
    );

    test('done over due days; not_needed and today-open are left out', () {
      final byDay = {
        '2026-11-30': done,
        '2026-12-01': done,
        '2026-12-02': RoutineOutcome.skipped,
        '2026-12-03': RoutineOutcome.notNeeded,
        // 12-04 closed by nobody (past): counts as due.
      };
      expect(
        rate(daily(), '2026-11-30', '2026-12-05', '2026-12-05', byDay),
        2 / 4,
      );
      // Today (12-05) is open: still left out of the total.
      expect(
        rate(daily(), '2026-11-30', '2026-12-04', '2026-12-04', byDay),
        2 / 3,
      );
      expect(
        rate(daily(), '2026-11-30', '2026-12-02', '2026-12-05', {
          '2026-11-30': done,
          '2026-12-01': RoutineOutcome.missed,
          '2026-12-02': done,
        }),
        2 / 3,
      );
    });

    test('null when nothing was due', () {
      expect(
        rate(daily(), '2026-12-05', '2026-12-05', '2026-12-05', {}),
        isNull,
      );
      expect(
        rate(
          daily(),
          '2026-11-30',
          '2026-12-01',
          '2026-12-05',
          {},
          pauses: [PauseSpan(d('2026-11-30'), d('2026-12-01'))],
        ),
        isNull,
      );
      expect(
        rate(
          daily(),
          '2026-11-30',
          '2026-11-30',
          '2026-12-05',
          {},
          locked: {d('2026-11-30')},
        ),
        isNull,
      );
      expect(
        rate(
          daily(start: '2026-12-10'),
          '2026-11-30',
          '2026-12-05',
          '2026-12-05',
          {},
        ),
        isNull,
      );
    });

    test('times_per_week: done (capped) over the weekly target', () {
      final byDay = {
        ...run('2026-11-02', '2026-11-04'), // 3 done, target 2: counts 2
        ...run('2026-11-09', '2026-11-09'), // 1 of 2
      };
      expect(
        rate(perWeek(2), '2026-11-02', '2026-11-15', '2026-11-30', byDay),
        3 / 4,
      );
      // An unfinished week is left out.
      expect(
        rate(perWeek(2), '2026-11-02', '2026-11-15', '2026-11-12', byDay),
        2 / 2,
      );
      expect(
        rate(perWeek(2), '2026-11-02', '2026-11-15', '2026-11-01', byDay),
        isNull,
      );
    });

    test(
      'times_per_week: weeks outside the range or not counted are skipped',
      () {
        // Range starts mid-week: days before it are ignored.
        expect(
          rate(
            perWeek(1),
            '2026-11-04',
            '2026-11-08',
            '2026-11-30',
            run('2026-11-02', '2026-11-03'),
          ),
          0.0,
        );
        // A week fully before the routine starts has nothing that counts.
        expect(
          rate(
            perWeek(1, start: '2026-11-16'),
            '2026-11-02',
            '2026-11-08',
            '2026-11-30',
            {},
          ),
          isNull,
        );
      },
    );
  });
}
