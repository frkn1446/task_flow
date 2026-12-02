import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_payload.dart';

/// Creates a routine and its steps from a template payload, starting on
/// [startDate] (ROADMAP 1.5.9). Steps of a kind without steps are ignored.
Future<Routine> createRoutineFromPayload(
  RoutineRepository repo,
  RoutinePayload payload, {
  required LogicalDate startDate,
}) async {
  final routine = await repo.create(
    title: payload.title,
    kind: payload.kind,
    startDate: startDate,
    rule: payload.rule,
    notes: payload.notes,
    emoji: payload.emoji,
    color: payload.color,
    estimateMin: payload.kind.hasSteps ? null : payload.estimateMin,
    priority: payload.priority,
    timeMode: payload.timeMode,
    dayPart: payload.dayPart,
    exactTime: payload.exactTime,
    advanceMode: payload.advanceMode,
    carryOver: payload.carryOver,
    continueOnLocked: payload.continueOnLocked,
    remind: payload.remind,
  );
  if (payload.kind.hasSteps) {
    for (final step in payload.steps) {
      await repo.addStep(
        routine.id,
        title: step.title,
        durationSec: step.durationSec,
        weekdayMask: step.weekdayMask,
        sets: step.sets,
        reps: step.reps,
        weight: step.weight,
        restSec: step.restSec,
      );
    }
  }
  return routine;
}
