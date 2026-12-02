import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/duration_format.dart';
import 'package:task_flow/core/format/minutes.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/inbox/presentation/inbox_providers.dart';
import 'package:task_flow/features/inbox/presentation/move_to_project_sheet.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_actions.dart';
import 'package:task_flow/features/tasks/presentation/task_labels.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the bulk import page; [projectId] makes it add to that
/// project.
String importLocation({String? projectId}) =>
    projectId == null ? '/import' : '/import?project=$projectId';

/// The Inbox (DESIGN §3.8): tasks that belong to no project, with a way to
/// move each into one.
class InboxView extends ConsumerWidget {
  const new({super.key});

  Future<void> _move(BuildContext context, WidgetRef ref, Task task) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showProjectPickerSheet(
      context,
      title: l10n.inboxMoveTitle,
    );
    final project = choice?.value;
    if (project == null) return;
    try {
      final repo = ref.read(taskRepositoryProvider);
      final before = await repo.moveToProject(task.id, project.id);
      unawaited(
        ref
            .read(undoSnackbarServiceProvider)
            .show(
              l10n.inboxMoved(project.name),
              onUndo: () => repo.restoreMove(before),
            ),
      );
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'inbox',
            'Moving task ${task.id} failed',
            error: error,
            stackTrace: stack,
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final tasks = ref.watch(inboxTasksProvider).value;
    if (tasks == null) return const SizedBox.shrink();
    final open = [
      for (final t in tasks)
        if (!t.isDone) t,
    ];
    if (open.isEmpty) {
      return EmptyState(
        title: l10n.inboxEmptyTitle,
        message: l10n.inboxEmptyMessage,
        action: AppButton(
          label: l10n.inboxBulkAdd,
          kind: ButtonKind.soft,
          onPressed: () => unawaited(context.push(importLocation())),
        ),
      );
    }
    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        tokens.space.xxl * 3,
      ),
      children: [
        for (final task in open)
          Row(
            key: ValueKey(task.id),
            children: [
              Expanded(
                child: TaskRow(
                  title: task.title,
                  duration: task.estimateMin == null
                      ? null
                      : formatMinutes(Minutes(task.estimateMin!)),
                  priority: rowPriority(task.priority),
                  onToggle: () => unawaited(
                    ref.read(taskActionsProvider).complete(task, l10n),
                  ),
                  onTap: () => unawaited(context.push('/task/${task.id}')),
                ),
              ),
              AppIconButton(
                icon: AppIcons.projects,
                semanticLabel: l10n.inboxMove,
                style: IconButtonStyle.soft,
                onPressed: () => unawaited(_move(context, ref, task)),
              ),
            ],
          ),
        SizedBox(height: tokens.space.md),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: l10n.inboxBulkAdd,
            kind: ButtonKind.soft,
            small: true,
            onPressed: () => unawaited(context.push(importLocation())),
          ),
        ),
      ],
    );
  }
}
