import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/budget/budget.dart';

const _min = 60000;

BudgetItem _task(int? estimate, {int worked = 0, bool open = true}) =>
    BudgetItem(
      isRoutine: false,
      isOpen: open,
      estimateMin: estimate,
      workedMs: worked * _min,
    );

BudgetItem _routine(int? estimate, {int worked = 0, bool open = true}) =>
    BudgetItem(
      isRoutine: true,
      isOpen: open,
      estimateMin: estimate,
      workedMs: worked * _min,
    );

BudgetResult _at(
  int hour,
  int minute,
  List<BudgetItem> items, {
  int usedMin = 0,
  int? limit,
  int end = 23 * 60,
}) => computeBudget(
  items: items,
  nowMinute: hour * 60 + minute,
  dayEndMinute: end,
  usedMs: usedMin * _min,
  limitMinutes: limit,
);

String _clock(int minute) =>
    '${(minute ~/ 60 % 24).toString().padLeft(2, '0')}:'
    '${(minute % 60).toString().padLeft(2, '0')}';

void main() {
  /// The worked examples of ENGINES §5, as they stand there.
  group('ENGINES §5 examples', () {
    test('1. a plain day', () {
      final r = _at(19, 50, [_routine(40), _task(60)]);
      expect((r.routines, r.jobs, r.remainingWork), (40, 60, 100));
      expect(_clock(r.finishMinute), '21:30');
      expect(r.remainingTime, 190);
      expect(r.excess, 0);
    });

    test('2. worked time comes off, the end stays', () {
      final r = _at(20, 10, [_routine(40), _task(60, worked: 20)], usedMin: 20);
      expect((r.routines, r.jobs, r.remainingWork), (40, 40, 80));
      expect(_clock(r.finishMinute), '21:30');
      expect(r.used, 20);
    });

    test('3. a closed item leaves nothing, however short it was', () {
      final r = _at(20, 0, [
        _routine(40, worked: 5, open: false),
        _task(60),
      ], usedMin: 5);
      expect(r.remainingWork, 60);
      expect(_clock(r.finishMinute), '21:00');
    });

    test('4. an item worked too long counts as 0, not less', () {
      final r = _at(18, 0, [_task(30, worked: 45), _task(20)], usedMin: 45);
      expect(r.remainingWork, 20);
      expect(r.open, 2);
    });

    test('5. no length is made up', () {
      final r = _at(10, 0, [_task(null), _routine(null), _task(25)]);
      expect(r.remainingWork, 25);
      expect(r.untimed, 2);
      expect(_clock(r.finishMinute), '10:25');
    });

    test('6. past the end of the day', () {
      final r = _at(21, 40, [_task(90), _routine(30)]);
      expect(_clock(r.finishMinute), '23:40');
      expect(r.remainingTime, 80);
      expect(r.excess, 40);
      expect(r.mayNotFinish, isTrue);
    });

    test('7. a limit for today', () {
      final r = _at(9, 0, [_task(90)], limit: 120, usedMin: 50);
      expect(r.remainingTime, 70);
      expect(r.excess, 20);
    });

    test('8. a day that ends after midnight, seen at 00:30', () {
      final end = dayEndMinuteOf(60, dayStartMinutes: 240);
      expect(end, 25 * 60);
      final r = _at(24, 30, [_task(45)], end: end);
      expect(r.remainingTime, 30);
      expect(r.excess, 15);
      expect(_clock(r.finishMinute), '01:15');
    });

    test('9. a started minute still counts', () {
      const item = BudgetItem(
        isRoutine: false,
        isOpen: true,
        estimateMin: 10,
        workedMs: 90 * 1000,
      );
      expect(item.remainingMin, 9);
    });

    test('10. after the end of the day nothing is left', () {
      final r = _at(23, 30, [_task(10)]);
      expect(r.remainingTime, 0);
      expect(r.excess, 10);
    });
  });

  test('exactly full still fits, one minute later it does not', () {
    final full = _at(22, 0, [_task(60)]);
    expect(full.mayNotFinish, isFalse);
    expect(_at(22, 1, [_task(60)]).excess, 1);
  });

  group('when the day turns tight by itself', () {
    test('no work, or already too much', () {
      expect(tightFromMinute(_at(9, 0, [])), isNull);
      expect(tightFromMinute(_at(22, 30, [_task(60)])), 22 * 60 + 30);
    });

    test('nobody works: the last start that still fits', () {
      expect(tightFromMinute(_at(9, 0, [_task(60)])), 22 * 60 + 1);
      // A limit does not melt while nobody works.
      expect(
        tightFromMinute(_at(9, 0, [_task(60)], limit: 70), limitMinutes: 70),
        22 * 60 + 1,
      );
    });

    test('a running item alone never turns it', () {
      final r = _at(9, 0, [_task(60)]);
      expect(tightFromMinute(r, running: true, runningLeft: 60), isNull);
    });

    test('a running item: only the rest has to fit', () {
      final r = _at(9, 0, [_task(60), _task(30)]);
      expect(
        tightFromMinute(r, running: true, runningLeft: 60),
        22 * 60 + 30 + 1,
      );
    });

    test('a running timer uses up the limit', () {
      final r = _at(9, 0, [_task(60), _task(30)], usedMin: 20, limit: 130);
      // 110 left, 90 to do: 20 minutes over the estimate are fine.
      expect(
        tightFromMinute(r, limitMinutes: 130, running: true, runningLeft: 60),
        9 * 60 + 80 + 1,
      );
    });
  });

  test('the limit of a day', () {
    expect(dayLimit(), isNull);
    expect(dayLimit(partialLock: 240), 240);
    expect(dayLimit(override: 90, partialLock: 240), 90);
    expect(dayLimit(override: 90, fullyLocked: true), 0);
    expect(dayLimit(override: -5), 0);
  });

  test('the end of the day belongs to the day or to its night', () {
    expect(dayEndMinuteOf(23 * 60, dayStartMinutes: 240), 23 * 60);
    expect(dayEndMinuteOf(0, dayStartMinutes: 240), 24 * 60);
    expect(dayEndMinuteOf(240, dayStartMinutes: 240), 28 * 60);
  });

  test('broken numbers never make time', () {
    const back = BudgetItem(
      isRoutine: false,
      isOpen: true,
      estimateMin: 10,
      workedMs: -5 * _min,
    );
    expect(back.remainingMin, 10);
    final r = _at(9, 0, [back], usedMin: -30, limit: 60);
    expect(r.used, 0);
    expect(r.remainingTime, 60);
  });

  test('invariants over random days (fixed seed)', () {
    final random = Random(34);
    for (var round = 0; round < 500; round++) {
      final items = [
        for (var i = 0; i < random.nextInt(8); i++)
          BudgetItem(
            isRoutine: random.nextBool(),
            isOpen: random.nextInt(4) > 0,
            estimateMin: random.nextInt(5) == 0 ? null : random.nextInt(120),
            workedMs: random.nextInt(130) * _min + random.nextInt(_min),
          ),
      ];
      BudgetResult day(List<BudgetItem> items) => computeBudget(
        items: items,
        nowMinute: 240 + random.nextInt(24 * 60),
        dayEndMinute: 23 * 60,
        usedMs: random.nextInt(600) * _min,
        limitMinutes: random.nextBool() ? null : random.nextInt(600),
      );
      final r = day(items);
      expect(r.remainingWork, greaterThanOrEqualTo(0));
      expect(r.remainingTime, greaterThanOrEqualTo(0));
      expect(r.excess, greaterThanOrEqualTo(0));
      expect(r.remainingWork, r.routines + r.jobs);
      // Closing any item never makes more work.
      for (var i = 0; i < items.length; i++) {
        final closed = [...items]
          ..[i] = BudgetItem(
            isRoutine: items[i].isRoutine,
            isOpen: false,
            estimateMin: items[i].estimateMin,
            workedMs: items[i].workedMs,
          );
        expect(day(closed).remainingWork, lessThanOrEqualTo(r.remainingWork));
      }
    }
  });
}
