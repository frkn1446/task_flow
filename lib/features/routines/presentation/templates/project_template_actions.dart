import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/project_payload.dart';
import 'package:task_flow/features/routines/domain/routine_template.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Saves project [projectId] (type and open tasks) as a template named after
/// it (ROADMAP 1.5.9) and says so, with "Geri al".
Future<void> saveProjectAsTemplate(
  BuildContext context,
  WidgetRef ref,
  String projectId,
) async {
  final l10n = AppLocalizations.of(context);
  final templates = ref.read(templateRepositoryProvider);
  final undo = ref.read(undoSnackbarServiceProvider);
  try {
    final project = await ref.read(projectRepositoryProvider).get(projectId);
    if (project == null) return;
    final tasks = await ref
        .read(taskRepositoryProvider)
        .getForProject(projectId);
    final payload = ProjectPayload(
      name: project.name,
      type: project.type.storageName,
      poolPick: project.poolPick?.storageName,
      tasks: [
        for (final t in tasks)
          if (!t.isDone)
            TaskPayload(
              title: t.title,
              estimateMin: t.estimateMin,
              priority: t.priority,
              notes: t.notes,
            ),
      ],
    );
    final saved = await templates.save(
      name: project.name,
      kind: TemplateKind.project,
      payload: payload.toJson(),
    );
    await undo.show(
      l10n.projectTemplateSaved,
      onUndo: () => templates.delete(saved.id),
    );
  } on Object catch (error, stack) {
    ref
        .read(appLoggerProvider)
        .error(
          'routines',
          'Saving project $projectId as a template failed',
          error: error,
          stackTrace: stack,
        );
  }
}

/// Creates a project named [name] from a project template: the type and
/// the tasks. Returns the new project.
Future<Project> createProjectFromTemplate(
  WidgetRef ref,
  Template template, {
  required String name,
}) async {
  final payload = ProjectPayload.fromJson(template.payload);
  final project = await ref
      .read(projectRepositoryProvider)
      .create(
        name: name,
        type: ProjectType.fromStorage(payload.type),
        poolPick: payload.poolPick == null
            ? null
            : PoolPick.fromStorage(payload.poolPick!),
      );
  final tasks = ref.read(taskRepositoryProvider);
  for (final task in payload.tasks) {
    await tasks.create(
      title: task.title,
      projectId: project.id,
      estimateMin: task.estimateMin,
      priority: task.priority,
      notes: task.notes,
    );
  }
  return project;
}
