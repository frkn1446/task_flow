import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine_payload.dart';
import 'package:task_flow/features/routines/domain/routine_template.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Saves routine [routineId] (with its steps) as a template named after it
/// (ROADMAP 1.5.9) and says so.
Future<void> saveRoutineAsTemplate(
  BuildContext context,
  WidgetRef ref,
  String routineId,
) async {
  final l10n = AppLocalizations.of(context);
  final repo = ref.read(routineRepositoryProvider);
  final templates = ref.read(templateRepositoryProvider);
  final undo = ref.read(undoSnackbarServiceProvider);
  try {
    final routine = await repo.get(routineId);
    if (routine == null) return;
    final steps = await repo.getSteps(routineId);
    final saved = await templates.save(
      name: routine.title,
      kind: TemplateKind.routine,
      payload: RoutinePayload.fromRoutine(routine, steps).toJson(),
    );
    await undo.show(
      l10n.routineTemplateSaved,
      onUndo: () => templates.delete(saved.id),
    );
  } on Object catch (error, stack) {
    ref
        .read(appLoggerProvider)
        .error(
          'routines',
          'Saving routine $routineId as a template failed',
          error: error,
          stackTrace: stack,
        );
  }
}
