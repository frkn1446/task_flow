import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/project_flow/project_flow.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_actions.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Whether "Atla" means something for [task]: it is the active one of a
/// project that has another task to go on with. A task taken into today is
/// put off with "Ertele" instead: skipping would leave it on Bugün.
Future<bool> _canSkip(WidgetRef ref, Task task) async {
  final projectId = task.projectId;
  if (projectId == null || !task.isOpen) return false;
  final planned = task.plannedDate;
  if (planned != null && !planned.isAfter(ref.read(todayProvider))) {
    return false;
  }
  final project = await ref.read(projectRepositoryProvider).get(projectId);
  if (project?.type != ProjectType.sequential) return false;
  final tasks = await ref.read(taskRepositoryProvider).getForProject(projectId);
  final flow = buildFlow(
    tasks.map((t) => t.flowTask),
    mode: FlowMode.sequential,
  );
  return flow.active.firstOrNull == task.id && flow.later.isNotEmpty;
}

/// Asks for a day and plans [task] for it.
Future<void> postponeTask(
  BuildContext context,
  WidgetRef ref,
  Task task,
) async {
  final l10n = AppLocalizations.of(context);
  final actions = ref.read(taskActionsProvider);
  final date = await showPostponeSheet(context, today: ref.read(todayProvider));
  if (date != null) await actions.postpone(task, date, l10n);
}

/// The long-press menu of a task, the same in every list (DNT-34 F3):
/// Baştan, Atla (when another task of the project can go first), Ertele,
/// Sil; a closed one opens again. [extra] lines come
/// before Sil.
Future<void> showTaskMenu(
  BuildContext context,
  WidgetRef ref,
  Task task, {
  List<RowMenuItem> extra = const [],
}) async {
  final l10n = AppLocalizations.of(context);
  final canSkip = await _canSkip(ref, task);
  if (!context.mounted) return;
  final actions = ref.read(taskActionsProvider);
  await showRowMenu(
    context,
    title: task.title,
    items: [
      if (task.isDone)
        (
          label: l10n.actionReopen,
          onTap: () => unawaited(actions.reopen(task)),
          destructive: false,
        ),
      (
        label: l10n.actionRestart,
        onTap: () => unawaited(
          ref
              .read(timerActionsProvider)
              .restart(context, TimerTargetType.task, task.id),
        ),
        destructive: false,
      ),
      if (canSkip)
        (
          label: l10n.taskActionSkip,
          onTap: () => unawaited(actions.skip(task, l10n)),
          destructive: false,
        ),
      if (!task.isDone)
        (
          label: l10n.taskActionPostpone,
          onTap: () => unawaited(postponeTask(context, ref, task)),
          destructive: false,
        ),
      ...extra,
      (
        label: l10n.taskActionDelete,
        onTap: () => unawaited(actions.delete([task], l10n)),
        destructive: true,
      ),
    ],
  );
}
