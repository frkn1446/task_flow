import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';
import 'package:task_flow/features/routines/presentation/form/routine_step_sheet.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/routines/presentation/run/workout_format.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The weekly program of a workout (ROADMAP 1.6.2): the exercises of each
/// weekday (from each step's `weekday_mask`), a "rest day" for the empty
/// ones, and a button per day that adds an exercise for that day. Today's
/// row is marked.
class WorkoutProgram extends ConsumerWidget {
  const new({required this.routineId, required this.steps, super.key});

  final String routineId;
  final List<RoutineStep> steps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider).weekday;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l10n.workoutProgramTitle),
        for (var day = 1; day <= 7; day++)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space.xs),
            child: _day(context, tokens, l10n, day, day == today),
          ),
      ],
    );
  }

  Widget _day(
    BuildContext context,
    ThemeTokens tokens,
    AppLocalizations l10n,
    int day,
    bool isToday,
  ) {
    final exercises = [
      for (final step in steps)
        if (step.appliesOn(day)) step,
    ];
    return Container(
      padding: EdgeInsets.all(tokens.space.sm),
      decoration: BoxDecoration(
        color: tokens.colors.surfaceMuted,
        borderRadius: BorderRadius.circular(tokens.radii.control),
        border: isToday
            ? Border.all(color: tokens.colors.accentStrong, width: 1.5)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.weekdayName(day),
                  style: tokens.typography.heading,
                ),
              ),
              AppChip(
                l10n.workoutProgramAdd,
                onTap: () => unawaited(
                  showRoutineStepSheet(
                    context,
                    routineId: routineId,
                    kind: RoutineKind.workout,
                    initialMask: 1 << (day - 1),
                  ),
                ),
              ),
            ],
          ),
          if (exercises.isEmpty)
            Text(l10n.workoutProgramRestDay, style: tokens.typography.meta)
          else
            for (final step in exercises)
              Padding(
                padding: EdgeInsets.only(top: tokens.space.xxs),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(step.title, style: tokens.typography.body),
                    ),
                    Text(
                      l10n.workoutTargetLine(step),
                      style: tokens.typography.meta,
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
