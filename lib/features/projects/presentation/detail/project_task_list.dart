import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/project_flow/project_flow.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_actions.dart';
import 'package:task_flow/features/tasks/presentation/task_list_settings.dart';
import 'package:task_flow/features/tasks/presentation/task_menu.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_tile.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/today_actions.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the detail page of task [id].
String taskLocation(String id) => '/task/$id';

/// The tasks of one project as a list (ROADMAP 1.2.3): the active task(s),
/// the faded ones after it with "+N", the "Beklemede" group and the folded
/// "✓ N tamamlandı" row, plus a field to add a task.
///
/// Finishing a task plays DECISIONS D3: check, buzz, strike-through and
/// blur (300 ms), slide out (400 ms), the next one moves up with a tint,
/// and "Geri al" stays for four seconds.
class ProjectTaskList extends ConsumerStatefulWidget {
  const new({required this.project, super.key});

  final Project project;

  @override
  ConsumerState<ProjectTaskList> createState() => _ProjectTaskListState();
}

class _ProjectTaskListState extends ConsumerState<ProjectTaskList> {
  final _add = TextEditingController();
  final _addFocus = FocusNode();
  final _completing = <String>{};
  Set<String> _highlight = {};
  bool _showDone = false;

  @override
  void dispose() {
    _add.dispose();
    _addFocus.dispose();
    super.dispose();
  }

  FlowMode get _mode => widget.project.type == ProjectType.sequential
      ? FlowMode.sequential
      : FlowMode.free;

  FlowView _flow(Iterable<Task> tasks) =>
      buildFlow(tasks.map((t) => t.flowTask), mode: _mode);

  /// Remembers which tasks have just become active, for the tint.
  void _noteActiveChange(
    AsyncValue<List<Task>>? previous,
    AsyncValue<List<Task>> next,
  ) {
    final before = previous?.value;
    final after = next.value;
    if (before == null || after == null || _mode != FlowMode.sequential) {
      return;
    }
    final was = _flow(before).active.toSet();
    final now = _flow(after).active.toSet();
    final fresh = now.difference(was);
    setState(
      () => _highlight = was.isEmpty && before.isEmpty ? <String>{} : fresh,
    );
  }

  Future<void> _toggle(Task task, AppLocalizations l10n) async {
    final actions = ref.read(taskActionsProvider);
    if (task.isDone) {
      await actions.reopen(task);
      return;
    }
    if (!_completing.add(task.id)) return;
    setState(() {});
    unawaited(actions.haptic());
    await Future<void>.delayed(completionPreview);
    if (!mounted) return;
    await actions.complete(task, l10n);
    if (mounted) setState(() => _completing.remove(task.id));
  }

  void _open(Task task) => unawaited(context.push(taskLocation(task.id)));

  /// ▶ on a row: starts the task's timer, or pauses/resumes it.
  Future<void> _start(Task task) => ref
      .read(timerActionsProvider)
      .startOrToggle(context, TimerTargetType.task, task.id);

  Future<void> _swipe(
    Task task,
    SwipeAction action,
    AppLocalizations l10n,
  ) async {
    switch (action) {
      case SwipeAction.complete:
        await _toggle(task, l10n);
      case SwipeAction.postpone:
        await postponeTask(context, ref, task);
      case SwipeAction.none:
        break;
    }
  }

  /// The shared menu, with what only the project page has.
  Future<void> _showActions(Task task) {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(taskActionsProvider);
    return showTaskMenu(
      context,
      ref,
      task,
      extra: [
        if (task.isOpen && task.plannedDate != ref.read(todayProvider))
          (
            label: l10n.taskActionAddToToday,
            onTap: () => unawaited(
              ref.read(todayActionsProvider).addToToday(task, l10n),
            ),
            destructive: false,
          ),
        if (!task.isDone)
          (
            label: task.isWaiting ? l10n.taskActionResume : l10n.taskActionWait,
            onTap: () =>
                unawaited(actions.setWaiting(task, waiting: !task.isWaiting)),
            destructive: false,
          ),
      ],
    );
  }

