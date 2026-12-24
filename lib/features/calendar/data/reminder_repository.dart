import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/calendar/domain/reminder.dart';

/// Reminders set from the calendar (ROADMAP 2.4.4). Deleting is soft.
class ReminderRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  SimpleSelectStatement<$RemindersTable, ReminderRow> _live() =>
      _db.select(_db.reminders)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm.asc(t.date),
          (t) => OrderingTerm.asc(t.timeMin),
          (t) => OrderingTerm.asc(t.id),
        ]);

  Future<List<Reminder>> getAll() async =>
      (await _live().get()).map(_toModel).toList();

  Stream<List<Reminder>> watchAll() =>
      _live().watch().map((rows) => rows.map(_toModel).toList());

  /// Adds a reminder. A blank [title] or a time outside the day throws.
  Future<Reminder> add({
    required LogicalDate date,
    required String title,
    int? timeMin,
    String? taskId,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(title, 'title', 'blank');
    if (timeMin != null && (timeMin < 0 || timeMin >= 24 * 60)) {
      throw ArgumentError.value(timeMin, 'timeMin', 'outside the day');
    }
    final id = _ids.newId();
    final now = _nowMs;
    await _db
        .into(_db.reminders)
        .insert(
          RemindersCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            date: date.toIso(),
            title: trimmed,
            timeMin: Value(timeMin),
            taskId: Value(taskId),
          ),
        );
    return _toModel(
      await (_db.select(
        _db.reminders,
      )..where((t) => t.id.equals(id))).getSingle(),
    );
  }

  /// The hour (minutes after midnight) task [taskId] has on [date].
  Future<int?> timeOfTask(String taskId, LogicalDate? date) async {
    if (date == null) return null;
    final rows =
        await (_live()..where(
              (t) =>
                  t.taskId.equals(taskId) &
                  t.date.equals(date.toIso()) &
                  t.timeMin.isNotNull(),
            ))
            .get();
    return rows.firstOrNull?.timeMin;
  }

  /// The time of a task: its one reminder, on the day it is planned for.
  /// Without a [date] or [timeMin] the task has no time (DNT-34 E).
  Future<void> setForTask(
    String taskId, {
    required String title,
    LogicalDate? date,
    int? timeMin,
  }) async {
    final rows = await (_live()..where((t) => t.taskId.equals(taskId))).get();
    final timed = date != null && timeMin != null;
    var kept = false;
    for (final r in rows) {
      if (timed &&
          !kept &&
          r.date == date.toIso() &&
          r.timeMin == timeMin &&
          r.title == title.trim()) {
        kept = true;
      } else {
        await remove(r.id);
      }
    }
    if (timed && !kept) {
      await add(date: date, title: title, timeMin: timeMin, taskId: taskId);
    }
  }

  Future<void> remove(String id) async {
    await (_db.update(_db.reminders)..where((t) => t.id.equals(id))).write(
      RemindersCompanion(
        updatedAt: Value(_nowMs),
        deviceId: Value(await _deviceId()),
        deletedAt: Value(_nowMs),
      ),
    );
  }

  Reminder _toModel(ReminderRow r) => Reminder(
    id: r.id,
    date: LogicalDate.parse(r.date),
    title: r.title,
    timeMin: r.timeMin,
    taskId: r.taskId,
  );
}
