import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

part 'inbox_providers.g.dart';

/// The live tasks that belong to no project, in order (done ones too).
@riverpod
Stream<List<Task>> inboxTasks(Ref ref) =>
    ref.watch(taskRepositoryProvider).watchInbox();

/// How many open tasks wait in the Inbox.
@riverpod
int inboxOpenCount(Ref ref) =>
    ref.watch(inboxTasksProvider).value?.where((t) => !t.isDone).length ?? 0;
