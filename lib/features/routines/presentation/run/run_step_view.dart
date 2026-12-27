import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine_run.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';
import 'package:task_flow/features/routines/presentation/run/run_clock.dart';
import 'package:task_flow/features/routines/presentation/run/run_providers.dart';
import 'package:task_flow/features/routines/presentation/run/workout_sets_panel.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The current step of a stepped routine: title, picture, countdown (or the
/// sets of an exercise), what comes next and three buttons: Tamam, the timer
/// and Atla. Everything else is in the ⋯ menu of the page (DNT-36).
class RunStepView extends ConsumerWidget {
  const new({
    required this.step,
    required this.next,
    required this.elapsedSec,
    required this.workoutStep,
    required this.routineId,
    required this.day,
    required this.toggle,
    required this.onDone,
    required this.onSkip,
    this.setsKey,
    super.key,
  });

  final RunStep step;
  final RunStep? next;

  /// Seconds worked on this step.
  final int elapsedSec;

  /// The exercise behind [step]; `null` outside a workout.
  final RoutineStep? workoutStep;
  final String routineId;
  final LogicalDate day;

  /// Başlat, Duraklat or Devam: the timer of the routine.
  final Widget toggle;
  final VoidCallback onDone;
  final VoidCallback onSkip;

  /// The sets of the exercise, for "Set ekle" in the menu.
  final GlobalKey<WorkoutSetsPanelState>? setsKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final length = step.durationSec;
    final left = length == null ? null : length - elapsedSec;
    final image = ref.watch(stepImageProvider(step.id)).value;
    final workoutStep = this.workoutStep;

    // Not a lazy list: the sets keep their state when scrolled away.
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        tokens.space.md,
        tokens.space.pageGutter,
        tokens.space.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (step.isExtra)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.space.xs),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppChip(l10n.runExtraBadge, tonalIndex: 2),
              ),
            ),
          Text(step.title, style: tokens.typography.display),
          SizedBox(height: tokens.space.md),
          if (image != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(tokens.radii.control),
              child: Image.file(
                image,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          if (image != null) SizedBox(height: tokens.space.md),
          // An exercise without a time limit shows its sets instead of a ring.
          if (workoutStep == null || length != null) ...[
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  TimerRing(
                    progress: length == null || length == 0
                        ? 0
                        : elapsedSec / length,
                    size: 200,
                    strokeWidth: 10,
                    color: left != null && left < 0
                        ? tokens.colors.danger
                        : null,
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        left == null ? '—' : formatRunClock(left),
                        semanticsLabel: left == null ? l10n.runNoLimit : null,
                        style: tokens.typography.display,
                      ),
                      if (left != null && left < 0)
                        Text(
                          l10n.timerNotifOvertime,
                          style: tokens.typography.caption.copyWith(
                            color: tokens.colors.danger,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (length == null)
              Padding(
                padding: EdgeInsets.only(top: tokens.space.xs),
                child: Center(
                  child: Text(l10n.runNoLimit, style: tokens.typography.meta),
                ),
              ),
          ],
          if (workoutStep != null) ...[
            SizedBox(height: tokens.space.md),
            WorkoutSetsPanel(
              key: setsKey ?? ValueKey(workoutStep.id),
              routineId: routineId,
              step: workoutStep,
              day: day,
            ),
          ],
          SizedBox(height: tokens.space.md),
          Text(
            next == null ? l10n.runLastStep : l10n.runNext(next!.title),
            style: tokens.typography.meta,
          ),
          SizedBox(height: tokens.space.lg),
          // The one big button, in every theme.
          SizedBox(
            height: 60,
            child: AppButton(
              label: l10n.runDone,
              icon: AppIcons.check,
              expand: true,
              stretch: true,
              onPressed: onDone,
            ),
          ),
          SizedBox(height: tokens.space.sm),
          Row(
            children: [
              Expanded(child: toggle),
              SizedBox(width: tokens.space.sm),
              Expanded(
                child: AppButton(
                  label: l10n.runSkip,
                  kind: ButtonKind.soft,
                  expand: true,
                  onPressed: onSkip,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
