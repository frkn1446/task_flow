import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';
import 'package:task_flow/features/routines/presentation/routine_actions.dart';
import 'package:task_flow/features/routines/presentation/run/workout_history_sheet.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The ⋯ menu of the page of a stepped routine (DNT-36): everything that is
/// not Tamam, the timer or Atla, named after what it acts on. Without an
/// [open] timer there is nothing to leave or to make longer; [started] says
/// whether there is something to start over. [exercise] is the current step
/// of a workout.
Future<void> showRunMenu(
  BuildContext context,
  WidgetRef ref, {
  required Routine routine,
  required LogicalDate day,
  required TimerRecord? open,
  required bool started,
  required VoidCallback onExtra,
  VoidCallback? onDuration,
  RoutineStep? exercise,
  VoidCallback? onAddSet,
}) {
  final l10n = AppLocalizations.of(context);
  final timer = ref.read(timerActionsProvider);
  RowMenuItem item(String label, VoidCallback onTap) =>
      (label: label, onTap: onTap, destructive: false);
  return showRowMenu(
    context,
    title: routine.title,
    items: [
      if (exercise != null) ...[
        if (onAddSet != null) item(l10n.workoutAddSet, onAddSet),
        item(
          l10n.workoutHistory,
          () => unawaited(
            showWorkoutHistorySheet(
              context,
              stepId: exercise.id,
              name: exercise.title,
            ),
          ),
        ),
      ],
      item(
        l10n.runMenuFinish,
        () => unawaited(
          open == null
              ? completeRoutine(context, ref, routine, day)
              : timer.finish(context, open),
        ),
      ),
      if (open != null)
        item(l10n.runMenuLeave, () => unawaited(timer.leave(context, open))),
      if (open != null || started)
        item(
          l10n.runMenuRestart,
          () => unawaited(
            timer.restart(context, TimerTargetType.routine, routine.id),
          ),
        ),
      if (open != null)
        item(
          l10n.actionPlusFive,
          () => unawaited(ref.read(timerServiceProvider).plusFive(open.id)),
        ),
      if (onDuration != null) item(l10n.runChangeDuration, onDuration),
      item(l10n.runAddStep, onExtra),
    ],
  );
}
