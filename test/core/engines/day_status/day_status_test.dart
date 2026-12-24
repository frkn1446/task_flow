import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/budget/budget.dart';
import 'package:task_flow/core/engines/day_status/day_status.dart';
import 'package:task_flow/core/engines/today_builder/today_builder.dart';

TodayView _view({bool open = true, Set<String> overdue = const {}}) =>
    TodayView(
      routines: const [],
      tasks: open ? const ['t1'] : const [],
      next: const [TodayNext(projectId: 'p', taskId: 't2')],
      pools: const [],
      overdue: overdue,
      completed: const [],
    );

BudgetResult _budget({int work = 60, int time = 120}) => BudgetResult(
  routines: 0,
  jobs: work,
  untimed: 0,
  open: work == 0 ? 0 : 1,
  used: 0,
  remainingTime: time,
  nowMinute: 600,
  dayEndMinute: 600 + time,
);

void main() {
  group('dayStatus (C39)', () {
    test('open work that fits: open', () {
      expect(dayStatus(view: _view(), budget: _budget()), DayStatus.open);
    });

    test('everything of today closed: done', () {
      expect(
        dayStatus(view: _view(open: false), budget: _budget(work: 0)),
        DayStatus.done,
      );
    });

    test('an overdue task: tight, even when the work fits', () {
      expect(
        dayStatus(
          view: _view(overdue: {'t1'}),
          budget: _budget(),
        ),
        DayStatus.tight,
      );
    });

    test('work longer than the time left: tight', () {
      expect(
        dayStatus(view: _view(), budget: _budget(work: 121)),
        DayStatus.tight,
      );
    });

    test('work exactly as long as the time left still fits', () {
      expect(
        dayStatus(view: _view(), budget: _budget(work: 120)),
        DayStatus.open,
      );
    });

    test('no time left but nothing open: done', () {
      expect(
        dayStatus(view: _view(open: false), budget: _budget(work: 0, time: 0)),
        DayStatus.done,
      );
    });

    test('the names the widget reads', () {
      expect(DayStatus.values.map((s) => s.storageName), [
        'open',
        'done',
        'tight',
      ]);
    });
  });
}
