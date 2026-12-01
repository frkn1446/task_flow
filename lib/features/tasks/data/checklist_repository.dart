import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/engines/fractional_index/fractional_index.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

/// The sub-steps of tasks (ROADMAP 1.2.1, 1.2.4). Add, tick, rename,
/// reorder and delete; deleting is soft like everywhere else.
class ChecklistRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  SimpleSelectStatement<$ChecklistItemsTable, ChecklistItemRow> _query(
    String taskId,
  ) => _db.select(_db.checklistItems)
    ..where((t) => t.taskId.equals(taskId) & t.deletedAt.isNull())
    ..orderBy([
      (t) => OrderingTerm.asc(t.sortKey),
      (t) => OrderingTerm.asc(t.id),
    ]);

  /// The live sub-steps of [taskId] in order.
  Stream<List<ChecklistItem>> watch(String taskId) =>
      _query(taskId).watch().map(_toModels);

  Future<List<ChecklistItem>> getAll(String taskId) async =>
      _toModels(await _query(taskId).get());

  /// Every live sub-step, for progress counts in lists.
  Stream<List<ChecklistItem>> watchEvery() => (_db.select(
    _db.checklistItems,
  )..where((t) => t.deletedAt.isNull())).watch().map(_toModels);

  /// Adds a sub-step at the end. Throws for a blank title.
  Future<ChecklistItem> add(String taskId, String title) async {
    final trimmed = _validTitle(title);
    final items = await getAll(taskId);
    final now = _nowMs;
    final id = _ids.newId();
    await _db
        .into(_db.checklistItems)
        .insert(
          ChecklistItemsCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            taskId: taskId,
            title: trimmed,
            sortKey: keyBetween(
              items.isEmpty ? null : items.last.sortKey,
              null,
            ),
          ),
        );
    return (await getAll(taskId)).firstWhere((i) => i.id == id);
  }

  Future<void> rename(String id, String title) async {
    final trimmed = _validTitle(title);
    await _write(id, ChecklistItemsCompanion(title: Value(trimmed)));
  }

  /// Ticks or unticks a sub-step.
  Future<void> setDone(String id, {required bool done}) => _write(
    id,
    ChecklistItemsCompanion(
      done: Value(done),
      doneAt: Value(done ? _nowMs : null),
    ),
  );

  Future<void> delete(String id) =>
      _write(id, ChecklistItemsCompanion(deletedAt: Value(_nowMs)));

  /// Puts [id] between [afterId] and [beforeId] (either may be null).
  Future<void> move(String id, {String? afterId, String? beforeId}) async {
    final row = await (_db.select(
      _db.checklistItems,
    )..where((t) => t.id.equals(id))).getSingle();
    final items = await getAll(row.taskId);
    String? keyOf(String? other) =>
        other == null ? null : items.firstWhere((i) => i.id == other).sortKey;
    final key = keyBetween(keyOf(afterId), keyOf(beforeId));
    await _write(id, ChecklistItemsCompanion(sortKey: Value(key)));
    if (needsRebalance(key)) {
      final keys = rebalance(items.length);
      for (final (i, item) in items.indexed) {
        await _write(item.id, ChecklistItemsCompanion(sortKey: Value(keys[i])));
      }
    }
  }

  Future<void> _write(String id, ChecklistItemsCompanion changes) async {
    final stamped = changes.copyWith(
      updatedAt: Value(_nowMs),
      deviceId: Value(await _deviceId()),
    );
    final changed = await (_db.update(
      _db.checklistItems,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(stamped);
    if (changed == 0) throw StateError('Sub-step $id does not exist');
  }

  String _validTitle(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(title, 'title', 'is blank');
    return trimmed;
  }

  List<ChecklistItem> _toModels(List<ChecklistItemRow> rows) => [
    for (final row in rows)
      ChecklistItem(
        id: row.id,
        taskId: row.taskId,
        title: row.title,
        sortKey: row.sortKey,
        done: row.done,
        doneAt: row.doneAt == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(row.doneAt!, isUtc: true),
      ),
  ];
}
