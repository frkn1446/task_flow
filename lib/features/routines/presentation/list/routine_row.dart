import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/routines/presentation/form/routine_edit_screen.dart';
import 'package:task_flow/features/routines/presentation/routine_actions.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/routines/presentation/streak/streak_badge.dart';
import 'package:task_flow/features/tasks/presentation/task_list_settings.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the executor of routine [id].
String routineRunLocation(String id) => '/routines/$id/run';

/// One routine in a list. Every kind behaves the same (DNT-34): ○ completes,
/// ▶ starts or pauses, a tap edits, a swipe to the left or the long-press
/// menu skips it for today.
class RoutineRow extends ConsumerWidget {
  const new({required this.entry, this.onToday = false, super.key});

  final RoutineEntry entry;

  /// On the Today screen the section already says the day, the part of the
  /// day and "check", so the quiet line leaves them out.
  final bool onToday;

  static TaskRowState _rowState(RoutineStatus status) => switch (status) {
    RoutineStatus.done => TaskRowState.done,
    RoutineStatus.notNeeded ||
    RoutineStatus.skipped ||
    RoutineStatus.missed => TaskRowState.skipped,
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

  Future<void> _showMenu(
    BuildContext context,
    WidgetRef ref, {
    required bool closed,
  }) {
    final l10n = AppLocalizations.of(context);
    final routine = entry.routine;
    final today = ref.read(todayProvider);
    return showRowMenu(
      context,
      title: routine.title,
      items: [
        if (closed)
          (
            label: l10n.actionReopen,
            onTap: () => unawaited(reopenRoutine(ref, routine, today)),
            destructive: false,
          ),
        if (closed || entry.isOpenToday)
          (
            label: l10n.actionRestart,
            onTap: () => unawaited(
              ref
                  .read(timerActionsProvider)
                  .restart(context, TimerTargetType.routine, routine.id),
            ),
            destructive: false,
          ),
        if (entry.isOpenToday)
          (
            label: l10n.routineSkipToday,
            onTap: () =>
                unawaited(skipRoutines(context, ref, [routine], today)),
            destructive: false,
          ),
        (
          label: l10n.taskActionDelete,
          onTap: () => unawaited(deleteRoutine(context, ref, routine)),
          destructive: true,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      ?l10n.routineTimeText(routine, clock12: context.clock12),
      if (routine.kind != RoutineKind.single &&
          routine.kind != RoutineKind.chain &&
          !(onToday && routine.kind == RoutineKind.check))
        l10n.kindTitle(routine.kind),
      // The row itself says "Atlandı".
      if ((!onToday || entry.status != RoutineStatus.due) &&
          _rowState(entry.status) != TaskRowState.skipped)
        l10n.statusText(entry),
    ].join(' · ');
    final title = routine.emoji == null || routine.emoji!.isEmpty
        ? routine.title
        : '${routine.emoji} ${routine.title}';

    final running =
        ref.watch(openRoutineTimersProvider)[routine.id]?.isRunning ?? false;
    final onToggle = open
        ? () => unawaited(completeRoutine(context, ref, routine, today))
        : closed
        ? () => unawaited(reopenRoutine(ref, routine, today))
        : null;

    final swipes = ref.watch(taskListSettingsProvider);
    return SwipeActions(
      id: routine.id,
      right: open && swipes.swipeRight == SwipeAction.complete
          ? SwipeSide(
              label: l10n.actionComplete,
              icon: AppIcons.check,
              onSwipe: onToggle!,
            )
          : null,
      left: open && swipes.swipeLeft != SwipeAction.none
          ? SwipeSide(
              label: l10n.routineSkipToday,
              onSwipe: () =>
                  unawaited(skipRoutines(context, ref, [routine], today)),
            )
          : null,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onLongPress: () => unawaited(_showMenu(context, ref, closed: closed)),
        child: TaskRow(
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
      ),
    );
  }
}
