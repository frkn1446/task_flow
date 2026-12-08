import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/db/ui_state_store.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/inbox/presentation/inbox_view.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/pace/presentation/pace_widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/domain/project_stats.dart';
import 'package:task_flow/features/projects/presentation/detail/project_edit_list.dart';
import 'package:task_flow/features/projects/presentation/detail/project_task_list.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/projects/presentation/projects_screen.dart';
import 'package:task_flow/features/routines/presentation/project/project_routines_strip.dart';
import 'package:task_flow/features/routines/presentation/routine_create_sheet.dart';
import 'package:task_flow/features/routines/presentation/templates/project_template_actions.dart';
import 'package:task_flow/features/tasks/presentation/task_list_settings.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the detail page of project [id].
String projectLocation(String id) => '/projects/$id';

/// One project and its tasks (DESIGN §3.8, ROADMAP 1.2.3): the project
/// header, which folds the list on tap (DECISIONS D6/D7) and turns on the
/// edit mode on a long press, and the task list.
class ProjectDetailScreen extends ConsumerStatefulWidget {
  const new({required this.projectId, this.embedded = false, super.key});

  final String projectId;

  /// Shown in the right pane of the tablet layout: no back button.
  final bool embedded;

  @override
  ConsumerState<ProjectDetailScreen> createState() =>
      _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends ConsumerState<ProjectDetailScreen> {
  bool _editing = false;

  Future<void> _toggleCollapsed({required bool collapsed}) async {
    try {
      await ref
          .read(uiStateStoreProvider)
          .setFlag(
            UiStateStore.projectCollapsedKey(widget.projectId),
            value: !collapsed,
          );
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'projects',
            'Folding project ${widget.projectId} failed',
            error: error,
            stackTrace: stack,
          );
    }
  }

  Future<void> _showMenu() async {
    final l10n = AppLocalizations.of(context);
    await showAppBottomSheet<void>(
      context,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetRow(
            label: l10n.projectMenuEdit,
            onTap: () {
              Navigator.of(sheet).pop();
              unawaited(context.push(projectEditLocation(widget.projectId)));
            },
          ),
          SheetRow(
            label: l10n.projectMenuBulkAdd,
            onTap: () {
              Navigator.of(sheet).pop();
              unawaited(
                context.push(importLocation(projectId: widget.projectId)),
              );
            },
          ),
          SheetRow(
            label: l10n.projectRoutinesAdd,
            onTap: () {
              Navigator.of(sheet).pop();
              unawaited(
                showRoutineCreateSheet(context, projectId: widget.projectId),
              );
            },
          ),
          SheetRow(
            label: l10n.projectMenuSaveTemplate,
            onTap: () {
              Navigator.of(sheet).pop();
              unawaited(saveProjectAsTemplate(context, ref, widget.projectId));
            },
          ),
          SheetRow(
            label: l10n.projectMenuEditTasks,
            onTap: () {
              Navigator.of(sheet).pop();
              setState(() => _editing = true);
            },
          ),
          SizedBox(height: sheet.tokens.space.md),
        ],
      ),
    );
  }

  ProjectStats _stats(Project project) {
    final settings = ref.watch(taskListSettingsProvider);
    final tasks = ref.watch(projectTasksProvider(project.id)).value ?? [];
    return ProjectStats.fromTasks(
      tasks,
      defaultMinutes: settings.defaultMinutes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final project = ref.watch(projectByIdProvider(widget.projectId));
    final value = project.value;
    final collapsed =
        ref.watch(projectCollapsedProvider(widget.projectId)).value ?? false;
    final today = ref.watch(todayProvider);
    final stats = value == null ? null : _stats(value);
    final flowLine = stats == null ? null : l10n.projectFlowLine(stats);

    final Widget body;
    if (project.isLoading) {
      body = const SizedBox.shrink();
    } else if (value == null) {
      body = EmptyState(title: l10n.projectNotFound);
    } else if (_editing) {
      body = ProjectEditList(project: value);
    } else if (collapsed) {
      body = const SizedBox.shrink();
    } else {
      body = ProjectTaskList(project: value);
    }

    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.space.xs,
                tokens.space.xs,
                tokens.space.pageGutter,
                tokens.space.xs,
              ),
              child: Row(
                children: [
                  if (!widget.embedded)
                    Tappable(
                      onTap: context.closeScreen,
                      semanticLabel: l10n.actionBack,
                      child: AppIcon(
                        AppIcons.chevronLeft,
                        color: tokens.colors.text,
                      ),
                    ),
                  if (value != null && stats != null)
                    Expanded(
                      child: _Title(
                        project: value,
                        collapsed: collapsed,
                        onTap: _editing
                            ? null
                            : () => unawaited(
                                _toggleCollapsed(collapsed: collapsed),
                              ),
                        onLongPress: () => setState(() => _editing = true),
                      ),
                    )
                  else
                    const Spacer(),
                  if (_editing)
                    AppButton(
                      label: l10n.editDone,
                      small: true,
                      onPressed: () => setState(() => _editing = false),
                    )
                  else if (value != null)
                    AppIconButton(
                      icon: AppIcons.more,
                      onPressed: () => unawaited(_showMenu()),
                      semanticLabel: l10n.projectMenu,
                      size: 40,
                      style: IconButtonStyle.soft,
                    ),
                ],
              ),
            ),
            if (value != null && stats != null && !stats.isEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  tokens.space.pageGutter,
                  0,
                  tokens.space.pageGutter,
                  tokens.space.xs,
                ),
                child: AppProgressBar(
                  value: stats.progress,
                  color:
                      tokens.projectPalette[(value.color ?? 0) %
                          tokens.projectPalette.length],
                ),
              ),
            if (value != null)
              _FactsLine(
                facts: [
                  ?flowLine,
                  ...l10n.projectFacts(value, today),
                  if (deadlineIsLocked(
                    ref.watch(lockedRangesProvider),
                    value.deadline,
                  ))
                    l10n.lockedDeadlineWarning,
                ],
              ),
            if (value != null) PaceLine(project: value, withActions: true),
            if (value != null && !_editing)
              ProjectRoutinesStrip(projectId: value.id),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// The name of the project with its colour dot: a tap folds the list, a long
/// press starts editing (DECISIONS D6).
class _Title extends StatelessWidget {
  const new({
    required this.project,
    required this.collapsed,
    required this.onTap,
    required this.onLongPress,
  });

  final Project project;
  final bool collapsed;
  final VoidCallback? onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final palette = tokens.projectPalette;
    final emoji = project.emoji;
    return Tappable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: project.name,
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: palette[(project.color ?? 0) % palette.length],
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: tokens.space.xs),
          Expanded(
            child: Text(
              emoji == null ? project.name : '$emoji ${project.name}',
              style: tokens.typography.heading,
            ),
          ),
          if (collapsed)
            AppIcon(
              AppIcons.chevronRight,
              size: 16,
              color: tokens.colors.textSecondary,
              semanticLabel: l10n.projectExpand,
            ),
        ],
      ),
    );
  }
}

/// The quiet line under the header: deadline and pick mode of the project.
class _FactsLine extends StatelessWidget {
  const new({required this.facts});

  final List<String> facts;

  @override
  Widget build(BuildContext context) {
    if (facts.isEmpty) return const SizedBox.shrink();
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        tokens.space.xs,
      ),
      child: Text(facts.join(' · '), style: tokens.typography.meta),
    );
  }
}
