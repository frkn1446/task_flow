import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/today_builder/today_builder.dart';
import 'package:task_flow/features/today/domain/today_data.dart';

void main() {
  group('TodayData', () {
    test('is empty only without any section', () {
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
