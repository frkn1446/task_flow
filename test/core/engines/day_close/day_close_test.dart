import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/day_close/day_close.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';

LogicalDate d(String text) => LogicalDate.parse(text);

final LogicalDate today = d('2026-12-02'); // Wednesday

CloseRoutine routine(
  String id, {
  RecurrenceRule rule = const RecurrenceRule.daily(),
  bool active = true,
  bool carry = false,
  Map<LogicalDate, RoutineOutcome> logs = const {},
  List<PauseSpan> pauses = const [],
  String start = '2026-11-01',
}) => CloseRoutine(
  id: id,
  active: active,
  logs: logs,
  pauses: pauses,
  schedule: RoutineSchedule(rule: rule, startDate: d(start), carryOver: carry),
);

void main() {
  group('daysToClose', () {
    test('lists the open past days, oldest first, never today', () {
      expect(daysToClose(today: today, earliest: d('2026-11-29')), [
        d('2026-11-29'),
        d('2026-11-30'),
        d('2026-12-01'),
      ]);
    });

    test('days already closed are left out', () {
      expect(
        daysToClose(
          today: today,
          earliest: d('2026-11-29'),
          closedDays: {d('2026-11-30')},
        ),
        [d('2026-11-29'), d('2026-12-01')],
      );
    });

    test('nothing to close when the earliest day is today or later', () {
      expect(daysToClose(today: today, earliest: today), isEmpty);
      expect(daysToClose(today: today, earliest: d('2026-12-09')), isEmpty);
    });

    test('goes back at most $maxCloseLookbackDays days', () {
      final days = daysToClose(today: today, earliest: d('2020-01-01'));
      expect(days, hasLength(maxCloseLookbackDays));
      expect(days.first, today.addDays(-maxCloseLookbackDays));
      expect(days.last, d('2026-12-01'));
    });

    test('spans a month and year end', () {
      final days = daysToClose(
        today: d('2027-01-02'),
        earliest: d('2026-12-30'),
      );
      expect(days, [d('2026-12-30'), d('2026-12-31'), d('2027-01-01')]);
    });
  });

  group('missedToWrite', () {
    final days = [d('2026-11-30'), d('2026-12-01')];

    test('a due day without a result becomes missed', () {
      expect(missedToWrite(days: days, routines: [routine('r')]), [
        MissedEntry('r', d('2026-11-30')),
        MissedEntry('r', d('2026-12-01')),
      ]);
    });

    test('days with any result are not touched', () {
      expect(
        missedToWrite(
          days: days,
          routines: [
            routine(
              'r',
              logs: {
                d('2026-11-30'): RoutineOutcome.done,
                d('2026-12-01'): RoutineOutcome.skipped,
              },
            ),
          ],
        ),
        isEmpty,
      );
    });

    test('only days the rule schedules count', () {
      // Monday and Tuesday are in range, the routine is for Mondays.
      expect(
        missedToWrite(
          days: days,
          routines: [
            routine('r', rule: RecurrenceRule.weekly([1])),
          ],
        ),
        [MissedEntry('r', d('2026-11-30'))],
      );
    });

    test('carry-over routines stay open', () {
      expect(
        missedToWrite(days: days, routines: [routine('r', carry: true)]),
        isEmpty,
      );
    });

    test('times-per-week routines have no fixed day to miss', () {
      expect(
        missedToWrite(
          days: days,
          routines: [routine('r', rule: RecurrenceRule.timesPerWeek(3))],
        ),
        isEmpty,
      );
    });

    test('switched-off routines are skipped', () {
      expect(
        missedToWrite(days: days, routines: [routine('r', active: false)]),
        isEmpty,
      );
    });

    test('paused and locked days are neutral', () {
      expect(
        missedToWrite(
          days: days,
          routines: [
            routine(
              'paused',
              pauses: [PauseSpan(d('2026-11-30'), d('2026-11-30'))],
            ),
          ],
          lockedDays: {d('2026-12-01')},
        ),
        isEmpty,
      );
    });

    test('a routine not started yet or already ended has nothing missed', () {
      expect(
        missedToWrite(
          days: days,
          routines: [routine('future', start: '2026-12-01')],
        ),
        [MissedEntry('future', d('2026-12-01'))],
      );
    });

    test('several routines and days come out day by day', () {
      final entries = missedToWrite(
        days: days,
        routines: [routine('a'), routine('b')],
      );
      expect(entries.map((e) => '${e.routineId}${e.date.day}'), [
        'a30',
        'b30',
        'a1',
        'b1',
      ]);
    });

    test('running again after writing the results gives nothing', () {
      final first = missedToWrite(days: days, routines: [routine('r')]);
      final logs = {for (final e in first) e.date: RoutineOutcome.missed};
      expect(
        missedToWrite(
          days: days,
          routines: [routine('r', logs: logs)],
        ),
        isEmpty,
      );
    });

    test('a pause set backwards over the days leaves them neutral', () {
      // The pause now covers both days, so nothing is written even though
      // the days were never closed.
      expect(
        missedToWrite(
          days: days,
          routines: [
            routine('r', pauses: [PauseSpan(d('2026-11-29'), today)]),
          ],
        ),
        isEmpty,
      );
    });

    test('no days, no entries', () {
      expect(missedToWrite(days: const [], routines: [routine('r')]), isEmpty);
    });

    test('entries compare by routine and day', () {
      expect(MissedEntry('r', today) == MissedEntry('r', today), isTrue);
      expect(MissedEntry('r', today) == MissedEntry('x', today), isFalse);
      expect(
        MissedEntry('r', today).hashCode,
        MissedEntry('r', today).hashCode,
      );
      expect(MissedEntry('r', today).toString(), contains('r'));
    });
  });

  group('carryOverTaskIds', () {
    CarryTask t(String id, String? planned, {bool open = true}) => CarryTask(
      id: id,
      sortKey: id,
      plannedDate: planned == null ? null : d(planned),
      open: open,
    );

    test('open tasks planned before today, oldest plan first', () {
      expect(
        carryOverTaskIds([
          t('c', '2026-12-01'),
          t('a', '2026-11-28'),
          t('b', '2026-12-01'),
          t('today', '2026-12-02'),
          t('future', '2026-12-05'),
          t('unplanned', null),
          t('closed', '2026-11-30', open: false),
        ], today),
        ['a', 'b', 'c'],
      );
    });

    test('nothing left over', () {
      expect(carryOverTaskIds(const [], today), isEmpty);
    });
  });

  group('resolveCarry', () {
    test('Devret plans the task for today without counting a postponement', () {
      expect(
        resolveCarry(CarryChoice.carry, today: today),
        CarryResult(today, 0),
      );
    });

    test('Ertele plans the chosen day and counts it', () {
      expect(
        resolveCarry(
          CarryChoice.postpone,
          today: today,
          postponeTo: d('2026-12-09'),
        ),
        CarryResult(d('2026-12-09'), 1),
      );
      // Without a day: tomorrow.
      expect(
        resolveCarry(CarryChoice.postpone, today: today),
        CarryResult(d('2026-12-03'), 1),
      );
    });

    test('Bırak removes the planned day', () {
      expect(
        resolveCarry(CarryChoice.drop, today: today),
        const CarryResult(null, 0),
      );
    });

    test('results compare by value', () {
      expect(CarryResult(today, 1), CarryResult(today, 1));
      expect(CarryResult(today, 1) == CarryResult(today, 0), isFalse);
      expect(CarryResult(today, 1).hashCode, CarryResult(today, 1).hashCode);
      expect(CarryResult(today, 1).toString(), contains('1'));
    });
  });
}
