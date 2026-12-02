import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/features/routines/domain/routine_log.dart';
import 'package:task_flow/features/routines/domain/routine_run.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';

RoutineStep step(String id, {int? seconds, int mask = allWeekdaysMask}) =>
    RoutineStep(
      id: id,
      routineId: 'r',
      title: 'Adım $id',
      sortKey: id,
      durationSec: seconds,
      weekdayMask: mask,
    );

void main() {
  final steps = [step('a', seconds: 60), step('b'), step('c', mask: 1)];

  test('the run holds the steps of the weekday, then the extras', () {
    final run = buildRunSteps(
      steps,
      const StepProgress(
        extras: [ExtraStep(id: 'x', title: 'Ekstra', durationSec: 30)],
        durations: {'a': 90, 'x': 45},
      ),
      weekday: 2, // Tuesday: step c is Monday only
    );
    expect(run.map((s) => s.id), ['a', 'b', 'x']);
    expect(run.first.durationSec, 90);
    expect(run[1].durationSec, isNull);
    expect(run.last.isExtra, isTrue);
    expect(run.last.durationSec, 45);
    final monday = buildRunSteps(steps, StepProgress.empty, weekday: 1);
    expect(monday.map((s) => s.id), ['a', 'b', 'c']);
    expect(monday.first.durationSec, 60);
  });

  test('done and skipped steps leave the remaining list', () {
    final run = buildRunSteps(steps, StepProgress.empty, weekday: 1);
    var progress = StepProgress.empty;
    expect(remainingSteps(run, progress).map((s) => s.id), ['a', 'b', 'c']);
    progress = withDone(progress, 'a');
    progress = withSkipped(progress, 'b');
    expect(remainingSteps(run, progress).map((s) => s.id), ['c']);
    expect(isRunFinished(run, progress), isFalse);
    progress = withDone(progress, 'c');
    expect(isRunFinished(run, progress), isTrue);
  });

  test('a step changes sides when done after skipped and vice versa', () {
    var progress = withSkipped(StepProgress.empty, 'a');
    progress = withDone(progress, 'a');
    expect(progress.done, ['a']);
    expect(progress.skipped, isEmpty);
    progress = withSkipped(progress, 'a');
    expect(progress.done, isEmpty);
    expect(progress.skipped, ['a']);
    // Doing the same twice does not duplicate.
    expect(withDone(withDone(progress, 'a'), 'a').done, ['a']);
    expect(withSkipped(progress, 'a').skipped, ['a']);
  });

  test('duration and extra changes keep the rest', () {
    var progress = withDuration(StepProgress.empty, 'a', 120);
    progress = withDuration(progress, 'b', 30);
    progress = withExtra(progress, const ExtraStep(id: 'x', title: 'X'));
    expect(progress.durations, {'a': 120, 'b': 30});
    expect(progress.extras.single.id, 'x');
    expect(withDuration(progress, 'a', 10).durations['a'], 10);
  });

  test('a run without steps is finished; position counts from 1', () {
    expect(isRunFinished(const [], StepProgress.empty), isTrue);
    final run = buildRunSteps(steps, StepProgress.empty, weekday: 1);
    final position = runPosition(run, run[1]);
    expect(position.position, 2);
    expect(position.total, 3);
  });
}
