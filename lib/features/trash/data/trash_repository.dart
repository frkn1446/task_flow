import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/trash/domain/trash_entry.dart';

/// The trash (ROADMAP 1.9.1, DECISIONS C10): everything deleted softly, with
/// restore, purge for good, "empty" and the cleanup after the retention
/// period. Drift rows stay inside this class.
class TrashRepository {
  new(
    this._db,
    this._clock,
    this._projects,
    this._tasks,
    this._routines,
    this._attachments,
  );

  final AppDatabase _db;
  final Clock _clock;
  final ProjectRepository _projects;
  final TaskRepository _tasks;
  final RoutineRepository _routines;
  final AttachmentRepository _attachments;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  static DateTime _at(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();

  /// The trash, newest deletion first. Tasks that went with their project
  /// (same deletion time) and files of a deleted task are not listed apart:
  /// they come and go with their owner.
  Future<List<TrashEntry>> entries() async {
    final entries = <TrashEntry>[];

    final projects = await (_db.select(
      _db.projects,
    )..where((t) => t.deletedAt.isNotNull())).get();
    final deletedProjects = {for (final p in projects) p.id: p.deletedAt!};
    for (final p in projects) {
      entries.add(
        TrashEntry(
          kind: TrashKind.project,
          id: p.id,
          title: p.name,
          deletedAt: _at(p.deletedAt!),
        ),
      );
    }

    final allProjects = await _db.select(_db.projects).get();
    final projectNames = {for (final p in allProjects) p.id: p.name};
    final tasks = await (_db.select(
      _db.tasks,
    )..where((t) => t.deletedAt.isNotNull())).get();
    final deletedTaskIds = <String>{};
    for (final t in tasks) {
      deletedTaskIds.add(t.id);
      final withProject = deletedProjects[t.projectId] == t.deletedAt;
      if (withProject) continue;
      entries.add(
        TrashEntry(
          kind: TrashKind.task,
          id: t.id,
          title: t.title,
          subtitle: projectNames[t.projectId],
          deletedAt: _at(t.deletedAt!),
        ),
      );
    }
    final taskTitles = {
      for (final t in await _db.select(_db.tasks).get()) t.id: t.title,
    };

    final routines = await (_db.select(
      _db.routines,
    )..where((t) => t.deletedAt.isNotNull())).get();
    final deletedRoutineIds = {for (final r in routines) r.id};
    for (final r in routines) {
      entries.add(
        TrashEntry(
          kind: TrashKind.routine,
          id: r.id,
          title: r.title,
          deletedAt: _at(r.deletedAt!),
        ),
      );
    }

    final items = await (_db.select(
      _db.checklistItems,
    )..where((t) => t.deletedAt.isNotNull())).get();
    for (final i in items) {
      if (deletedTaskIds.contains(i.taskId)) continue;
      entries.add(
        TrashEntry(
          kind: TrashKind.checklistItem,
          id: i.id,
          title: i.title,
          subtitle: taskTitles[i.taskId],
          deletedAt: _at(i.deletedAt!),
        ),
      );
    }

    final files = await (_db.select(
      _db.attachments,
    )..where((t) => t.deletedAt.isNotNull())).get();
    for (final a in files) {
      if (deletedTaskIds.contains(a.ownerId) ||
          deletedRoutineIds.contains(a.ownerId)) {
        continue;
      }
      entries.add(
        TrashEntry(
          kind: TrashKind.attachment,
          id: a.id,
          title: a.fileName,
          subtitle: taskTitles[a.ownerId],
          deletedAt: _at(a.deletedAt!),
        ),
      );
    }

    entries.sort((a, b) => b.deletedAt.compareTo(a.deletedAt));
    return entries;
  }

  /// [entries] as a live query.
  Stream<List<TrashEntry>> watch() async* {
    yield await entries();
    await for (final _ in _db.tableUpdates(
      TableUpdateQuery.onAllTables(_db.allTables),
    )) {
      yield await entries();
    }
  }

  /// Takes one entry back out of the trash. A task whose project is still in
  /// the trash goes to the Inbox.
  Future<void> restore(TrashEntry entry) async {
    switch (entry.kind) {
      case TrashKind.project:
        await _projects.restore(entry.id);
      case TrashKind.routine:
        await _routines.restore(entry.id);
      case TrashKind.task:
        await _restoreTask(entry.id);
      case TrashKind.attachment:
        await _attachments.restore(entry.id);
      case TrashKind.checklistItem:
        await (_db.update(
          _db.checklistItems,
        )..where((t) => t.id.equals(entry.id))).write(
          ChecklistItemsCompanion(
            deletedAt: const Value(null),
            updatedAt: Value(_nowMs),
          ),
        );
    }
  }

  Future<void> _restoreTask(String id) async {
    final row = await (_db.select(
      _db.tasks,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    final projectId = row.projectId;
    var inbox = false;
    if (projectId != null) {
      final project = await (_db.select(
        _db.projects,
      )..where((t) => t.id.equals(projectId))).getSingleOrNull();
      inbox = project == null || project.deletedAt != null;
    }
    if (inbox) {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(projectId: const Value(null), updatedAt: Value(_nowMs)),
      );
    }
    await _tasks.restore(id);
  }

  /// Removes one entry for good, with what belongs to it.
  Future<void> purge(TrashEntry entry) => _db.transaction(() async {
    switch (entry.kind) {
      case TrashKind.project:
        await _purgeProject(entry.id);
      case TrashKind.routine:
        await _purgeRoutine(entry.id);
      case TrashKind.task:
        await _purgeTask(entry.id);
      case TrashKind.attachment:
        await _attachments.purge(entry.id);
      case TrashKind.checklistItem:
        await (_db.delete(
          _db.checklistItems,
        )..where((t) => t.id.equals(entry.id))).go();
    }
  });

  Future<void> _purgeTask(String id) async {
    await (_db.delete(
      _db.checklistItems,
    )..where((t) => t.taskId.equals(id))).go();
    await (_db.delete(_db.taskTags)..where((t) => t.taskId.equals(id))).go();
    await _purgeOwnerFiles(id);
    await _purgeTimers('task', id);
    await (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();
  }

  Future<void> _purgeProject(String id) async {
    final tasks = await (_db.select(
      _db.tasks,
    )..where((t) => t.projectId.equals(id))).get();
    for (final t in tasks) {
      await _purgeTask(t.id);
    }
    await _purgeOwnerFiles(id);
    await (_db.delete(_db.projects)..where((t) => t.id.equals(id))).go();
  }

  Future<void> _purgeRoutine(String id) async {
    final steps = await (_db.select(
      _db.routineSteps,
    )..where((t) => t.routineId.equals(id))).get();
    for (final s in steps) {
      await _purgeOwnerFiles(s.id);
      await _purgeTimers('routine_step', s.id);
    }
    await (_db.delete(
      _db.routineSteps,
    )..where((t) => t.routineId.equals(id))).go();
    await (_db.delete(
      _db.routineLogs,
    )..where((t) => t.routineId.equals(id))).go();
    await (_db.delete(
      _db.workoutSetLogs,
    )..where((t) => t.routineId.equals(id))).go();
    await (_db.delete(
      _db.routinePauses,
    )..where((t) => t.routineId.equals(id))).go();
    await _purgeOwnerFiles(id);
    await _purgeTimers('routine', id);
    await (_db.delete(_db.routines)..where((t) => t.id.equals(id))).go();
  }

  Future<void> _purgeOwnerFiles(String ownerId) async {
    final files = await (_db.select(
      _db.attachments,
    )..where((t) => t.ownerId.equals(ownerId))).get();
    for (final f in files) {
      await _attachments.purge(f.id);
    }
  }

  Future<void> _purgeTimers(String type, String id) => (_db.delete(
    _db.timerSessions,
  )..where((t) => t.targetType.equals(type) & t.targetId.equals(id))).go();

  /// Removes everything in the trash for good; returns how many entries.
  Future<int> empty() async {
    final all = await entries();
    for (final e in all) {
      await purge(e);
    }
    return all.length;
  }

  /// Removes what has been in the trash longer than [retentionDays];
  /// returns how many entries went.
  Future<int> cleanup(int retentionDays) async {
    final cutoff = _clock.now().subtract(Duration(days: retentionDays));
    final old = (await entries()).where((e) => e.deletedAt.isBefore(cutoff));
    var count = 0;
    for (final e in old.toList()) {
      await purge(e);
      count++;
    }
    return count;
  }
}
