import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/budget/budget.dart';

void main() {
  group('available minutes (ENGINES §5)', () {
    test('override, then partial lock, then the weekday setting', () {
      expect(
        availableMinutes(weekdaySetting: 480, override: 180, partialLock: 240),
        180,
      );
      expect(availableMinutes(weekdaySetting: 480, partialLock: 240), 240);
      expect(availableMinutes(weekdaySetting: 480), 480);
    });

    test('a full lock leaves nothing, whatever else is set', () {
      expect(
        availableMinutes(weekdaySetting: 480, override: 60, fullyLocked: true),
        0,
      );
    });

    test('wake mode uses the window length instead of the weekday', () {
      const wake = WakeWindow(startMinute: 7 * 60, endMinute: 23 * 60);
      expect(wake.length, 960);
      expect(availableMinutes(weekdaySetting: 480, wake: wake), 960);
      expect(
        availableMinutes(weekdaySetting: 480, wake: wake, override: 90),
        90,
      );
      final start = int.parse('600');
      expect(WakeWindow(startMinute: start, endMinute: 500).length, 0);
    });

    test('never negative', () {
      expect(availableMinutes(weekdaySetting: -5), 0);
    });
  });

  group('budget numbers', () {
    const routine = BudgetItem(minutes: 20, isRoutine: true, isOpen: true);

    BudgetResult run(
      List<BudgetItem> items, {
      int available = 480,
      int used = 0,
      WakeWindow? wake,
      int? now,
    }) => computeBudget(
      available: available,
      items: items,
      defaultMinutes: 25,
      usedMinutes: used,
      wake: wake,
      nowMinute: now,
    );

    test('routines and jobs add up, free is what is left of A', () {
      final r = run([
        routine,
        const BudgetItem(minutes: 60, isRoutine: false, isOpen: true),
        const BudgetItem(minutes: 30, isRoutine: false, isOpen: false),
      ]);
      expect(r.routines, 20);
      expect(r.jobs, 90);
      expect(r.planned, 110);
      expect(r.free, 370);
      expect(r.remainingWork, 80); // closed work is not left
      expect(r.remainingTime, 480);
      expect(r.overPlanned, isFalse);
      expect(r.mayNotFinish, isFalse);
    });

    test('an item without an estimate takes the default', () {
      final r = run([
        const BudgetItem(minutes: null, isRoutine: false, isOpen: true),
        const BudgetItem(minutes: null, isRoutine: true, isOpen: true),
      ]);
      expect(r.jobs, 25);
      expect(r.routines, 25);
    });

    test('closing a check item either way takes it out of the work left', () {
      // Both buttons end in the same state: closed (DECISIONS X5).
      const open = BudgetItem(minutes: 5, isRoutine: true, isOpen: true);
      const closed = BudgetItem(minutes: 5, isRoutine: true, isOpen: false);
      expect(run([open]).remainingWork, 5);
      expect(run([closed]).remainingWork, 0);
      expect(run([closed]).routines, 5); // still planned
    });

    test('over-planning gives a negative free time and the warning', () {
      final r = run([
        const BudgetItem(minutes: 100, isRoutine: false, isOpen: true),
      ], available: 60);
      expect(r.free, -40);
      expect(r.overPlanned, isTrue);
    });

    test('used time lowers the remaining time; too much work may not fit', () {
      final r = run(
        [const BudgetItem(minutes: 200, isRoutine: false, isOpen: true)],
        available: 300,
        used: 150,
      );
      expect(r.remainingTime, 150);
      expect(r.mayNotFinish, isTrue);
      expect(r.overPlanned, isFalse);
    });

    test('no time at all (locked day)', () {
      final r = run(const [], available: 0);
      expect(r.free, 0);
      expect(r.remainingTime, 0);
      expect(r.mayNotFinish, isFalse);
    });

    test('wake mode: the remaining time is the rest of the window', () {
      const wake = WakeWindow(startMinute: 7 * 60, endMinute: 23 * 60);
      // 20:00 with 2 hours used out of 16: the window has 3 h left.
      var r = run(
        const [],
        available: 960,
        used: 120,
        wake: wake,
        now: 20 * 60,
      );
      expect(r.remainingTime, 180);
      // Early in the day the used time is the tighter limit.
      r = run(const [], available: 960, used: 600, wake: wake, now: 8 * 60);
      expect(r.remainingTime, 360);
      // Before the window starts it counts from the start.
      r = run(const [], available: 960, wake: wake, now: 5 * 60);
      expect(r.remainingTime, 960);
      // After the window nothing is left.
      r = run(const [], available: 960, wake: wake, now: 23 * 60 + 30);
      expect(r.remainingTime, 0);
    });
  });
}
