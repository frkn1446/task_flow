import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/engines/plan_import/plan_import.dart';
import 'package:task_flow/features/import/domain/import_target.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/tasks/data/checklist_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

/// Saves a parsed plan (ENGINES §13) through the ordinary repositories, in
/// one transaction: either everything is created or nothing.
class PlanImporter {
  const new(this._db, this._projects, this._tasks, this._checklist);

  final AppDatabase _db;
  final ProjectRepository _projects;
  final TaskRepository _tasks;
  final ChecklistRepository _checklist;

  Future<ImportSummary> apply(PlanImport plan, ImportTarget target) =>
      _db.transaction(() async {
        var projects = 0;
        var tasks = 0;
        var steps = 0;
        for (final group in plan.groups) {
          final String? projectId;
          switch (target) {
            case ImportToProject(projectId: final id):
              projectId = id;
            case ImportToInbox():
              projectId = null;
            case ImportByHeadings():
              if (group.name == null) {
                projectId = null;
              } else {
                final project = await _projects.create(
                  name: group.name!,
                  type: group.pool ? ProjectType.pool : ProjectType.sequential,
                );
                projectId = project.id;
                projects++;
              }
          }
          for (final item in group.tasks) {
            final task = await _tasks.create(
              title: item.title,
              projectId: projectId,
              estimateMin: item.estimateMin,
              priority: item.priority,
              deadline: item.deadline,
              notes: item.notes,
              repeatable: item.repeatable,
              energy: _energy(item.energy),
              contextMask: TaskContext.toMask([
                for (final c in item.contexts) _context(c),
              ]),
              targetUnit: item.targetUnit,
              targetTotal: item.targetTotal,
            );
            tasks++;
            for (final step in item.steps) {
              await _checklist.add(task.id, step);
              steps++;
            }
          }
        }
        return ImportSummary(projects: projects, tasks: tasks, steps: steps);
      });

  static TaskEnergy? _energy(ImportEnergy? energy) => switch (energy) {
    null => null,
    ImportEnergy.low => TaskEnergy.low,
    ImportEnergy.medium => TaskEnergy.medium,
    ImportEnergy.high => TaskEnergy.high,
  };

  static TaskContext _context(ImportContext context) => switch (context) {
    ImportContext.phone => TaskContext.phone,
    ImportContext.computer => TaskContext.computer,
    ImportContext.home => TaskContext.home,
    ImportContext.outside => TaskContext.outside,
  };
}
