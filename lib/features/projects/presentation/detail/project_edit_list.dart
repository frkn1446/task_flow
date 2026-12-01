import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/duration_format.dart';
import 'package:task_flow/core/format/minutes.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_actions.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The edit mode of a project (DECISIONS D6, ROADMAP 1.2.8): the tasks that
/// are not done, each with a selection box and a ☰ handle to drag it, and a
/// bar for the selection (duration, delete). Dragging only works here.
class ProjectEditList extends ConsumerStatefulWidget {
  const new({required this.project, super.key});

  final Project project;

  @override
  ConsumerState<ProjectEditList> createState() => _ProjectEditListState();
}

class _ProjectEditListState extends ConsumerState<ProjectEditList> {
  final _selected = <String>{};

  Future<void> _guard(String what, Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error('tasks', what, error: error, stackTrace: stack);
    }
  }

  /// [target] is the index the task has after the move.
  Future<void> _reorder(List<Task> items, int oldIndex, int target) {
    if (target == oldIndex) return Future.value();
    final moved = items[oldIndex];
    final rest = [...items]..removeAt(oldIndex);
    return _guard(
      'Reordering task ${moved.id} failed',
      () => ref
          .read(taskRepositoryProvider)
          .move(
            moved.id,
            afterId: target > 0 ? rest[target - 1].id : null,
            beforeId: target < rest.length ? rest[target].id : null,
          ),
    );
  }

  Future<void> _setDuration() async {
    final choice = await showDurationSheet(context);
    if (choice == null || !mounted) return;
    final ids = _selected.toList();
    setState(_selected.clear);
    await _guard(
      'Setting the duration of ${ids.length} task(s) failed',
      () => ref.read(taskRepositoryProvider).setEstimateMany(ids, choice.value),
    );
  }

  Future<void> _delete(List<Task> items) async {
    final l10n = AppLocalizations.of(context);
    final doomed = [
      for (final task in items)
        if (_selected.contains(task.id)) task,
    ];
    setState(_selected.clear);
    await ref.read(taskActionsProvider).delete(doomed, l10n);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final tasks = ref.watch(projectTasksProvider(widget.project.id)).value;
    if (tasks == null) return const SizedBox.shrink();
    final items = [
      for (final task in tasks)
        if (!task.isDone) task,
    ];
    // A selected task that was deleted meanwhile is no longer selected.
    final selected = _selected.intersection({for (final t in items) t.id});

    return Column(
      children: [
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    l10n.taskListEmpty,
                    style: tokens.typography.body,
                  ),
                )
              : ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.space.pageGutter,
                  ),
                  itemCount: items.length,
                  onReorderItem: (from, to) =>
                      unawaited(_reorder(items, from, to)),
                  itemBuilder: (context, index) {
                    final task = items[index];
                    return _EditRow(
                      key: ValueKey('edit:${task.id}'),
                      task: task,
                      index: index,
                      selected: selected.contains(task.id),
                      onToggle: () => setState(() {
                        if (!_selected.remove(task.id)) _selected.add(task.id);
                      }),
                    );
                  },
                ),
        ),
        if (selected.isNotEmpty)
          _SelectionBar(
            count: selected.length,
            onDuration: () => unawaited(_setDuration()),
            onDelete: () => unawaited(_delete(items)),
          ),
      ],
    );
  }
}

class _EditRow extends StatelessWidget {
  const new({
    required this.task,
    required this.index,
    required this.selected,
    required this.onToggle,
    super.key,
  });

  final Task task;
  final int index;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final minutes = task.estimateMin;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: tokens.colors.dividerRow)),
      ),
      child: Row(
        children: [
          Tappable(
            onTap: onToggle,
            selected: selected,
            semanticLabel: task.title,
            child: AppCheck(selected ? CheckState.done : CheckState.empty),
          ),
          SizedBox(width: tokens.space.xxs),
          Expanded(
            child: Text(
              task.title,
              style: task.isWaiting
                  ? tokens.typography.body.copyWith(
                      color: tokens.colors.textSecondary,
                    )
                  : tokens.typography.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (minutes != null)
            Padding(
              padding: EdgeInsets.only(left: tokens.space.xs),
              child: Text(
                formatMinutes(Minutes(minutes)),
                style: tokens.typography.caption,
              ),
            ),
          ReorderableDragStartListener(
            index: index,
            child: Semantics(
              label: l10n.projectDragHandle,
              child: SizedBox(
                width: tokens.space.minTouch,
                height: tokens.space.minTouch,
                child: Center(
                  child: AppIcon(
                    AppIcons.dragHandle,
                    color: tokens.colors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectionBar extends StatelessWidget {
  const new({
    required this.count,
    required this.onDuration,
    required this.onDelete,
  });

  final int count;
  final VoidCallback onDuration;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.space.pageGutter,
        vertical: tokens.space.xs,
      ),
      decoration: BoxDecoration(
        color: tokens.colors.surface,
        border: Border(top: BorderSide(color: tokens.colors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.editSelectedCount(count),
                style: tokens.typography.bodyStrong,
              ),
            ),
            AppButton(
              label: l10n.editDuration,
              kind: ButtonKind.soft,
              small: true,
              onPressed: onDuration,
            ),
            SizedBox(width: tokens.space.xs),
            AppButton(
              label: l10n.editDelete,
              kind: ButtonKind.soft,
              small: true,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
