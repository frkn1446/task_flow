import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/engines/search/search.dart';

/// Builds what the search looks through (ROADMAP 1.9.3): live tasks,
/// projects, routines and steps. Drift rows stay in this class.
class SearchRepository {
  const new(this._db);

  final AppDatabase _db;

  static SearchStatus _status(String value) => switch (value) {
    'done' => SearchStatus.done,
    'waiting' => SearchStatus.waiting,
    _ => SearchStatus.open,
  };

  /// Every searchable thing that is not in the trash.
  Future<List<SearchItem>> items() async {
    final projects = await (_db.select(
      _db.projects,
    )..where((t) => t.deletedAt.isNull())).get();
    final projectNames = {for (final p in projects) p.id: p.name};
    final tasks = await (_db.select(
      _db.tasks,
    )..where((t) => t.deletedAt.isNull())).get();
    final taskTitles = {for (final t in tasks) t.id: t.title};
    final routines = await (_db.select(
      _db.routines,
    )..where((t) => t.deletedAt.isNull())).get();
    final steps = await (_db.select(
      _db.checklistItems,
    )..where((t) => t.deletedAt.isNull())).get();

    return [
      for (final t in tasks)
        SearchItem(
          kind: SearchKind.task,
          id: t.id,
          title: t.title,
          body: t.notes,
          parent: projectNames[t.projectId],
          status: _status(t.status),
          estimateMin: t.estimateMin,
          priority: t.priority,
          deadline: t.deadline == null ? null : LogicalDate.parse(t.deadline!),
          contextMask: t.contextMask,
        ),
      for (final p in projects)
        SearchItem(
          kind: SearchKind.project,
          id: p.id,
          title: p.name,
          body: p.description,
        ),
      for (final r in routines)
        SearchItem(
          kind: SearchKind.routine,
          id: r.id,
          title: r.title,
          body: r.notes,
        ),
      for (final s in steps)
        if (taskTitles.containsKey(s.taskId))
          SearchItem(
            kind: SearchKind.checklistItem,
            id: s.taskId,
            title: s.title,
            parent: taskTitles[s.taskId],
          ),
    ];
  }

  /// [items] as a live query.
  Stream<List<SearchItem>> watch() async* {
    yield await items();
    await for (final _ in _db.tableUpdates(
      TableUpdateQuery.onAllTables(_db.allTables),
    )) {
      yield await items();
    }
  }
}