  Future<void> _addTask() async {
    final title = _add.text.trim();
    if (title.isEmpty) return;
    _add.clear();
    // Several jobs in a row: the keyboard stays. After this frame, as the
    // keyboard's own "done" gives the focus away first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _addFocus.requestFocus();
    });
    try {
      await ref
          .read(taskRepositoryProvider)
          .create(title: title, projectId: widget.project.id);
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'tasks',
            'Adding a task failed',
            error: error,
            stackTrace: stack,
          );
    }
  }

  TaskTile _tile(
    Task task,
    TaskRowState state,
    TaskListSettings settings,
    AppLocalizations l10n,
    Map<String, TimerRecord> timers,
  ) => TaskTile(
    task: task,
    state: task.isDone
        ? TaskRowState.done
        : (timers[task.id]?.isRunning ?? false)
        ? TaskRowState.running
        : state,
    swipeRight: settings.swipeRight,
    swipeLeft: settings.swipeLeft,
    completing: _completing.contains(task.id),
    highlight: _highlight.contains(task.id),
    onToggle: () => unawaited(_toggle(task, l10n)),
    onTap: () => _open(task),
    onLongPress: () => unawaited(_showActions(task)),
    onSwipe: (action) => unawaited(_swipe(task, action, l10n)),
    onStart: state == TaskRowState.open ? () => unawaited(_start(task)) : null,
  );

  @override
  Widget build(BuildContext context) {
    ref.listen(projectTasksProvider(widget.project.id), _noteActiveChange);
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final tasks = ref.watch(projectTasksProvider(widget.project.id)).value;
    final settings = ref.watch(taskListSettingsProvider);
    final timers = ref.watch(openTaskTimersProvider);
    if (tasks == null) return const SizedBox.shrink();

    final flow = _flow(tasks);
    final byId = {for (final task in tasks) task.id: task};
    AnimatedEntry task(
      String id,
      TaskRowState state, {
      Widget Function(Widget tile)? wrap,
    }) {
      final tile = _tile(byId[id]!, state, settings, l10n, timers);
      return AnimatedEntry('t:$id', wrap == null ? tile : wrap(tile));
    }

    final doneTasks = [
      for (final t in tasks)
        if (t.isDone) t.id,
    ];

    final entries = <AnimatedEntry>[
      if (tasks.isEmpty)
        AnimatedEntry(
          'empty',
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.space.lg),
            child: Text(l10n.taskListEmpty, style: tokens.typography.body),
          ),
        ),
      for (final id in flow.active) task(id, TaskRowState.open),
      for (final id in flow.later) task(id, TaskRowState.queued),
      if (flow.waiting.isNotEmpty) ...[
        AnimatedEntry(
          'waiting-header',
          SectionHeader(l10n.flowWaitingTitle, count: '${flow.waiting.length}'),
        ),
        for (final id in flow.waiting) task(id, TaskRowState.waiting),
      ],
      if (flow.completedCount > 0) ...[
        AnimatedEntry(
          'done-toggle',
          Tappable(
            onTap: () => setState(() => _showDone = !_showDone),
            semanticLabel: l10n.flowCompletedCount(flow.completedCount),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: tokens.space.xs),
              child: Row(
                children: [
                  AppIcon(
                    AppIcons.check,
                    size: 14,
                    color: tokens.colors.textSecondary,
                  ),
                  SizedBox(width: tokens.space.xxs),
                  Expanded(
                    child: Text(
                      l10n.flowCompletedCount(flow.completedCount),
                      style: tokens.typography.caption,
                    ),
                  ),
                  AppIcon(
                    _showDone ? AppIcons.chevronDown : AppIcons.chevronRight,
                    size: 16,
                    color: tokens.colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_showDone)
          for (final id in doneTasks) task(id, TaskRowState.done),
      ],
      AnimatedEntry('add', _addRow(context, l10n)),
    ];

    return AnimatedEntryList(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        tokens.space.xxl * 3,
      ),
      entries: entries,
    );
  }

  Widget _addRow(BuildContext context, AppLocalizations l10n) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.only(top: tokens.space.md),
      child: AppTextField(
        controller: _add,
        focusNode: _addFocus,
        label: l10n.taskAddLabel,
        hint: l10n.taskAddHint,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => unawaited(_addTask()),
        trailing: AppButton(
          label: l10n.taskAddAction,
          small: true,
          stretch: true,
          icon: AppIcons.add,
          onPressed: () => unawaited(_addTask()),
        ),
      ),
    );
  }
}
