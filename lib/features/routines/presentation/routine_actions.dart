import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Records [outcome] for [routine] on [day] and offers "Geri al" that puts
/// the day back as it was, its open timer included (DNT-34). A check item
/// closes the same way with "Yaptım" and "Gerek yok" (DECISIONS X5).
Future<void> markRoutine(
  BuildContext context,
  WidgetRef ref,
  Routine routine,
  LogicalDate day,
  RoutineOutcome outcome,
) => closeRoutines(context, ref, [routine], day, outcome);

/// [markRoutine] for several routines in one step with one "Geri al".
Future<void> closeRoutines(
  BuildContext context,
  WidgetRef ref,
  List<Routine> routines,
  LogicalDate day,
  RoutineOutcome outcome,
) async {
  final l10n = AppLocalizations.of(context);
  final undo = ref.read(undoSnackbarServiceProvider);
  final logger = ref.read(appLoggerProvider);
  try {
    final change = await ref
        .read(workServiceProvider)
        .closeRoutines({for (final r in routines) r.id}, day, outcome);
    final title = routines.first.title;
    final message = routines.length > 1
        ? l10n.routinesSkippedAll(routines.length)
        : switch (outcome) {
            RoutineOutcome.notNeeded => l10n.routineMarkedNotNeeded(title),
            RoutineOutcome.skipped => l10n.routineMarkedSkipped(title),
            _ => l10n.routineMarkedDone(title),
          };
    await undo.show(message, onUndo: change.undo);
  } on Object catch (error, stack) {
    logger.error(
      'routines',
      'Closing ${routines.length} routine(s) failed',
      error: error,
      stackTrace: stack,
    );
  }
}

/// Takes the result of [day] back so the routine is open again; a stepped
/// one goes on where it was.
Future<void> reopenRoutine(
  WidgetRef ref,
  Routine routine,
  LogicalDate day,
) async {
  final logger = ref.read(appLoggerProvider);
  try {
    await ref.read(workServiceProvider).reopenRoutine(routine.id, day);
  } on Object catch (error, stack) {
    logger.error(
      'routines',
      'Reopening routine ${routine.id} failed',
      error: error,
      stackTrace: stack,
    );
  }
}
