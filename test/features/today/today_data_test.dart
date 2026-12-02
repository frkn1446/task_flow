import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/today_builder/today_builder.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/today/domain/today_data.dart';

Task task(String id, int? minutes) => Task(
  id: id,
  title: id,
  sortKey: id,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  estimateMin: minutes,
);

void main() {
  group('plannedMinutes (ROADMAP 1.7.7)', () {
    const view = TodayView(
      routines: [
        TodayRoutineGroup(DaySection.morning, [
          TodayRoutineItem(routineId: 'r1', kind: TodayRoutineKind.chain),
          TodayRoutineItem(routineId: 'r2', kind: TodayRoutineKind.single),
        ]),
      ],
      checks: [TodayRoutineItem(routineId: 'c1', kind: TodayRoutineKind.check)],
      projects: [
        TodayProjectBlock(
          projectId: 'p',
          taskIds: ['t1', 't2'],
          dimmedIds: ['t3'],
          hiddenCount: 0,
          progress: 0,
          remainingMinutes: 0,
        ),
      ],
      inbox: ['t4', 'gone'],
      overdue: {},
      completed: [],
      ifTimeAllows: TodayIfTimeAllows(taskIds: ['t5'], planComplete: false),
    );
    final tasks = {
      't1': task('t1', 30),
      't2': task('t2', null),
      't3': task('t3', 100),
      't4': task('t4', 15),
      't5': task('t5', 200),
    };

    test('adds the estimates of what is open and planned', () {
      expect(
        plannedMinutes(view, tasks, {'r1': 20, 'c1': 1}),
        // t1 30 + t2 0 + t4 15 + r1 20 + c1 1; faded, pool and unknown
        // items and routines without minutes count nothing.
        66,
      );
    });

    test('an empty day plans nothing', () {
      const empty = TodayView(
        routines: [],
        checks: [],
        projects: [],
        inbox: [],
        overdue: {},
        completed: [],
        ifTimeAllows: TodayIfTimeAllows(taskIds: [], planComplete: true),
      );
      expect(plannedMinutes(empty, const {}, const {}), 0);
    });

    test('TodayData is empty only without any section', () {
      TodayView viewWith({
        List<String> inbox = const [],
        List<TodayCompleted> completed = const [],
        List<String> pool = const [],
      }) => TodayView(
        routines: const [],
        checks: const [],
        projects: const [],
        inbox: inbox,
        overdue: const {},
        completed: completed,
        ifTimeAllows: TodayIfTimeAllows(taskIds: pool, planComplete: true),
      );
      TodayData data(TodayView view) => TodayData(
        view: view,
        tasks: const {},
        projects: const {},
        routines: const {},
        today: LogicalDate(2026, 12, 1),
      );
      expect(data(viewWith()).isEmpty, isTrue);
      expect(data(viewWith(inbox: ['a'])).isEmpty, isFalse);
      expect(
        data(viewWith(completed: [const TodayCompleted(taskId: 'a')])).isEmpty,
        isFalse,
      );
      expect(data(viewWith(pool: ['a'])).isEmpty, isFalse);
    });
  });
}
