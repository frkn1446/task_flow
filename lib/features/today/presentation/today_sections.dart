import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/today_builder/today_builder.dart';
import 'package:task_flow/core/format/duration_format.dart';
import 'package:task_flow/core/format/minutes.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/pace/presentation/pace_widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/routines/presentation/list/routine_row.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/today/domain/today_data.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/features/today/presentation/today_task_item.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

RoutineSection _routineSection(DaySection section) => switch (section) {
  DaySection.morning => RoutineSection.morning,
  DaySection.noon => RoutineSection.noon,
  DaySection.evening => RoutineSection.evening,
  DaySection.night => RoutineSection.night,
  DaySection.anytime => RoutineSection.anytime,
};

/// The routine rows of today by part of the day (ROADMAP 1.7.2).
List<Widget> todayRoutineWidgets(
  AppLocalizations l10n,
  TodayData data,
  Map<String, RoutineEntry> entries,
) => [
  for (final group in data.view.routines) ...[
    SectionHeader(
      l10n.sectionTitle(_routineSection(group.section)),
      count: '${group.items.length}',
    ),
    for (final item in group.items)
      if (entries[item.routineId] case final entry?)
        RoutineRow(
          key: ValueKey('routine:${item.routineId}'),
          entry: entry,
          onToday: true,
        ),
  ],
];

/// The open check items of today.
List<Widget> todayCheckWidgets(
  AppLocalizations l10n,
  TodayData data,
  Map<String, RoutineEntry> entries,
) => [
  if (data.view.checks.isNotEmpty)
    SectionHeader(l10n.todaySectionChecks, count: '${data.view.checks.length}'),
  for (final item in data.view.checks)
    if (entries[item.routineId] case final entry?)
      RoutineRow(
        key: ValueKey('check:${item.routineId}'),
        entry: entry,
        onToday: true,
      ),
];

/// The active projects with their indented tasks (DESIGN §3.1): tap folds a
/// project, long press opens it.
class TodayProjects extends ConsumerStatefulWidget {
  const new({required this.data, super.key});

  final TodayData data;

  @override
  ConsumerState<TodayProjects> createState() => _TodayProjectsState();
}

class _TodayProjectsState extends ConsumerState<TodayProjects> {
  final _collapsed = <String>{};

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final data = widget.data;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final block in data.view.projects)
          if (data.projects[block.projectId] case final Project project) ...[
            ProjectHeader(
              name: project.emoji == null
                  ? project.name
                  : '${project.emoji} ${project.name}',
              colorIndex: project.color ?? 0,
              meta: block.remainingMinutes == 0
                  ? null
                  : l10n.todayRemaining(
                      formatMinutes(Minutes(block.remainingMinutes)),
                    ),
              progress: block.progress,
              collapsed: _collapsed.contains(project.id),
              onTap: () => setState(() {
                if (!_collapsed.remove(project.id)) _collapsed.add(project.id);
              }),
              onLongPress: () =>
                  unawaited(context.push('/projects/${project.id}')),
            ),
            if (!_collapsed.contains(project.id)) ...[
              PaceLine(project: project),
              for (final id in block.taskIds)
                if (data.tasks[id] case final Task task)
                  TodayTaskItem(
                    task: task,
                    overdue: data.view.overdue.contains(id),
                  ),
              for (final id in block.dimmedIds)
                if (data.tasks[id] case final Task task)
                  TodayTaskItem(task: task, state: TaskRowState.queued),
              if (block.hiddenCount > 0)
                Padding(
                  padding: EdgeInsets.only(
                    left: tokens.structure.rowIndent + tokens.space.xxl,
                    top: tokens.space.xs,
                    bottom: tokens.space.xs,
                  ),
                  child: Text(
                    l10n.flowMoreCount(block.hiddenCount),
                    style: tokens.typography.caption,
                  ),
                ),
            ],
          ],
      ],
    );
  }
}

/// The Inbox tasks planned for today.
List<Widget> todayInboxWidgets(AppLocalizations l10n, TodayData data) => [
  if (data.view.inbox.isNotEmpty)
    SectionHeader(l10n.todaySectionInbox, count: '${data.view.inbox.length}'),
  for (final id in data.view.inbox)
    if (data.tasks[id] case final Task task)
      TodayTaskItem(task: task, overdue: data.view.overdue.contains(id)),
];

/// What was finished today: tasks and routine results.
List<Widget> todayDoneWidgets(
  AppLocalizations l10n,
  TodayData data,
  Map<String, RoutineEntry> entries,
) {
  final rows = <Widget>[];
  for (final done in data.view.completed) {
    final taskId = done.taskId;
    final routineId = done.routineId;
    final task = taskId == null ? null : data.tasks[taskId];
    final entry = routineId == null ? null : entries[routineId];
    if (task != null) {
      rows.add(TodayTaskItem(task: task));
    } else if (entry != null) {
      rows.add(
        RoutineRow(
          key: ValueKey('done:$routineId'),
          entry: entry,
          onToday: true,
        ),
      );
    }
  }
  if (rows.isEmpty) return const [];
  return [
    SectionHeader(l10n.todaySectionDone, count: '${rows.length}'),
    ...rows,
  ];
}

/// "Vakit kalırsa" (DNT-14): pool items at the bottom, quiet while the plan
/// is open, highlighted with its own heading once the plan is done.
class TodayIfTimeAllows extends ConsumerWidget {
  const new({required this.data, super.key});

  final TodayData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final section = data.view.ifTimeAllows;
    if (section.taskIds.isEmpty) return const SizedBox.shrink();
    final done = section.planComplete;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          done ? l10n.todaySectionIfTimePlanDone : l10n.todaySectionIfTime,
        ),
        for (final id in section.taskIds)
          if (data.tasks[id] case final Task task)
            Opacity(
              opacity: done ? 1 : 0.7,
              child: TodayTaskItem(task: task),
            ),
        Padding(
          padding: EdgeInsets.only(bottom: tokens.space.xs),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AppChip(
              l10n.todayAnotherPick,
              onTap: () =>
                  unawaited(ref.read(poolOffsetProvider.notifier).next()),
            ),
          ),
        ),
      ],
    );
    if (!done) return body;
    return Container(
      margin: EdgeInsets.only(top: tokens.space.md),
      padding: EdgeInsets.symmetric(horizontal: tokens.space.sm),
      decoration: BoxDecoration(
        color: tokens.colors.surfaceMuted,
        borderRadius: BorderRadius.circular(tokens.radii.control),
        border: Border.all(color: tokens.colors.accentStrong, width: 1.5),
      ),
      child: body,
    );
  }
}
