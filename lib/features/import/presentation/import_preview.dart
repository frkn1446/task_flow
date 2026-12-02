import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/plan_import/plan_import.dart';
import 'package:task_flow/core/format/duration_format.dart';
import 'package:task_flow/core/format/minutes.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/import/domain/import_target.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/tasks/presentation/task_labels.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// What the person is about to create (ROADMAP 1.4.4): the parsed projects,
/// tasks and sub-steps, then the warnings.
class ImportPreview extends StatelessWidget {
  const new({required this.plan, required this.target, super.key});

  final PlanImport plan;
  final ImportTarget target;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    if (plan.isEmpty && plan.warnings.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.space.md),
        child: Text(l10n.importPreviewEmpty, style: tokens.typography.meta),
      );
    }
    final byHeadings = target is ImportByHeadings;
    final projects = byHeadings
        ? plan.groups.where((g) => g.name != null).length
        : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.importSummary(projects, plan.taskCount, plan.stepCount),
          style: tokens.typography.bodyStrong,
        ),
        if (!byHeadings && plan.groups.any((g) => g.name != null))
          Padding(
            padding: EdgeInsets.only(top: tokens.space.xxs),
            child: Text(
              l10n.importHeadingsIgnored,
              style: tokens.typography.caption,
            ),
          ),
        for (final group in plan.groups) ...[
          SizedBox(height: tokens.space.sm),
          if (byHeadings)
            Row(
              children: [
                Flexible(
                  child: Text(
                    group.name ?? l10n.importGroupInbox,
                    style: tokens.typography.heading,
                  ),
                ),
                if (group.pool) ...[
                  SizedBox(width: tokens.space.xs),
                  AppChip(l10n.importGroupPool, tonalIndex: 1),
                ],
              ],
            ),
          for (final task in group.tasks) _TaskLine(task: task),
        ],
        if (plan.warnings.isNotEmpty) ...[
          SizedBox(height: tokens.space.md),
          Semantics(
            header: true,
            child: Text(
              l10n.importWarningsTitle,
              style: tokens.typography.bodyStrong,
            ),
          ),
          for (final warning in plan.warnings)
            Padding(
              padding: EdgeInsets.only(top: tokens.space.xxs),
              child: Text(
                _warningText(l10n, warning),
                style: tokens.typography.caption.copyWith(
                  color: tokens.colors.danger,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

String _warningText(AppLocalizations l10n, ImportWarning w) => switch (w.kind) {
  ImportWarningKind.badDate => l10n.importWarnBadDate(w.line, w.text),
  ImportWarningKind.badDuration => l10n.importWarnBadDuration(w.line, w.text),
  ImportWarningKind.unknownValue => l10n.importWarnUnknownValue(w.line, w.text),
  ImportWarningKind.duplicateTag => l10n.importWarnDuplicateTag(w.line, w.text),
  ImportWarningKind.emptyTitle => l10n.importWarnEmptyTitle(w.line),
  ImportWarningKind.orphanNote => l10n.importWarnOrphanNote(w.line, w.text),
  ImportWarningKind.emptyHeading => l10n.importWarnEmptyHeading(w.line),
};

class _TaskLine extends StatelessWidget {
  const new({required this.task});

  final ImportedTask task;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final chips = <String>[
      if (task.estimateMin != null) formatMinutes(Minutes(task.estimateMin!)),
      if (task.priority != null)
        l10n.priorityTitle(PrioritySystem.three, task.priority!.clamp(1, 3)),
      if (task.deadline != null) l10n.shortDate(task.deadline!),
      if (task.targetTotal != null)
        '${_number(task.targetTotal!)} ${task.targetUnit}',
      if (task.steps.isNotEmpty) l10n.importStepCount(task.steps.length),
    ];
    return Padding(
      padding: EdgeInsets.only(top: tokens.space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(task.title, style: tokens.typography.body),
          if (chips.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: tokens.space.xxs),
              child: Wrap(
                spacing: tokens.space.xxs + 2,
                runSpacing: tokens.space.xxs,
                children: [for (final chip in chips) AppChip(chip)],
              ),
            ),
          for (final step in task.steps)
            Padding(
              padding: EdgeInsets.only(
                left: tokens.space.md,
                top: tokens.space.xxs,
              ),
              child: Text('· $step', style: tokens.typography.caption),
            ),
        ],
      ),
    );
  }
}

String _number(double value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';
