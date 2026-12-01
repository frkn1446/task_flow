import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/domain/project_groups.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Turkish texts for the projects domain enums and derived values.
extension ProjectLabels on AppLocalizations {
  String groupTitle(ProjectGroup group) => switch (group) {
    ProjectGroup.active => projectGroupActive,
    ProjectGroup.onHold => projectGroupOnHold,
    ProjectGroup.someday => projectGroupSomeday,
    ProjectGroup.pool => projectGroupPool,
    ProjectGroup.archived => projectGroupArchived,
  };

  String statusTitle(ProjectStatus status) => switch (status) {
    ProjectStatus.active => projectGroupActive,
    ProjectStatus.onHold => projectGroupOnHold,
    ProjectStatus.someday => projectGroupSomeday,
    ProjectStatus.archived => projectGroupArchived,
  };

  String typeTitle(ProjectType type) => switch (type) {
    ProjectType.sequential => projectTypeSequential,
    ProjectType.parallel => projectTypeParallel,
    ProjectType.pool => projectTypePool,
  };

  String pickTitle(PoolPick pick) => switch (pick) {
    PoolPick.next => projectPickNext,
    PoolPick.random => projectPickRandom,
  };

  /// "15 Aralık".
  String shortDate(LogicalDate date) =>
      projectDateShort(date.day, monthName('${date.month}'));

  /// "14 gün kaldı", "Bugün bitiyor" or "3 gün gecikti".
  String deadlineRelative(int daysLeft) {
    if (daysLeft == 0) return projectDueToday;
    return daysLeft > 0 ? projectDueIn(daysLeft) : projectOverdue(-daysLeft);
  }

  /// The quiet facts of a project card: deadline with days left, and for a
  /// pool its pick mode. Empty when there is nothing to say.
  List<String> projectFacts(Project project, LogicalDate today) {
    final days = daysUntilDeadline(project, today);
    return [
      if (project.deadline != null)
        '${shortDate(project.deadline!)} · ${deadlineRelative(days!)}',
      if (project.isPool && project.poolPick != null)
        pickTitle(project.poolPick!),
    ];
  }
}
