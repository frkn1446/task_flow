import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/detail/project_task_list.dart';
import 'package:task_flow/features/tasks/data/checklist_repository.dart';
import 'package:task_flow/features/tasks/data/tag_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_tile.dart';

import '../projects/projects_support.dart';

/// A running app showing one project with some tasks (ROADMAP 1.2.10).
class TasksApp {
  const new _(this.app, this.project);

  final ProjectsApp app;
  final Project project;

  WidgetTester get tester => app.tester;

  ProviderContainer get container => app.container;

  TaskRepository get tasks => container.read(taskRepositoryProvider);

  ChecklistRepository get checklist =>
      container.read(checklistRepositoryProvider);

  TagRepository get tags => container.read(tagRepositoryProvider);

  /// Starts the app on the page of a new project called "Tez" holding
  /// [titles] as tasks, in that order.
  static Future<TasksApp> open(
    WidgetTester tester, {
    List<String> titles = const ['Kaynak tara', 'Taslak yaz', 'Gözden geçir'],
    ProjectType type = ProjectType.sequential,
    String theme = 'sade',
    bool dark = false,
    double textScale = 1,
    Size size = const Size(400, 800),
    Future<void> Function(SettingsStore store)? configure,
    Future<void> Function(TasksApp app, List<Task> tasks)? mutate,
    bool openPage = true,
  }) async {
    // Seed while no page with live queries is open: a write from real
    // async time would wait forever on a query that needs the fake clock.
    final app = await ProjectsApp.launch(
      tester,
      location: neutralLocation,
      theme: theme,
      dark: dark,
      textScale: textScale,
      size: size,
    );
    late Project project;
    late List<Task> created;
    await app.run(() async {
      project = await app.repo.create(name: 'Tez', type: type);
      final repo = app.container.read(taskRepositoryProvider);
      created = [
        for (final title in titles)
          await repo.create(title: title, projectId: project.id),
      ];
    });
    final result = TasksApp._(app, project);
    if (mutate != null) await app.run(() => mutate(result, created));
    if (configure != null) {
      // The settings are watched all the time: write them in fake time.
      await result.write(
        () => configure(app.container.read(settingsStoreProvider)),
      );
    }
    if (openPage) await result.goToProject();
    return result;
  }

  /// Runs a write while pages are open. The write runs in the test's own
  /// (fake) time and is flushed by pumping; real async time would wait
  /// forever on the live queries of the open pages.
  Future<void> write(Future<void> Function() action) async {
    unawaited(action());
    await tester.pumpAndSettle();
  }

  Future<void> goToProject() async {
    app.router.go('/projects');
    await tester.pumpAndSettle();
    await tester.tap(find.text(project.name).first);
    await tester.pumpAndSettle();
  }

  /// The live tasks of the project, in order.
  Future<List<Task>> all() async =>
      (await tester.runAsync(() => tasks.getForProject(project.id)))!;

  Future<List<String>> titles() async => [for (final t in await all()) t.title];

  Future<Task> byTitle(String title) async =>
      (await all()).firstWhere((t) => t.title == title);

  /// Presses the check of [title] and plays the whole completion: the
  /// preview, the write and the slide out.
  Future<void> tapCheck(String title) async {
    await tester.tap(bySpokenLabel(title));
    await tester.pump(completionPreview);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  /// Lets the 4 second "Geri al" bar run out.
  Future<void> letUndoExpire() async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  /// Opens the actions sheet of the row of [title] with a long press.
  Future<void> openActions(String title) async {
    await tester.longPress(find.text(title));
    await tester.pumpAndSettle();
  }
}

/// Where a [taskLocation] page is.
String taskPage(Task task) => taskLocation(task.id);
