import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_actions.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// A stepped routine that is done or skipped on [day]: open it again or
/// start over (DNT-34 B6).
class RunClosedView extends ConsumerWidget {
  const new({
    required this.routine,
    required this.day,
    required this.outcome,
    super.key,
  });

  final Routine routine;
  final LogicalDate day;
  final RoutineOutcome outcome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final skipped = outcome == RoutineOutcome.skipped;
    return EmptyState(
      title: skipped ? l10n.runSkippedTitle : l10n.runFinishedTitle,
      message: skipped ? routine.title : l10n.runFinishedMessage(routine.title),
      action: Wrap(
        alignment: WrapAlignment.center,
        spacing: tokens.space.xs,
        runSpacing: tokens.space.xs,
        children: [
          AppButton(
            label: l10n.runClose,
            icon: AppIcons.check,
            onPressed: context.closeScreen,
          ),
          AppButton(
            label: l10n.actionReopen,
            kind: ButtonKind.soft,
            onPressed: () => unawaited(reopenRoutine(ref, routine, day)),
          ),
          AppButton(
            label: l10n.actionRestart,
            kind: ButtonKind.soft,
            onPressed: () => unawaited(
              ref
                  .read(timerActionsProvider)
                  .restart(context, TimerTargetType.routine, routine.id),
            ),
          ),
        ],
      ),
    );
  }
}
