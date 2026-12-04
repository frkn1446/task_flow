import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/weekly/weekly.dart';

void main() {
  LogicalDate d(int day) => LogicalDate(2026, 11, day);

  test('on a Sunday the ending week is reviewed, else the last full week', () {
    final sunday = reviewedWeek(LogicalDate(2026, 12, 6));
    expect((sunday.start, sunday.end), (d(30), LogicalDate(2026, 12, 6)));
    final wednesday = reviewedWeek(LogicalDate(2026, 12, 2));
    expect((wednesday.start, wednesday.end), (d(23), d(29)));
    final monday = reviewedWeek(LogicalDate(2026, 11, 30));
    expect(monday.start, d(23));
    expect(monday.days.length, 7);
    expect(monday.contains(d(23)), isTrue);
    expect(monday.contains(d(29)), isTrue);
    expect(monday.contains(d(30)), isFalse);
    expect(monday.contains(d(22)), isFalse);
  });

  test('only the days of the week count', () {
    final week = reviewedWeek(LogicalDate(2026, 12, 2)); // 23..29 Nov
    final s = summarizeWeek(
      week: week,
      completedOn: [d(22), d(23), d(25), d(25), d(29), d(30)],
      focusByDay: {d(22): 99, d(23): 30, d(24): 45, d(29): 15, d(30): 99},
      routines: [
        (date: d(23), outcome: RoutineOutcome.done),
        (date: d(24), outcome: RoutineOutcome.done),
        (date: d(25), outcome: RoutineOutcome.skipped),
        (date: d(26), outcome: RoutineOutcome.missed),
        (date: d(27), outcome: RoutineOutcome.notNeeded),
        (date: d(30), outcome: RoutineOutcome.done),
      ],
    );
    expect(s.completedTasks, 4);
    expect(s.focusMinutes, 90);
    expect(s.focusPerDay, [30, 45, 0, 0, 0, 0, 15]);
    expect((s.routinesDone, s.routinesTotal), (2, 4));
    expect(s.routineRate, 0.5);
  });

  test('an empty week has no rate', () {
    final s = summarizeWeek(
      week: reviewedWeek(LogicalDate(2026, 12, 2)),
      completedOn: const [],
      focusByDay: const {},
      routines: const [],
    );
    expect(s.completedTasks, 0);
    expect(s.routineRate, isNull);
    expect(s.focusPerDay, everyElement(0));
  });
}
