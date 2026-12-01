import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/features/projects/domain/project.dart';

/// The groups of the Projeler tab, in display order (DESIGN §3.8, DNT-14).
enum ProjectGroup {
  active,
  onHold,
  someday,

  /// "Vakit kalırsa" pools, a group of their own.
  pool,

  /// Collapsed by default.
  archived,
}

/// The group a project is shown in: archived ones always go to the archive,
/// pools to their own group, the rest by status.
ProjectGroup groupOf(Project project) {
  if (project.isArchived) return ProjectGroup.archived;
  if (project.isPool) return ProjectGroup.pool;
  return switch (project.status) {
    ProjectStatus.active => ProjectGroup.active,
    ProjectStatus.onHold => ProjectGroup.onHold,
    ProjectStatus.someday => ProjectGroup.someday,
    ProjectStatus.archived => ProjectGroup.archived,
  };
}

/// Splits [projects] (already in display order) into the groups; empty
/// groups are left out and the map iterates in [ProjectGroup] order.
Map<ProjectGroup, List<Project>> groupProjects(Iterable<Project> projects) {
  final groups = {for (final group in ProjectGroup.values) group: <Project>[]};
  for (final project in projects) {
    groups[groupOf(project)]!.add(project);
  }
  return {
    for (final entry in groups.entries)
      if (entry.value.isNotEmpty) entry.key: entry.value,
  };
}

/// Days from [today] to the project deadline: positive = days left, 0 = due
/// today, negative = overdue. `null` without a deadline.
int? daysUntilDeadline(Project project, LogicalDate today) =>
    project.deadline?.daysSince(today);
