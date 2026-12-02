import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';
import 'package:task_flow/features/routines/presentation/form/routine_step_sheet.dart';
import 'package:task_flow/features/routines/presentation/form/workout_program.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/routines/presentation/run/workout_format.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The steps of a chain or workout: a list to tap, reorder with the arrow
/// buttons, and a button to add one (ROADMAP 1.5.3).
class RoutineStepsEditor extends ConsumerWidget {
  const new({required this.routineId, required this.kind, super.key});

  final String routineId;
  final RoutineKind kind;

  Future<void> _move(
    WidgetRef ref,
    List<RoutineStep> steps,
    int from,
    int to,
  ) async {
    final rest = [...steps]..removeAt(from);
    try {
      await ref
          .read(routineRepositoryProvider)
          .moveStep(
            routineId,
            steps[from].id,
            afterId: to > 0 ? rest[to - 1].id : null,
            beforeId: to < rest.length ? rest[to].id : null,
          );
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'routines',
            'Moving step ${steps[from].id} failed',
            error: error,
            stackTrace: stack,
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final steps = ref.watch(routineStepsProvider(routineId)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (steps.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.space.sm),
            child: Text(l10n.routineStepsEmpty, style: tokens.typography.meta),
          ),
        for (final (i, step) in steps.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space.xs),
            child: Row(
              children: [
                Expanded(
                  child: Tappable(
                    onTap: () => unawaited(
                      showRoutineStepSheet(
                        context,
                        routineId: routineId,
                        kind: kind,
                        step: step,
                      ),
                    ),
                    semanticLabel: step.title,
                    minSize: 1,
                    child: Container(
                      constraints: BoxConstraints(
                        minHeight: tokens.space.minTouch,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.space.sm,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.colors.surfaceMuted,
                        borderRadius: BorderRadius.circular(
                          tokens.radii.control,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              step.title,
                              style: tokens.typography.body,
                            ),
                          ),
                          if (kind == RoutineKind.workout &&
                              l10n.workoutTargetLine(step).isNotEmpty)
                            Flexible(
                              child: Text(
                                l10n.workoutTargetLine(step),
                                style: tokens.typography.meta,
                                textAlign: TextAlign.end,
                              ),
                            )
                          else if (step.durationSec != null)
                            Text(
                              l10n.stepDurationText(step.durationSec!),
                              style: tokens.typography.meta,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: tokens.space.xxs),
                AppIconButton(
                  icon: AppIcons.chevronUp,
                  semanticLabel: l10n.routineStepMoveUp,
                  style: IconButtonStyle.soft,
                  onPressed: i == 0
                      ? null
                      : () => unawaited(_move(ref, steps, i, i - 1)),
                ),
                SizedBox(width: tokens.space.xxs),
                AppIconButton(
                  icon: AppIcons.chevronDown,
                  semanticLabel: l10n.routineStepMoveDown,
                  style: IconButtonStyle.soft,
                  onPressed: i == steps.length - 1
                      ? null
                      : () => unawaited(_move(ref, steps, i, i + 1)),
                ),
              ],
            ),
          ),
        SizedBox(height: tokens.space.xxs),
        AppButton(
          label: l10n.routineStepAdd,
          kind: ButtonKind.soft,
          icon: AppIcons.add,
          onPressed: () => unawaited(
            showRoutineStepSheet(context, routineId: routineId, kind: kind),
          ),
        ),
        if (kind == RoutineKind.workout) ...[
          SizedBox(height: tokens.space.md),
          WorkoutProgram(routineId: routineId, steps: steps),
        ],
      ],
    );
  }
}
