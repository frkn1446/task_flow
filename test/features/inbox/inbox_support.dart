import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

import '../tasks/tasks_support.dart';

/// The app on the Projeler tab with a project "Tez" and [inbox] titles in
/// the Inbox.
Future<TasksApp> openInbox(
  WidgetTester tester, {
  List<String> inbox = const [],
  String theme = 'sade',
  bool dark = false,
  double textScale = 1,
  bool showInbox = false,
}) async {
  final app = await TasksApp.open(
    tester,
    titles: const [],
    openPage: false,
    theme: theme,
    dark: dark,
    textScale: textScale,
    mutate: (app, _) async {
      for (final title in inbox) {
        await app.tasks.create(title: title);
      }
    },
  );
  app.app.router.go('/projects');
  await tester.pumpAndSettle();
  if (showInbox) {
    await tester.tap(find.byKey(const ValueKey('inbox-row')));
    await tester.pumpAndSettle();
  }
  return app;
}

/// Lets a database write started by the UI finish, then repaints.
Future<void> settleDb(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

/// The live Inbox tasks, in order.
Future<List<Task>> inboxOf(TasksApp app) async =>
    (await app.tester.runAsync(() => app.tasks.watchInbox().first))!;
