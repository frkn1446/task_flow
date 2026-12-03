import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';

/// One finished thing in the history.
class LogbookEntry {
  const new({
    required this.id,
    required this.title,
    required this.date,
    required this.at,
    required this.isRoutine,
    this.subtitle,
  });

  final String id;
  final String title;

  /// The project of a task.
  final String? subtitle;

  /// The logical day it was finished on.
  final LogicalDate date;

  /// The instant it was finished (a routine: the end of its day).
  final DateTime at;
  final bool isRoutine;
}

/// The history (ROADMAP 1.9.5): finished tasks and routines, newest first,
/// ready to be grouped by day. Drift rows stay in this class.
class LogbookRepository {
  const new(this._db);

  final AppDatabase _db;

  static DateTime _endOfDay(LogicalDate date) =>
      DateTime(date.year, date.month, date.day, 23, 59);

  /// Finished things, newest first. [dayStartMinutes] decides the day a task
  /// finished late at night belongs to.
  Future<List<LogbookEntry>> entries({required int dayStartMinutes}) async {
    final projects = {
      for (final p in await _db.select(_db.projects).get()) p.id: p.name,
    };
    final tasks =
        await (_db.select(_db.tasks)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.status.equals('done') &
                  t.doneAt.isNotNull(),
            ))
            .get();
    final routines = {
      for (final r in await (_db.select(
        _db.routines,
      )..where((t) => t.deletedAt.isNull())).get())
        r.id: r.title,
    };
    final logs = await (_db.select(
      _db.routineLogs,
    )..where((t) => t.deletedAt.isNull() & t.outcome.equals('done'))).get();

    final entries = <LogbookEntry>[
      for (final t in tasks)
        LogbookEntry(
          id: t.id,
          title: t.title,
          subtitle: projects[t.projectId],
          date: logicalDate(
            DateTime.fromMillisecondsSinceEpoch(t.doneAt!),
            dayStartMinutes: dayStartMinutes,
          ),
          at: DateTime.fromMillisecondsSinceEpoch(t.doneAt!),
          isRoutine: false,
        ),
      for (final l in logs)
        if (routines.containsKey(l.routineId))
          LogbookEntry(
            id: l.routineId,
            title: routines[l.routineId]!,
            date: LogicalDate.parse(l.date),
            at: l.completedAt != null
                ? DateTime.fromMillisecondsSinceEpoch(l.completedAt!)
                : _endOfDay(LogicalDate.parse(l.date)),
            isRoutine: true,
          ),
    ]..sort((a, b) => b.at.compareTo(a.at));
    return entries;
  }

  /// [entries] as a live query.
  Stream<List<LogbookEntry>> watch({required int dayStartMinutes}) async* {
    yield await entries(dayStartMinutes: dayStartMinutes);
    await for (final _ in _db.tableUpdates(
      TableUpdateQuery.onAllTables(_db.allTables),
    )) {
      yield await entries(dayStartMinutes: dayStartMinutes);
    }
  }
}
