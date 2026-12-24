import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/timer/data/work_service.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Runs [action]; when it changed something, says [message] with "Geri al"
/// that puts everything back, an open timer included (DNT-34).
Future<void> _run(
  WidgetRef ref,
  String what,
  Future<WorkChange> Function(WorkService work) action, {
  String? message,
}) async {
  // Read first: the row may be gone when the action is done.
  final undo = ref.read(undoSnackbarServiceProvider);
  final logger = ref.read(appLoggerProvider);
  final work = ref.read(workServiceProvider);
  try {
    final change = await action(work);
    if (message != null) await undo.show(message, onUndo: change.undo);
  } on Object catch (error, stack) {
    logger.error('routines', what, error: error, stackTrace: stack);
  }
}

/// "Tamamla".
Future<void> completeRoutine(
  BuildContext context,
  WidgetRef ref,
  Routine routine,
  LogicalDate day,
) => _run(
  ref,
  'Completing routine ${routine.id} failed',
  (work) => work.closeRoutines({routine.id}, day, RoutineOutcome.done),
  message: AppLocalizations.of(context).routineMarkedDone(routine.title),
);

/// "Bugün atla" for one routine, "Kalanları atla" for several: one step,
/// one "Geri al".
Future<void> skipRoutines(
  BuildContext context,
  WidgetRef ref,
  List<Routine> routines,
  LogicalDate day,
) {
  final l10n = AppLocalizations.of(context);
  return _run(
    ref,
    'Skipping ${routines.length} routine(s) failed',
    (work) => work.skipRoutines({for (final r in routines) r.id}, day),
    message: routines.length == 1
        ? l10n.routineMarkedSkipped(routines.single.title)
        : l10n.routinesSkippedAll(routines.length),
  );
}

/// Takes the result of [day] back so the routine is open again; a stepped
/// one goes on where it was.
Future<void> reopenRoutine(WidgetRef ref, Routine routine, LogicalDate day) =>
    _run(
      ref,
      'Reopening routine ${routine.id} failed',
      (work) => work.reopenRoutine(routine.id, day),
    );

/// "Sil": to the trash.
Future<void> deleteRoutine(
  BuildContext context,
  WidgetRef ref,
  Routine routine,
) => _run(
  ref,
  'Deleting routine ${routine.id} failed',
  (work) => work.deleteRoutine(routine.id),
  message: AppLocalizations.of(context).routineDeleted,
);
