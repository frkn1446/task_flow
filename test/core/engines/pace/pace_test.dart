import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';
import 'package:task_flow/core/engines/pace/pace.dart';

void main() {
  LogicalDate d(int day) => LogicalDate(2026, 12, day);

  PaceResult run({
    double total = 30,
    int today = 1,
    int deadline = 10,
    int start = 1,
    List<PaceLog> logs = const [],
    List<LockedRange> locks = const [],
    double? perUnit,
  }) => computePace(
    total: total,
    start: d(start),
    deadline: d(deadline),
    today: d(today),
    logs: logs,
    locks: locks,
    minutesPerUnit: perUnit,
  );

  test('30 pages in 10 days is 3 a day', () {
    final r = run();
    expect(r.availableDays, 10);
    expect(r.todayQuota, 3);
    expect(r.status, PaceStatus.onTrack);
    expect(r.quotaMet, isFalse);
  });

  test('two locked days: 30 over 8 days is 4 a day', () {
    final r = run(
      locks: [LockedRange(start: d(5), end: d(6), full: true)],
    );
    expect(r.availableDays, 8);
    expect(r.todayQuota, 4);
  });

  test('a reduced day counts half', () {
    final r = run(
      locks: [
        LockedRange(start: d(2), end: d(3), full: false, availableMin: 60),
      ],
    );
    expect(r.availableDays, 9);
  });

  test('the quota stays fixed during the day and moves with progress', () {
    final morning = run(today: 4, logs: [PaceLog(date: d(2), amount: 6)]);
    final evening = run(
      today: 4,
      logs: [
        PaceLog(date: d(2), amount: 6),
        PaceLog(date: d(4), amount: 3),
      ],
    );
    expect(morning.todayQuota, 4); // 24 left over 7 days
    expect(evening.todayQuota, morning.todayQuota);
    expect(evening.todayDone, 3);
    expect(evening.quotaMet, isFalse);
    final next = run(
      today: 5,
      logs: [
        PaceLog(date: d(2), amount: 6),
        PaceLog(date: d(4), amount: 3),
      ],
    );
    expect(next.todayQuota, 4); // 21 left over 6 days → ceil(3.5)
  });

  test('a quota met today', () {
    final r = run(logs: [PaceLog(date: d(1), amount: 3)]);
    expect(r.quotaMet, isTrue);
  });

  test('on the last day everything left is the quota', () {
    final r = run(today: 10, logs: [PaceLog(date: d(3), amount: 20)]);
    expect(r.availableDays, 1);
    expect(r.todayQuota, 10);
  });

  test('a goal passed gives no quota and done status', () {
    final r = run(logs: [PaceLog(date: d(1), amount: 35)]);
    expect(r.remaining, 0);
    expect(r.status, PaceStatus.done);
    final later = run(today: 3, logs: [PaceLog(date: d(1), amount: 35)]);
    expect(later.todayQuota, 0);
  });

  test('after the deadline with work left: overdue, quota is all of it', () {
    final r = run(today: 12, logs: [PaceLog(date: d(2), amount: 10)]);
    expect(r.status, PaceStatus.overdue);
    expect(r.availableDays, 0);
    expect(r.todayQuota, 20);
  });

  test('ahead, on track and behind against the straight line', () {
    // Day 6 of 10: 5/9 of the way → expected 16.7 of 30; tolerance 3.
    expect(
      run(today: 6, logs: [PaceLog(date: d(2), amount: 22)]).status,
      PaceStatus.ahead,
    );
    expect(
      run(today: 6, logs: [PaceLog(date: d(2), amount: 17)]).status,
      PaceStatus.onTrack,
    );
    expect(
      run(today: 6, logs: [PaceLog(date: d(2), amount: 5)]).status,
      PaceStatus.behind,
    );
  });

  test('start and deadline on the same day', () {
    final r = run(start: 5, today: 5, deadline: 5);
    expect(r.todayQuota, 30);
  });

  test('a deadline on a full lock is flagged', () {
    final locks = [LockedRange(start: d(10), end: d(10), full: true)];
    expect(run(locks: locks).deadlineLocked, isTrue);
    expect(run().deadlineLocked, isFalse);
  });

  group('learning the time per unit', () {
    test('needs three samples', () {
      expect(learnMinutesPerUnit([(minutes: 10, amount: 2)]), isNull);
      expect(
        learnMinutesPerUnit([
          (minutes: 10, amount: 2),
          (minutes: 10, amount: 2),
          (minutes: 0, amount: 0),
        ]),
        isNull,
      );
    });

    test('total minutes over total amount', () {
      final v = learnMinutesPerUnit([
        (minutes: 30, amount: 3),
        (minutes: 20, amount: 2),
        (minutes: 50, amount: 5),
      ]);
      expect(v, 10);
    });

    test('the estimate multiplies the quota', () {
      final r = run(perUnit: 7.5);
      expect(r.todayEstimateMin, 23); // 3 × 7.5 = 22.5 → 23
      expect(run().todayEstimateMin, isNull);
    });
  });
}
