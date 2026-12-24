import 'package:drift/drift.dart';
import 'package:task_flow/core/db/app_database.dart';

/// Keeps the hour of a task when its day moves from [from] to [to] (ISO
/// dates): the hour is a reminder row on the planned day (DNT-34 E). A task
/// taken out of the plan leaves the row where it is; it does not count until
/// the task is back on that day.
Future<void> moveTaskTime(
  AppDatabase db,
  String taskId, {
  required String? from,
  required String? to,
  required int now,
  required String deviceId,
}) async {
  if (from == null || to == null || from == to) return;
  await (db.update(db.reminders)..where(
        (t) =>
            t.taskId.equals(taskId) &
            t.date.equals(from) &
            t.deletedAt.isNull(),
      ))
      .write(
        RemindersCompanion(
          date: Value(to),
          updatedAt: Value(now),
          deviceId: Value(deviceId),
        ),
      );
}
