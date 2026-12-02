import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/routines/domain/routine_template.dart';

/// The user's own templates (`templates`, ROADMAP 1.5.9). The built-in ones
/// live in code, not here.
class TemplateRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  SimpleSelectStatement<$TemplatesTable, TemplateRow> _live() =>
      _db.select(_db.templates)
        ..where((t) => t.deletedAt.isNull() & t.builtin.equals(false))
        ..orderBy([
          (t) => OrderingTerm.asc(t.name),
          (t) => OrderingTerm.asc(t.id),
        ]);

  /// The user's templates by name.
  Stream<List<Template>> watchAll() =>
      _live().watch().map((rows) => rows.map(_toModel).toList());

  Future<List<Template>> getAll() async =>
      (await _live().get()).map(_toModel).toList();

  /// Saves [payload] as a new template called [name].
  Future<Template> save({
    required String name,
    required TemplateKind kind,
    required Map<String, Object?> payload,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name', 'is blank');
    final now = _nowMs;
    final id = _ids.newId();
    await _db
        .into(_db.templates)
        .insert(
          TemplatesCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            name: trimmed,
            kind: kind.storageName,
            payload: jsonEncode(payload),
          ),
        );
    return (await getAll()).firstWhere((t) => t.id == id);
  }

  Future<void> delete(String id) async {
    final changed =
        await (_db.update(
          _db.templates,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          TemplatesCompanion(
            updatedAt: Value(_nowMs),
            deviceId: Value(await _deviceId()),
            deletedAt: Value(_nowMs),
          ),
        );
    if (changed == 0) throw StateError('Template $id does not exist');
  }

  Template _toModel(TemplateRow row) => Template(
    id: row.id,
    name: row.name,
    kind: TemplateKind.fromStorage(row.kind),
    payload: (jsonDecode(row.payload) as Map).cast<String, Object?>(),
  );
}
