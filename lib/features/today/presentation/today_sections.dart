import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/pace/presentation/pace_widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/routines/presentation/list/routine_row.dart';
import 'package:task_flow/features/routines/presentation/routine_actions.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/features/today/domain/today_data.dart';
import 'package:task_flow/features/today/presentation/today_actions.dart';
import 'package:task_flow/features/today/presentation/today_task_item.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// "Rutinler": every routine and check item still open today, by the time
/// of the day. The menu of the header skips what is left.
class TodayRoutines extends ConsumerWidget {
  const new({required this.data, required this.entries, super.key});

  final TodayData data;
  final Map<String, RoutineEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final open = [
      for (final item in data.view.routines) ?entries[item.routineId],
    ];
    if (open.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l10n.todaySectionRoutines,
          count: '${open.length}',
          trailing: Tappable(
            key: const ValueKey('today-routines-menu'),
            semanticLabel: l10n.routinesMenu,
            onTap: () => unawaited(
              showRowMenu(
                context,
                title: l10n.todaySectionRoutines,
                items: [
                  (
                    label: l10n.routinesSkipRest,
                    onTap: () => unawaited(
                      skipRoutines(context, ref, [
                        for (final e in open) e.routine,
                      ], ref.read(todayProvider)),
                    ),
                    destructive: false,
                  ),
                ],
              ),
            ),
            child: SizedBox(
              width: 44,
              height: 32,
              child: Center(
                child: AppIcon(
                  AppIcons.more,
                  size: 20,
                  color: context.tokens.colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
        for (final entry in open)
          RoutineRow(
            key: ValueKey('routine:${entry.routine.id}'),
            entry: entry,
            onToday: true,
          ),
      ],
    );
  }
}

String _projectName(Project project) =>
    project.emoji == null ? project.name : '${project.emoji} ${project.name}';

/// "Bugünkü işler": the tasks planned for today, with their project.
List<Widget> todayTaskWidgets(AppLocalizations l10n, TodayData data) {
  final ids = data.view.tasks;
  if (ids.isEmpty) return const [];
  final withPace = <String>{};
  return [
    SectionHeader(l10n.todaySectionTasks, count: '${ids.length}'),
    for (final id in ids)
      if (data.tasks[id] case final Task task) ...[
        TodayTaskItem(
          task: task,
          overdue: data.view.overdue.contains(id),
          subtitle: switch (data.projects[task.projectId]) {
            final Project p => _projectName(p),
            null => null,
          },
        ),
        // The day's quota of a project, once.
        if (data.projects[task.projectId] case final Project project)
          if (withPace.add(project.id))
            PaceLine(project: project, underRow: true),
      ],
  ];
}

/// "Projelerden sıradaki": the next task of each project, and what is past
/// its deadline. They are not part
/// of the day until "Bugüne al" (DNT-34 C1).
class TodayNextTasks extends ConsumerWidget {
  const new({required this.data, super.key});

  final TodayData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final next = data.view.next;
    if (next.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.todaySectionNext),
        for (final n in next)
          if (data.tasks[n.taskId] case final Task task) ...[
            TodayTaskItem(
              task: task,
              overdue: data.view.overdue.contains(task.id),
              subtitle: switch (data.projects[n.projectId]) {
                final Project p => _projectName(p),
                null => null,
              },
              badge: AppChip(
                l10n.todayTakeIn,
                key: ValueKey('take-in:${task.id}'),
                onTap: () => unawaited(
                  ref.read(todayActionsProvider).addToToday(task, l10n),
                ),
              ),
            ),
            if (data.projects[n.projectId] case final Project project)
              PaceLine(project: project, underRow: true),
          ],
      ],
    );
  }
}

/// "Kapananlar": what was closed today, folded away until asked for.
class TodayClosed extends StatefulWidget {
  const new({required this.data, required this.entries, super.key});

  final TodayData data;
  final Map<String, RoutineEntry> entries;

  @override
  State<TodayClosed> createState() => _TodayClosedState();
}

class _TodayClosedState extends State<TodayClosed> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final rows = <Widget>[];
    for (final closed in widget.data.view.completed) {
      final task = widget.data.tasks[closed.taskId];
      final entry = widget.entries[closed.routineId];
      if (task != null) {
        rows.add(TodayTaskItem(task: task));
      } else if (entry != null) {
        rows.add(
          RoutineRow(
            key: ValueKey('done:${closed.routineId}'),
            entry: entry,
            onToday: true,
          ),
        );
      }
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Tappable(
          key: const ValueKey('today-closed'),
          onTap: () => setState(() => _open = !_open),
          selected: _open,
          child: SectionHeader(
            l10n.todaySectionDone,
            count: '${rows.length}',
            trailing: AppIcon(
              _open ? AppIcons.chevronUp : AppIcons.chevronDown,
              size: 18,
              color: tokens.colors.textSecondary,
            ),
          ),
        ),
        if (_open) ...rows,
      ],
    );
  }
}
