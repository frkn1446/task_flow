import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/pace/presentation/pace_widgets.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_actions.dart';
import 'package:task_flow/features/tasks/presentation/task_list_settings.dart';
import 'package:task_flow/features/tasks/presentation/task_menu.dart';
import 'package:task_flow/features/tasks/presentation/task_tile.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the detail page of task [id].
String todayTaskLocation(String id) => '/task/$id';

/// One task on the Today screen: the themed row with swipe actions, the
/// "just done" preview (DECISIONS D3) and the shared long-press menu.
class TodayTaskItem extends ConsumerStatefulWidget {
  const new({
    required this.task,
    this.overdue = false,
    this.subtitle,
    this.badge,
    super.key,
  });

  final Task task;

  /// The deadline has passed.
  final bool overdue;

  /// The project of the task.
  final String? subtitle;
  final Widget? badge;

  @override
  ConsumerState<TodayTaskItem> createState() => _TodayTaskItemState();
}

class _TodayTaskItemState extends ConsumerState<TodayTaskItem> {
  bool _completing = false;

  Future<void> _toggle(AppLocalizations l10n) async {
    final task = widget.task;
    final actions = ref.read(taskActionsProvider);
    if (task.isDone) {
      await actions.reopen(task);
      return;
    }
    if (_completing) return;
    setState(() => _completing = true);
    unawaited(actions.haptic());
    await Future<void>.delayed(completionPreview);
    if (!mounted) return;
    await actions.complete(task, l10n);
    if (mounted) setState(() => _completing = false);
  }

  Future<void> _start() => ref
      .read(timerActionsProvider)
      .startOrToggle(context, TimerTargetType.task, widget.task.id);

  void _open() => unawaited(context.push(todayTaskLocation(widget.task.id)));

  Future<void> _swipe(SwipeAction action, AppLocalizations l10n) async {
    switch (action) {
      case SwipeAction.complete:
        await _toggle(l10n);
      case SwipeAction.postpone:
        await postponeTask(context, ref, widget.task);
      case SwipeAction.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(taskListSettingsProvider);
    final task = widget.task;
    final today = ref.watch(todayProvider);
    final timers = ref.watch(openTaskTimersProvider);
    final time = ref.watch(taskTimesProvider)[task.id];
    final subtitle = [
      if (time != null) timeOfDayText(l10n, time, clock12: context.clock12),
      ?widget.subtitle,
    ].join(' · ');
    final tile = TaskTile(
      key: ValueKey('today:${task.id}'),
      task: task,
      state: task.isDone
          ? TaskRowState.done
          : (timers[task.id]?.isRunning ?? false)
          ? TaskRowState.running
          : TaskRowState.open,
      subtitle: subtitle.isEmpty ? null : subtitle,
      badge: widget.badge,
      onStart: task.isDone ? null : () => unawaited(_start()),
      swipeRight: settings.swipeRight,
      swipeLeft: settings.swipeLeft,
      completing: _completing,
      overdueText: widget.overdue && task.deadline != null
          ? l10n.deadlineRelative(task.deadline!.daysSince(today))
          : null,
      onToggle: () => unawaited(_toggle(l10n)),
      onTap: _open,
      onLongPress: () => unawaited(showTaskMenu(context, ref, task)),
      onSwipe: (action) => unawaited(_swipe(action, l10n)),
    );
    if (task.targetTotal == null || task.isDone) return tile;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        tile,
        TaskPaceLine(task: task, underRow: true),
      ],
    );
  }
}
