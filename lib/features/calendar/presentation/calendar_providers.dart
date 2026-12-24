import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/features/calendar/data/reminder_repository.dart';
import 'package:task_flow/features/calendar/domain/reminder.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

part 'calendar_providers.g.dart';

@Riverpod(keepAlive: true)
ReminderRepository reminderRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final meta = AppMetaStore(db);
  return ReminderRepository(
    db,
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
  );
}

/// Every live reminder, live.
@Riverpod(keepAlive: true)
Stream<List<Reminder>> reminders(Ref ref) =>
    ref.watch(reminderRepositoryProvider).watchAll();

/// The hour (minutes after midnight) of every open task that has one on its
/// planned day.
@riverpod
Map<String, int> taskTimes(Ref ref) {
  final planned = {
    for (final t in ref.watch(allTasksProvider).value ?? const <Task>[])
      if (t.isOpen) t.id: t.plannedDate,
  };
  return {
    for (final r in ref.watch(remindersProvider).value ?? const <Reminder>[])
      if (r.taskId != null && r.timeMin != null && planned[r.taskId] == r.date)
        r.taskId!: r.timeMin!,
  };
}
