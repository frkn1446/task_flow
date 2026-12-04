import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/features/calendar/data/reminder_repository.dart';
import 'package:task_flow/features/calendar/domain/reminder.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';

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
