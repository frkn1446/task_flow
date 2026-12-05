import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/domain/project_groups.dart';
import 'package:task_flow/features/projects/domain/project_stats.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// One project in the Projeler tab: the theme's project header with the
/// quiet facts, and the actions of the mode it is shown in (open, drag to
/// reorder, bring back from the archive).
///
/// Progress and remaining time come from the project's tasks ([stats]).
class ProjectCard extends StatelessWidget {
  const new({
    required this.project,
    required this.today,
    required this.onOpen,
    this.onEdit,
    this.stats,
    this.reorderIndex,
    this.onRestore,
    this.selected = false,
    super.key,
  });

  final Project project;
  final LogicalDate today;
  final VoidCallback onOpen;

  /// Long press: the edit page (the tap opens the project's tasks).
  final VoidCallback? onEdit;

  /// Task numbers; `null` or empty hides the task facts.
  final ProjectStats? stats;

  /// Set in reorder mode: shows the drag handle for the list item at this
  /// index.
  final int? reorderIndex;

  /// Set for archived projects: shows "Arşivden çıkar".
  final VoidCallback? onRestore;

  /// The project open in the right pane of the tablet layout.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final facts = [
      ...l10n.projectFacts(project, today),
      ?(stats == null ? null : l10n.projectFlowLine(stats!)),
    ];
    final hasStats = stats != null && !stats!.isEmpty;
    final overdue = (daysUntilDeadline(project, today) ?? 0) < 0;
    final emoji = project.emoji;

    final header = ProjectHeader(
      name: emoji == null ? project.name : '$emoji ${project.name}',
      colorIndex: project.color ?? 0,
      meta: facts.isEmpty ? null : facts.join(' · '),
      progress: hasStats ? stats!.progress : null,
      tags: [
        for (final fact in facts)
          // Tonal family 3 is the warm one: overdue deadlines stand out.
          ProjectTag(fact, overdue && fact == facts.first ? 3 : 0),
      ],
      onTap: onOpen,
      onLongPress: onEdit,
    );

    final handle = reorderIndex;
    if (selected) {
      return Container(
        key: const ValueKey('project-selected'),
        decoration: BoxDecoration(
          color: tokens.colors.surfaceMuted,
          borderRadius: BorderRadius.circular(tokens.radii.card),
        ),
        child: header,
      );
    }
    if (handle == null && onRestore == null) return header;
    return Row(
      children: [
        if (handle != null)
          ReorderableDragStartListener(
            index: handle,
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
        Expanded(child: header),
        if (onRestore != null)
          AppButton(
            label: l10n.projectRestoreFromArchive,
            kind: ButtonKind.soft,
            small: true,
            onPressed: onRestore,
          ),
      ],
    );
  }
}
