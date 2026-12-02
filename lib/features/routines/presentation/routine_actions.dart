import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Records [outcome] for [routine] on [day] and offers "Geri al" that puts
/// the day back as it was (ROADMAP 1.5.4, 1.5.6). A check item closes the
/// same way with "Yaptım" and "Gerek yok" (DECISIONS X5): only the stored
/// outcome differs, so later statistics can tell how often it was needed.
Future<void> markRoutine(
  BuildContext context,
  WidgetRef ref,
  Routine routine,
  LogicalDate day,
  RoutineOutcome outcome,
) async {
  final l10n = AppLocalizations.of(context);
  final logs = ref.read(routineLogRepositoryProvider);
  final undo = ref.read(undoSnackbarServiceProvider);
  try {
    final before = await logs.get(routine.id, day);
    await logs.setOutcome(routine.id, day, outcome);
    final message = switch (outcome) {
      RoutineOutcome.notNeeded => l10n.routineMarkedNotNeeded(routine.title),
      RoutineOutcome.skipped => l10n.routineMarkedSkipped(routine.title),
      _ => l10n.routineMarkedDone(routine.title),
    };
    await undo.show(
      message,
      onUndo: () async {
        if (before == null) {
          await logs.clear(routine.id, day);
        } else {
          await logs.setOutcome(
            routine.id,
            day,
            before.outcome,
            progress: before.progress,
          );
        }
      },
    );
  } on Object catch (error, stack) {
    ref
        .read(appLoggerProvider)
        .error(
          'routines',
          'Marking routine ${routine.id} failed',
          error: error,
          stackTrace: stack,
        );
  }
}

/// Takes today's result back so the routine is open again.
Future<void> reopenRoutine(
  WidgetRef ref,
  Routine routine,
  LogicalDate day,
) async {
  try {
    await ref.read(routineLogRepositoryProvider).clear(routine.id, day);
  } on Object catch (error, stack) {
    ref
        .read(appLoggerProvider)
        .error(
          'routines',
          'Reopening routine ${routine.id} failed',
          error: error,
          stackTrace: stack,
        );
  }
}
