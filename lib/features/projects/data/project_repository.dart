import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/db/session_closer.dart';
import 'package:task_flow/core/engines/fractional_index/fractional_index.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/projects/domain/project.dart';

/// Reads and writes projects (ROADMAP 1.1). Drift rows never leave this
/// class: everything outside sees the freezed [Project] (working guide §8).
///
/// Deleting is soft (`deleted_at`, DATA_MODEL §1); the tasks of a deleted
/// project move to the trash with it and come back with it (ROADMAP 1.2.1).
class ProjectRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;

  /// Id of this installation (`app_meta.device_id`).
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  /// All projects that are not in the trash, in display order.
  Stream<List<Project>> watchAll() => _liveQuery().watch().map(_toModels);

  Future<List<Project>> getAll() async => _toModels(await _liveQuery().get());

  /// A live (not deleted) project, or `null`.
  Future<Project?> get(String id) async {
    final row = await (_db.select(
      _db.projects,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  /// Projects in the trash, newest deletion first.
  Future<List<Project>> getDeleted() async {
    final rows =
        await (_db.select(_db.projects)
              ..where((t) => t.deletedAt.isNotNull())
              ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
            .get();
    return rows.map(_toModel).toList();
  }

  SimpleSelectStatement<$ProjectsTable, ProjectRow> _liveQuery() =>
      _db.select(_db.projects)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm.asc(t.sortKey),
          (t) => OrderingTerm.asc(t.id),
        ]);

  /// Creates a project. Only [name] is required: the colour is the least
  /// used palette colour, the type sequential, the status active, and the
  /// project goes to the end of the list (ROADMAP 1.1.2).
  Future<Project> create({
    required String name,
    ProjectType type = ProjectType.sequential,
    PoolPick? poolPick,
    String? description,
    String? category,
    int? color,
    String? emoji,
    LogicalDate? deadline,
    String? targetUnit,
    double? targetTotal,
  }) async {
    final trimmed = _validName(name);
    final live = await getAll();
    final now = _nowMs;
    final id = _ids.newId();
    await _db
        .into(_db.projects)
        .insert(
          ProjectsCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            name: trimmed,
            sortKey: keyBetween(live.isEmpty ? null : live.last.sortKey, null),
            type: Value(type.storageName),
            poolPick: Value(_pickFor(type, poolPick)?.storageName),
            description: Value(_blankToNull(description)),
            category: Value(_blankToNull(category)),
            color: Value(_validColor(color) ?? _leastUsedColor(live)),
            emoji: Value(_blankToNull(emoji)),
            deadline: Value(deadline?.toIso()),
            targetUnit: Value(_blankToNull(targetUnit)),
            targetTotal: Value(targetTotal),
          ),
        );
    return (await get(id))!;
  }

  /// Saves the editable fields of [project] (everything but the id, the
  /// order and the creation time). Throws for a blank name or an unknown id.
  Future<void> update(Project project) async {
    final trimmed = _validName(project.name);
    await _write(
      project.id,
      ProjectsCompanion(
        name: Value(trimmed),
        description: Value(_blankToNull(project.description)),
        category: Value(_blankToNull(project.category)),
        color: Value(_validColor(project.color)),
        emoji: Value(_blankToNull(project.emoji)),
        type: Value(project.type.storageName),
        poolPick: Value(_pickFor(project.type, project.poolPick)?.storageName),
        status: Value(project.status.storageName),
        deadline: Value(project.deadline?.toIso()),
        targetUnit: Value(_blankToNull(project.targetUnit)),
        targetTotal: Value(project.targetTotal),
        completedAt: Value(project.completedAt?.toUtc().millisecondsSinceEpoch),
      ),
    );
  }

  /// Moves a project to another status. Any change is allowed; leaving the
  /// archive is [unarchive].
  Future<void> setStatus(String id, ProjectStatus status) =>
      _write(id, ProjectsCompanion(status: Value(status.storageName)));

  /// Brings an archived project back as active.
  Future<void> unarchive(String id) => setStatus(id, ProjectStatus.active);

  /// Puts [id] between its new neighbours [afterId] and [beforeId] (either
  /// may be null at the ends of the list). Only the moved key changes; a key
  /// that grew too long rebalances the whole list (DNT-4).
  Future<void> move(String id, {String? afterId, String? beforeId}) async {
    final live = await getAll();
    String? keyOf(String? other) =>
        other == null ? null : live.firstWhere((p) => p.id == other).sortKey;
    final key = keyBetween(keyOf(afterId), keyOf(beforeId));
    await _write(id, ProjectsCompanion(sortKey: Value(key)));
    if (needsRebalance(key)) await _rebalance();
  }

  Future<void> _rebalance() async {
    final live = await getAll();
    final keys = rebalance(live.length);
    await _db.transaction(() async {
      for (final (i, project) in live.indexed) {
        await _write(project.id, ProjectsCompanion(sortKey: Value(keys[i])));
      }
    });
  }

  /// Moves the project to the trash together with its tasks: every task
  /// that is still live gets the same deletion time as the project, so
  /// [restore] can tell them from tasks deleted earlier.
  Future<void> softDelete(String id) => _db.transaction(() async {
    final now = _nowMs;
    final tasks = await (_db.select(
      _db.tasks,
    )..where((t) => t.projectId.equals(id) & t.deletedAt.isNull())).get();
    await SessionCloser(
      _db,
      _deviceId,
    ).closeTasks([for (final t in tasks) t.id], now);
    await _write(id, ProjectsCompanion(deletedAt: Value(now)));
    await (_db.update(_db.tasks)
          ..where((t) => t.projectId.equals(id) & t.deletedAt.isNull()))
        .write(TasksCompanion(deletedAt: Value(now), updatedAt: Value(now)));
  });

  /// Takes the project back out of the trash, with the tasks that went
  /// with it. Tasks the user deleted before that stay in the trash.
  Future<void> restore(String id) => _db.transaction(() async {
    final row = await (_db.select(
      _db.projects,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) throw StateError('Project $id does not exist');
    final deletedAt = row.deletedAt;
    await _write(
      id,
      const ProjectsCompanion(deletedAt: Value(null)),
      onlyLive: false,
    );
    if (deletedAt == null) return;
    await (_db.update(
          _db.tasks,
        )..where((t) => t.projectId.equals(id) & t.deletedAt.equals(deletedAt)))
        .write(
          TasksCompanion(
            deletedAt: const Value(null),
            updatedAt: Value(_nowMs),
          ),
        );
  });

  Future<void> _write(
    String id,
    ProjectsCompanion changes, {
    bool onlyLive = true,
  }) async {
    final stamped = changes.copyWith(
      updatedAt: Value(_nowMs),
      deviceId: Value(await _deviceId()),
    );
    final changed =
        await (_db.update(_db.projects)..where(
              (t) => onlyLive
                  ? t.id.equals(id) & t.deletedAt.isNull()
                  : t.id.equals(id),
            ))
            .write(stamped);
    if (changed == 0) throw StateError('Project $id does not exist');
  }

  String _validName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name', 'is blank');
    return trimmed;
  }

  int? _validColor(int? color) =>
      color != null && color >= 0 && color < projectPaletteSize ? color : null;

  /// The palette index used by the fewest live projects (lowest on ties).
  int _leastUsedColor(List<Project> live) {
    final uses = List.filled(projectPaletteSize, 0);
    for (final project in live) {
      final color = project.color;
      if (color != null && color < projectPaletteSize) uses[color]++;
    }
    var best = 0;
    for (var i = 1; i < projectPaletteSize; i++) {
      if (uses[i] < uses[best]) best = i;
    }
    return best;
  }

  /// Pools always have a pick mode (default `next`); others never do.
  PoolPick? _pickFor(ProjectType type, PoolPick? pick) =>
      type == ProjectType.pool ? (pick ?? PoolPick.next) : null;

  String? _blankToNull(String? text) {
    final trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  List<Project> _toModels(List<ProjectRow> rows) => rows.map(_toModel).toList();

  Project _toModel(ProjectRow row) => Project(
    id: row.id,
    name: row.name,
    sortKey: row.sortKey,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt, isUtc: true),
    type: ProjectType.fromStorage(row.type),
    status: ProjectStatus.fromStorage(row.status),
    description: row.description,
    category: row.category,
    color: row.color,
    emoji: row.emoji,
    poolPick: row.poolPick == null ? null : PoolPick.fromStorage(row.poolPick!),
    deadline: row.deadline == null ? null : LogicalDate.parse(row.deadline!),
    targetUnit: row.targetUnit,
    targetTotal: row.targetTotal,
    completedAt: row.completedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(row.completedAt!, isUtc: true),
  );
}
