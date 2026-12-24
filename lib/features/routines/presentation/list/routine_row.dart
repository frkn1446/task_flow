import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/routines/presentation/form/routine_edit_screen.dart';
import 'package:task_flow/features/routines/presentation/routine_actions.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/routines/presentation/streak/streak_badge.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the executor of routine [id].
String routineRunLocation(String id) => '/routines/$id/run';

/// One routine in the list: the row (tick for a single job, ▶ for a chain),
/// a quiet line with the rule, time and status, a streak badge, and for an
/// open check item its two buttons (ROADMAP 1.5.4, 1.5.6).
class RoutineRow extends ConsumerWidget {
  const new({required this.entry, this.onToday = false, super.key});

  final RoutineEntry entry;

  /// On the Today screen the section already says the day, the part of the
  /// day and "check", so the quiet line leaves them out.
  final bool onToday;

  static TaskRowState _rowState(RoutineStatus status) => switch (status) {
    // "Gerek yok" closes a check item exactly like "Yaptım" (DECISIONS X5).
    RoutineStatus.done || RoutineStatus.notNeeded => TaskRowState.done,
    RoutineStatus.skipped || RoutineStatus.missed => TaskRowState.skipped,
    RoutineStatus.inactive ||
    RoutineStatus.later ||
    RoutineStatus.paused => TaskRowState.queued,
    RoutineStatus.due || RoutineStatus.carried => TaskRowState.open,
  };

  /// ▶ starts or pauses the routine's timer; a stepped routine also opens
  /// its page, where the steps are.
  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final routine = entry.routine;
    final runs = await ref
        .read(timerActionsProvider)
        .startOrToggle(context, TimerTargetType.routine, routine.id);
    if (runs && routine.kind.hasSteps && context.mounted) {
      unawaited(context.push(routineRunLocation(routine.id)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final routine = entry.routine;
    final today = ref.watch(todayProvider);
    final open = entry.isOpenToday;
    final closed = switch (entry.status) {
      RoutineStatus.done ||
      RoutineStatus.notNeeded ||
      RoutineStatus.skipped => true,
      _ => false,
    };
    final meta = [
      l10n.ruleSummary(routine.rule),
      if (!onToday || routine.timeMode == TimeMode.exact)
        ?l10n.routineTimeText(routine, clock12: context.clock12),
      if (routine.kind != RoutineKind.single &&
          routine.kind != RoutineKind.chain &&
          !(onToday && routine.kind == RoutineKind.check))
        l10n.kindTitle(routine.kind),
      if (!onToday || entry.status != RoutineStatus.due) l10n.statusText(entry),
    ].join(' · ');
    final title = routine.emoji == null || routine.emoji!.isEmpty
        ? routine.title
        : '${routine.emoji} ${routine.title}';

    final running =
        ref.watch(openRoutineTimersProvider)[routine.id]?.isRunning ?? false;
    final onToggle = open
        ? () => unawaited(
            markRoutine(context, ref, routine, today, RoutineOutcome.done),
          )
        : closed
        ? () => unawaited(reopenRoutine(ref, routine, today))
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TaskRow(
          title: title,
          state: open && running
              ? TaskRowState.running
              : _rowState(entry.status),
          duration: entry.minutes == null
              ? null
              : formatMinutes(Minutes(entry.minutes!)),
          timeLabel: routine.timeMode == TimeMode.exact
              ? l10n.routineTimeText(routine, clock12: context.clock12)
              : null,
          tonalIndex: (routine.color ?? 0) % 4,
          subtitle: meta,
          badge: StreakBadge(routineId: routine.id),
          onToggle: onToggle,
          onStart: open ? () => unawaited(_start(context, ref)) : null,
          onTap: () => unawaited(context.push(routineEditLocation(routine.id))),
        ),
        if (routine.kind == RoutineKind.check && open)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space.sm),
            child: Wrap(
              spacing: tokens.space.xs,
              children: [
                AppButton(
                  label: l10n.routineCheckDone,
                  small: true,
                  icon: AppIcons.check,
                  onPressed: () => unawaited(
                    markRoutine(
                      context,
                      ref,
                      routine,
                      today,
                      RoutineOutcome.done,
                    ),
                  ),
                ),
                AppButton(
                  label: l10n.routineCheckNotNeeded,
                  small: true,
                  kind: ButtonKind.soft,
                  icon: AppIcons.remove,
                  onPressed: () => unawaited(
                    markRoutine(
                      context,
                      ref,
                      routine,
                      today,
                      RoutineOutcome.notNeeded,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (routine.kind == RoutineKind.check && closed)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space.sm),
            child: AppButton(
              label: l10n.actionUndo,
              small: true,
              kind: ButtonKind.soft,
              onPressed: () => unawaited(reopenRoutine(ref, routine, today)),
            ),
          ),
      ],
    );
  }
}
