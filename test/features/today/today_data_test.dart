import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/today_builder/today_builder.dart';
import 'package:task_flow/features/today/domain/today_data.dart';

void main() {
  group('TodayData', () {
    test('is empty only without any section', () {
      TodayView viewWith({
        List<String> tasks = const [],
        List<TodayNext> next = const [],
        List<TodayCompleted> completed = const [],
        List<List<String>> pools = const [],
      }) => TodayView(
        routines: const [],
        tasks: tasks,
        next: next,
        pools: pools,
        overdue: const {},
        completed: completed,
      );
      TodayData data(TodayView view) => TodayData(
        view: view,
        tasks: const {},
        projects: const {},
        routines: const {},
        today: LogicalDate(2026, 12, 1),
      );
      expect(data(viewWith()).isEmpty, isTrue);
      expect(data(viewWith(tasks: ['a'])).isEmpty, isFalse);
      expect(
        data(viewWith(completed: [const TodayCompleted(taskId: 'a')])).isEmpty,
        isFalse,
      );
      expect(
        data(viewWith(next: [const TodayNext(taskId: 'a')])).isEmpty,
        isFalse,
      );
      // Pool items only show in the suggestion.
      expect(
        data(
          viewWith(
            pools: [
              ['a'],
            ],
          ),
        ).isEmpty,
        isTrue,
      );
    });
  });
}
