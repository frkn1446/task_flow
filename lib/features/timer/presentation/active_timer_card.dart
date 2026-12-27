import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/format/clock_format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the timer screen.
const timerLocation = '/timer';

/// The running timer, stuck above the Today list (DESIGN §3.1): title,
/// remaining or overtime, a pause/resume button; the card opens the timer
/// screen. Nothing shows while no timer is open.
class ActiveTimerCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(activeTimerProvider).value;
    if (record == null) return const SizedBox.shrink();
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(timerNowProvider).value ?? 0;
    final session = record.session;
    final info = ref
        .watch(timerTargetInfoProvider(record.targetType, record.targetId))
        .value;
    final stepped =
        record.targetType == TimerTargetType.routine &&
        (ref
                .watch(routineByIdProvider(record.targetId!))
                .value
                ?.kind
                .hasSteps ??
            false);
    final title = info?.title ?? l10n.timerFreeTitle;
    final where = info?.subtitle;
    final over = isOvertime(session, now);
    final digits = formatClock(displayMs(session, now));
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        tokens.space.xs,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // A stepped routine has its own page with the current step.
        onTap: () => unawaited(
          context.push(
            stepped ? '/routines/${record.targetId}/run' : timerLocation,
          ),
        ),
        child: TimerCard(
          title: title,
          caption: record.isRunning
              ? (where == null
                    ? l10n.timerRunning
                    : l10n.timerCaptionRunning(where))
              : (where == null
                    ? l10n.timerNotifPaused
                    : l10n.timerCaptionPaused(where)),
          remaining: over ? '+$digits' : digits,
          running: record.isRunning,
          overtime: over,
          progress: session.plannedMs <= 0
              ? 1
              : elapsedMs(session, now) / session.plannedMs,
          onToggle: () =>
              unawaited(ref.read(timerServiceProvider).toggle(record.id)),
        ),
      ),
    );
  }
}
