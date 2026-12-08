import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/domain/project_groups.dart';
import 'package:task_flow/features/projects/domain/project_stats.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// One project in the Projeler tab as a card: a stripe of its colour, the
/// name, the progress bar, then the quiet facts, each of which wraps instead
/// of being cut; and the actions of the mode it is shown in (open, drag to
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
    final type = tokens.typography;
    final colors = tokens.colors;
    final l10n = AppLocalizations.of(context);
    final palette = tokens.projectPalette;
    final color = palette[(project.color ?? 0) % palette.length];
    final days = daysUntilDeadline(project, today);
    final overdue = (days ?? 0) < 0;
    final emoji = project.emoji;
    final name = emoji == null ? project.name : '$emoji ${project.name}';
    final hasStats = stats != null && !stats!.isEmpty;

    final facts = <Widget>[
      if (stats != null)
        Text(
          l10n.projectFlowLine(stats!) ?? l10n.projectNoTasks,
          style: type.meta,
        ),
      if (project.deadline != null)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(
              AppIcons.calendar,
              size: 14,
              color: overdue ? colors.danger : colors.textSecondary,
            ),
            SizedBox(width: tokens.space.xxs),
            Flexible(
              child: Text(
                '${l10n.shortDate(project.deadline!)} · '
                '${l10n.deadlineRelative(days!)}',
                style: overdue
                    ? type.meta.copyWith(
                        color: colors.danger,
                        fontWeight: FontWeight.w700,
                      )
                    : type.meta,
              ),
            ),
          ],
        ),
      if (project.isPool && project.poolPick != null)
        Text(l10n.pickTitle(project.poolPick!), style: type.meta),
    ];

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: type.bodyStrong),
        if (hasStats) ...[
          SizedBox(height: tokens.space.xs),
          AppProgressBar(value: stats!.progress, color: color),
        ],
        if (facts.isNotEmpty) ...[
          SizedBox(height: tokens.space.xs),
          Wrap(
            spacing: tokens.space.md,
            runSpacing: tokens.space.xxs,
            children: facts,
          ),
        ],
      ],
    );

    final handle = reorderIndex;
    return AppCard(
      key: selected ? const ValueKey('project-selected') : null,
      stripe: color,
      selected: selected,
      semanticLabel: project.name,
      onTap: handle == null ? onOpen : null,
      onLongPress: onEdit,
      child: Row(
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
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            // A card in reorder mode still opens by a tap on its text.
            child: handle == null
                ? body
                : Tappable(
                    onTap: onOpen,
                    semanticLabel: name,
                    child: SizedBox(width: double.infinity, child: body),
                  ),
          ),
          if (onRestore != null)
            AppButton(
              label: l10n.projectRestoreFromArchive,
              kind: ButtonKind.soft,
              small: true,
              onPressed: onRestore,
            ),
        ],
      ),
    );
  }
}
