import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/features/routines/domain/routine_log.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';

/// Where the unfinished run of a routine on a day is kept (`ui_state`, per
/// device).
String routineRunKey(String routineId, LogicalDate day) =>
    'routine_run:$routineId:${day.toIso()}';

/// One step of a run: a step of the routine or a one-off extra.
final class RunStep {
  const new({
    required this.id,
    required this.title,
    this.durationSec,
    this.isExtra = false,
  });

  final String id;
  final String title;

  /// Seconds; `null` = no time limit.
  final int? durationSec;

  /// Added for this run only.
  final bool isExtra;
}

/// The steps of today's run in order (ROADMAP 1.5.5): the routine's steps
/// that apply on [weekday] (a workout day's program), with the lengths
/// changed for this run, followed by the extras added during it.
List<RunStep> buildRunSteps(
  List<RoutineStep> steps,
  StepProgress progress, {
  required int weekday,
}) => [
  for (final step in steps)
    if (step.appliesOn(weekday))
      RunStep(
        id: step.id,
        title: step.title,
        durationSec: progress.durations[step.id] ?? step.durationSec,
      ),
  for (final extra in progress.extras)
    RunStep(
      id: extra.id,
      title: extra.title,
      durationSec: progress.durations[extra.id] ?? extra.durationSec,
      isExtra: true,
    ),
];

/// The steps not done or skipped yet, in order.
List<RunStep> remainingSteps(List<RunStep> run, StepProgress progress) => [
  for (final step in run)
    if (!progress.done.contains(step.id) && !progress.skipped.contains(step.id))
      step,
];

/// Whether every step is done or skipped (a run without steps is finished).
bool isRunFinished(List<RunStep> run, StepProgress progress) =>
    remainingSteps(run, progress).isEmpty;

/// Milliseconds spent on the current step: what was worked since it began.
/// Never negative, also when a session was edited or thrown away.
int stepElapsedMs(StepProgress progress, int workedMs) =>
    workedMs > progress.markMs ? workedMs - progress.markMs : 0;

/// Moves a run whose steps change by themselves on to where [workedMs] puts
/// it: every step whose time is up is done and the next one begins at that
/// instant, so a run that was left alone catches up exactly. A step without
/// a length waits for the user.
StepProgress advanceRun(
  List<RunStep> run,
  StepProgress progress, {
  required int workedMs,
}) {
  var at = progress;
  for (final step in remainingSteps(run, progress)) {
    final length = step.durationSec;
    if (length == null || stepElapsedMs(at, workedMs) < length * 1000) break;
    at = withDone(at, step.id, workedMs: at.markMs + length * 1000);
  }
  return at;
}

/// [progress] with [stepId] done; the next step begins at [workedMs].
StepProgress withDone(
  StepProgress progress,
  String stepId, {
  int workedMs = 0,
}) => progress.copyWith(
  markMs: workedMs,
  done: [...progress.done.where((id) => id != stepId), stepId],
  skipped: [...progress.skipped.where((id) => id != stepId)],
);

/// [progress] with [stepId] skipped.
StepProgress withSkipped(
  StepProgress progress,
  String stepId, {
  int workedMs = 0,
}) => progress.copyWith(
  markMs: workedMs,
  skipped: [...progress.skipped.where((id) => id != stepId), stepId],
  done: [...progress.done.where((id) => id != stepId)],
);

/// [progress] with the length of [stepId] set to [seconds] for this run.
StepProgress withDuration(StepProgress progress, String stepId, int seconds) =>
    progress.copyWith(durations: {...progress.durations, stepId: seconds});

/// [progress] with a one-off step added after the others.
StepProgress withExtra(StepProgress progress, ExtraStep extra) =>
    progress.copyWith(extras: [...progress.extras, extra]);

/// The index (from 1) of [step] among the steps of the run, and the total,
/// for "3/6".
({int position, int total}) runPosition(List<RunStep> run, RunStep step) =>
    (position: run.indexWhere((s) => s.id == step.id) + 1, total: run.length);
