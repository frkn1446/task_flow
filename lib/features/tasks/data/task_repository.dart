import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/db/session_closer.dart';
import 'package:task_flow/core/db/task_time.dart';
import 'package:task_flow/core/engines/fractional_index/fractional_index.dart';
import 'package:task_flow/core/engines/project_flow/project_flow.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

/// Reads and writes tasks (ROADMAP 1.2.1). Drift rows never leave this
/// class: everything outside sees the freezed [Task] (working guide §8).
///
/// `projectId == null` is the Inbox. Deleting is soft (`deleted_at`); the
/// tasks of a deleted project go to the trash with it (see
/// `ProjectRepository`).
///
/// The actions that change a task for the sake of a "Geri al" bar
/// ([complete], [skip], [postpone]) return the task as it was; hand it to
/// [restoreState] to undo.
class TaskRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;

  /// Id of this installation (`app_meta.device_id`).
  final Future<String> Function() _deviceId;

  SessionCloser get _sessions => SessionCloser(_db, _deviceId);

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  /// Live tasks in order: all of them, the ones of [projectId], or (with
  /// [inbox]) the Inbox.
  SimpleSelectStatement<$TasksTable, TaskRow> _query({
    String? projectId,
    bool inbox = false,
  }) => _db.select(_db.tasks)
    ..where(
      (t) =>
          t.deletedAt.isNull() &
          (inbox
              ? t.projectId.isNull()
              : projectId == null
              ? const Constant(true)
              : t.projectId.equals(projectId)),
    )
    ..orderBy([
      (t) => OrderingTerm.asc(t.sortKey),
      (t) => OrderingTerm.asc(t.id),
    ]);

  /// Every task that is not in the trash, ordered by `(sortKey, id)`.
  Stream<List<Task>> watchAll() => _query().watch().map(_toModels);

  /// The live tasks of [projectId] in order (done ones included).
  Stream<List<Task>> watchProject(String projectId) =>
      _query(projectId: projectId).watch().map(_toModels);

  /// The live tasks of the Inbox in order.
  Stream<List<Task>> watchInbox() => _query(inbox: true).watch().map(_toModels);

  Future<List<Task>> getForProject(String projectId) async =>
      _toModels(await _query(projectId: projectId).get());

  /// A live task, or `null`.
  Future<Task?> get(String id) async {
    final row = await (_db.select(
      _db.tasks,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  /// Live task by id as a stream (`null` once deleted).
  Stream<Task?> watch(String id) =>
      (_db.select(_db.tasks)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _toModel(row));

  /// Creates a task at the end of its project (or of the Inbox). Only
  /// [title] is required (ROADMAP 1.2.4: everything else is optional).
  Future<Task> create({
    required String title,
    String? projectId,
    int? estimateMin,
    int? priority,
    LogicalDate? deadline,
    LogicalDate? plannedDate,
    String? notes,
    bool repeatable = false,
    TaskEnergy? energy,
    int? contextMask,
    String? targetUnit,
    double? targetTotal,
    LogicalDate? targetStart,
  }) async {
    final trimmed = _validTitle(title);
    final siblings = await _query(
      projectId: projectId,
      inbox: projectId == null,
    ).get();
    final now = _nowMs;
    final id = _ids.newId();
    await _db
        .into(_db.tasks)
        .insert(
          TasksCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            title: trimmed,
            sortKey: keyBetween(
              siblings.isEmpty ? null : siblings.last.sortKey,
              null,
            ),
            projectId: Value(projectId),
            estimateMin: Value(_validMinutes(estimateMin)),
            priority: Value(_validPriority(priority)),
            deadline: Value(deadline?.toIso()),
            plannedDate: Value(plannedDate?.toIso()),
            notes: Value(_blankToNull(notes)),
            energy: Value(energy?.storageName),
            contextMask: Value(contextMask == 0 ? null : contextMask),
            targetUnit: Value(_blankToNull(targetUnit)),
            targetTotal: Value(targetTotal),
            targetStart: Value(
              targetTotal == null ? null : targetStart?.toIso(),
            ),
            repeatable: Value(await _mayRepeat(projectId, repeatable)),
          ),
        );
    return (await get(id))!;
  }

  /// Moves the task to the end of [projectId] (`null` = the Inbox). Its
  /// state stays; a repeatable task that lands outside a pool stops
  /// repeating (DNT-14). Returns the task as it was, for [restoreMove].
  Future<Task> moveToProject(String id, String? projectId) async {
    final before = await _require(id);
    final siblings = await _query(
      projectId: projectId,
      inbox: projectId == null,
    ).get();
    await _write(
      id,
      TasksCompanion(
        projectId: Value(projectId),
        sortKey: Value(
          keyBetween(siblings.isEmpty ? null : siblings.last.sortKey, null),
        ),
        repeatable: Value(await _mayRepeat(projectId, before.repeatable)),
      ),
    );
    return before;
  }

  /// Puts a task back where [moveToProject] found it.
  Future<void> restoreMove(Task before) => _write(
    before.id,
    TasksCompanion(
      projectId: Value(before.projectId),
      sortKey: Value(before.sortKey),
      repeatable: Value(before.repeatable),
    ),
  );

  /// Changes task [id] as it is right now, so two saves at the same moment
  /// do not undo each other. A task that is gone is left alone.
  Future<void> edit(String id, Task Function(Task task) change) =>
      _db.transaction(() async {
        final task = await get(id);
        if (task != null) await update(change(task));
      });

  /// Saves the editable fields of [task] (not its status, order, project
  /// or creation time). Throws for a blank title or an unknown id.
  Future<void> update(Task task) async {
    final trimmed = _validTitle(task.title);
    final current = await _require(task.id);
    await _moveTime(task.id, current.plannedDate, task.plannedDate);
    await _write(
      task.id,
      TasksCompanion(
        title: Value(trimmed),
        notes: Value(_blankToNull(task.notes)),
        url: Value(_blankToNull(task.url)),
        estimateMin: Value(_validMinutes(task.estimateMin)),
        priority: Value(_validPriority(task.priority)),
        deadline: Value(task.deadline?.toIso()),
        plannedDate: Value(task.plannedDate?.toIso()),
        energy: Value(task.energy?.storageName),
        contextMask: Value(task.contextMask == 0 ? null : task.contextMask),
        color: Value(task.color),
        emoji: Value(_blankToNull(task.emoji)),
        targetUnit: Value(_blankToNull(task.targetUnit)),
        targetTotal: Value(task.targetTotal),
        targetStart: Value(
          task.targetTotal == null ? null : task.targetStart?.toIso(),
        ),
        repeatable: Value(await _mayRepeat(current.projectId, task.repeatable)),
        localOnly: Value(task.localOnly),
        visibleOn: Value(
          task.visibleOn & DeviceVisibility.allDevices == 0
              ? DeviceVisibility.allDevices
              : task.visibleOn & DeviceVisibility.allDevices,
        ),
      ),
    );
  }

  /// Ticks the task. A one-off task becomes done; a repeatable pool item
  /// stays open and goes to the end of its pool (DNT-14). Returns the task
  /// as it was, for [restoreState]. Its open timer ends with it (DNT-34).
  Future<Task> complete(String id) => _db.transaction(() async {
    final before = await _require(id);
    await _sessions.closeTasks([id], _nowMs);
    if (before.repeatable) {
      final rest = (await _siblings(before)).where((t) => t.id != id);
      await _write(
        id,
        TasksCompanion(
          sortKey: Value(
            keyBetween(rest.isEmpty ? null : rest.last.sortKey, null),
          ),
        ),
      );
    } else {
      await _write(
        id,
        TasksCompanion(status: const Value('done'), doneAt: Value(_nowMs)),
      );
    }
    return before;
  });

  /// Unticks a done task: open again, in the place its key says.
  Future<void> reopen(String id) => _write(
    id,
    const TasksCompanion(status: Value('open'), doneAt: Value(null)),
  );

  /// Puts the task on hold, or takes it back ("Beklemede", DECISIONS D5).
  Future<void> setWaiting(String id, {required bool waiting}) =>
      _db.transaction(() async {
        if (waiting) await _sessions.closeTasks([id], _nowMs);
        await _write(
          id,
          TasksCompanion(status: Value(waiting ? 'waiting' : 'open')),
        );
      });

  /// Moves the active task behind the next open one ("Atla", DECISIONS D5).
  /// Returns the task as it was, or `null` when there is nothing to skip to.
  Future<Task?> skip(String id) => _db.transaction(() async {
    final before = await _require(id);
    final key = skipSortKey([
      for (final t in await _siblings(before)) t.flowTask,
    ], id);
    if (key == null) return null;
    await _sessions.closeTasks([id], _nowMs);
    await _write(id, TasksCompanion(sortKey: Value(key)));
    if (needsRebalance(key)) await _rebalance(before);
    return before;
  });

  /// Plans the task for [date] and counts the postponement. Returns the
  /// task as it was.
  Future<Task> postpone(String id, LogicalDate date) =>
      _db.transaction(() async {
        final before = await _require(id);
        await _sessions.closeTasks([id], _nowMs);
        await _moveTime(id, before.plannedDate, date);
        await _write(
          id,
          TasksCompanion(
            plannedDate: Value(date.toIso()),
            postponeCount: Value(before.postponeCount + 1),
          ),
        );
        return before;
      });

  /// Sets the planned day of the task to [date] (`null` clears it) without
  /// counting a postponement ("Bugün'e ekle", "Devret", "Bırak"). Returns the
  /// task as it was, for [restoreState].
  Future<Task> plan(String id, LogicalDate? date, {LogicalDate? today}) =>
      _db.transaction(() async {
        final before = await _require(id);
        // Out of the plan, or on a day after [today]: nobody works on it now.
        if (date == null || (today != null && date.isAfter(today))) {
          await _sessions.closeTasks([id], _nowMs);
        }
        await _moveTime(id, before.plannedDate, date);
        await _write(id, TasksCompanion(plannedDate: Value(date?.toIso())));
        return before;
      });

  /// Writes back what [complete], [skip] or [postpone] changed: status,
  /// done time, order, planned date and postpone count of [before].
  Future<void> restoreState(Task before) => _db.transaction(() async {
    final now = await get(before.id);
    if (now != null) {
      await _moveTime(before.id, now.plannedDate, before.plannedDate);
    }
    await _write(
      before.id,
      TasksCompanion(
        status: Value(before.status.storageName),
        doneAt: Value(before.doneAt?.toUtc().millisecondsSinceEpoch),
        sortKey: Value(before.sortKey),
        plannedDate: Value(before.plannedDate?.toIso()),
        postponeCount: Value(before.postponeCount),
      ),
    );
  });

  Future<void> _moveTime(String id, LogicalDate? from, LogicalDate? to) async =>
      await moveTaskTime(
        _db,
        id,
        from: from?.toIso(),
        to: to?.toIso(),
        now: _nowMs,
        deviceId: await _deviceId(),
      );

  /// Puts [id] between its new neighbours [afterId] and [beforeId] (either
  /// may be null at the ends). Only the moved key changes; a key that grew
  /// too long re-keys the whole list (DNT-4).
  Future<void> move(String id, {String? afterId, String? beforeId}) async {
    final task = await _require(id);
    final siblings = await _siblings(task);
    String? keyOf(String? other) => other == null
        ? null
        : siblings.firstWhere((t) => t.id == other).sortKey;
    final key = keyBetween(keyOf(afterId), keyOf(beforeId));
    await _write(id, TasksCompanion(sortKey: Value(key)));
    if (needsRebalance(key)) await _rebalance(task);
  }

  /// Sets the duration of every task in [ids] (the bulk edit of ROADMAP
  /// 1.2.8); `null` clears it.
  Future<void> setEstimateMany(Iterable<String> ids, int? minutes) =>
      _db.transaction(() async {
        for (final id in ids) {
          await _write(
            id,
            TasksCompanion(estimateMin: Value(_validMinutes(minutes))),
          );
        }
      });

  /// Moves the task to the trash.
  Future<void> softDelete(String id) => softDeleteMany([id]);

  /// Moves every task in [ids] to the trash in one step.
  Future<void> softDeleteMany(Iterable<String> ids) =>
      _db.transaction(() async {
        final now = _nowMs;
        await _sessions.closeTasks(ids, now);
        for (final id in ids) {
          await _write(id, TasksCompanion(deletedAt: Value(now)));
        }
      });

  /// Takes the task back out of the trash.
  Future<void> restore(String id) =>
      _write(id, const TasksCompanion(deletedAt: Value(null)), onlyLive: false);

  /// Takes every task in [ids] out of the trash.
  Future<void> restoreMany(Iterable<String> ids) => _db.transaction(() async {
    for (final id in ids) {
      await restore(id);
    }
  });

  /// Tasks in the trash, newest deletion first.
  Future<List<Task>> getDeleted() async {
    final rows =
        await (_db.select(_db.tasks)
              ..where((t) => t.deletedAt.isNotNull())
              ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
            .get();
    return _toModels(rows);
  }

  /// The live tasks next to [task]: its project, or the Inbox.
  Future<List<Task>> _siblings(Task task) async {
    final rows = await _query(
      projectId: task.projectId,
      inbox: task.projectId == null,
    ).get();
    return _toModels(rows);
  }

  Future<void> _rebalance(Task task) async {
    final siblings = await _siblings(task);
    final keys = rebalance(siblings.length);
    await _db.transaction(() async {
      for (final (i, sibling) in siblings.indexed) {
        await _write(sibling.id, TasksCompanion(sortKey: Value(keys[i])));
      }
    });
  }

  Future<Task> _require(String id) async {
    final task = await get(id);
    if (task == null) throw StateError('Task $id does not exist');
    return task;
  }

  Future<void> _write(
    String id,
    TasksCompanion changes, {
    bool onlyLive = true,
  }) async {
    final stamped = changes.copyWith(
      updatedAt: Value(_nowMs),
      deviceId: Value(await _deviceId()),
    );
    final changed =
        await (_db.update(_db.tasks)..where(
              (t) => onlyLive
                  ? t.id.equals(id) & t.deletedAt.isNull()
                  : t.id.equals(id),
            ))
            .write(stamped);
    if (changed == 0) throw StateError('Task $id does not exist');
  }

  /// Only items of a pool may repeat (DNT-14).
  Future<bool> _mayRepeat(String? projectId, bool wanted) async {
    if (!wanted || projectId == null) return false;
    final project = await (_db.select(
      _db.projects,
    )..where((p) => p.id.equals(projectId))).getSingleOrNull();
    return project?.type == 'pool';
  }

  String _validTitle(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(title, 'title', 'is blank');
    return trimmed;
  }

  int? _validMinutes(int? minutes) =>
      minutes != null && minutes > 0 ? minutes : null;

  int? _validPriority(int? priority) =>
      priority != null && priority >= 1 && priority <= 4 ? priority : null;

  String? _blankToNull(String? text) {
    final trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  List<Task> _toModels(List<TaskRow> rows) => rows.map(_toModel).toList();

  Task _toModel(TaskRow row) => Task(
    id: row.id,
    title: row.title,
    sortKey: row.sortKey,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt, isUtc: true),
    projectId: row.projectId,
    status: TaskStatus.fromStorage(row.status),
    notes: row.notes,
    url: row.url,
    estimateMin: row.estimateMin,
    priority: row.priority,
    deadline: row.deadline == null ? null : LogicalDate.parse(row.deadline!),
    plannedDate: row.plannedDate == null
        ? null
        : LogicalDate.parse(row.plannedDate!),
    energy: row.energy == null ? null : TaskEnergy.fromStorage(row.energy!),
    contextMask: row.contextMask,
    color: row.color,
    emoji: row.emoji,
    doneAt: row.doneAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(row.doneAt!, isUtc: true),
    targetUnit: row.targetUnit,
    targetTotal: row.targetTotal,
    targetStart: row.targetStart == null
        ? null
        : LogicalDate.parse(row.targetStart!),
    postponeCount: row.postponeCount,
    repeatable: row.repeatable,
    localOnly: row.localOnly,
    visibleOn: row.visibleOn,
  );
}
