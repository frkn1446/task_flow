import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

/// Tags and the tags of tasks (ROADMAP 1.2.1, 1.2.4). Names are unique
/// among live tags, ignoring letter case.
class TagRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  /// All live tags, by name.
  Stream<List<Tag>> watchAll() =>
      (_db.select(_db.tags)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch()
          .map(_toModels);

  Future<List<Tag>> getAll() async => _toModels(
    await (_db.select(_db.tags)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get(),
  );

  /// The tag called [name] (any letter case), created when missing.
  /// Throws for a blank name.
  Future<Tag> getOrCreate(String name, {int? color}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name', 'is blank');
    final lower = trimmed.toLowerCase();
    final existing = (await getAll()).where(
      (t) => t.name.toLowerCase() == lower,
    );
    if (existing.isNotEmpty) return existing.first;
    final now = _nowMs;
    final id = _ids.newId();
    await _db
        .into(_db.tags)
        .insert(
          TagsCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            name: trimmed,
            color: Value(color),
          ),
        );
    return (await getAll()).firstWhere((t) => t.id == id);
  }

  /// Deletes a tag and takes it off every task.
  Future<void> delete(String id) => _db.transaction(() async {
    final now = _nowMs;
    await (_db.update(_db.tags)..where((t) => t.id.equals(id))).write(
      TagsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
    await (_db.update(_db.taskTags)
          ..where((t) => t.tagId.equals(id) & t.deletedAt.isNull()))
        .write(TaskTagsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
  });

  /// The ids of the tags on [taskId].
  Stream<Set<String>> watchTagIds(String taskId) =>
      _liveLinks(taskId)
          .watch()
          .map((rows) => {for (final row in rows) row.tagId});

  Future<Set<String>> getTagIds(String taskId) async => {
    for (final row in await _liveLinks(taskId).get()) row.tagId,
  };

  /// Every live task–tag pair, for tag chips in lists.
  Stream<Map<String, Set<String>>> watchLinks() =>
      (_db.select(
        _db.taskTags,
      )..where((t) => t.deletedAt.isNull())).watch().map((rows) {
        final byTask = <String, Set<String>>{};
        for (final row in rows) {
          byTask.putIfAbsent(row.taskId, () => {}).add(row.tagId);
        }
        return byTask;
      });

  /// Makes [tagIds] exactly the tags of [taskId].
  Future<void> setTaskTags(String taskId, Set<String> tagIds) =>
      _db.transaction(() async {
        final now = _nowMs;
        final rows = await (_db.select(
          _db.taskTags,
        )..where((t) => t.taskId.equals(taskId))).get();
        final byTag = {for (final row in rows) row.tagId: row};
        for (final row in rows) {
          if (row.deletedAt == null && !tagIds.contains(row.tagId)) {
            await _stamp(taskId, row.tagId, deletedAt: now);
          }
        }
        for (final tagId in tagIds) {
          final row = byTag[tagId];
          if (row == null) {
            await _db
                .into(_db.taskTags)
                .insert(
                  TaskTagsCompanion.insert(
                    taskId: taskId,
                    tagId: tagId,
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
          } else if (row.deletedAt != null) {
            await _stamp(taskId, tagId);
          }
        }
      });

  Future<void> _stamp(String taskId, String tagId, {int? deletedAt}) =>
      (_db.update(
        _db.taskTags,
      )..where((t) => t.taskId.equals(taskId) & t.tagId.equals(tagId))).write(
        TaskTagsCompanion(
          deletedAt: Value(deletedAt),
          updatedAt: Value(_nowMs),
        ),
      );

  SimpleSelectStatement<$TaskTagsTable, TaskTagRow> _liveLinks(String taskId) =>
      _db.select(_db.taskTags)
        ..where((t) => t.taskId.equals(taskId) & t.deletedAt.isNull());

  List<Tag> _toModels(List<TagRow> rows) => [
    for (final row in rows) Tag(id: row.id, name: row.name, color: row.color),
  ];
}
