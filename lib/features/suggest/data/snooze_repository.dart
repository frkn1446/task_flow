import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/ids/ids.dart';

/// "Bugün değil" (ROADMAP 3.1.2): items left out of one day's suggestions.
class SnoozeRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  /// The ids snoozed for [date], live.
  Stream<Set<String>> watch(LogicalDate date) =>
      (_db.select(_db.suggestionSnoozes)
            ..where((t) => t.deletedAt.isNull() & t.date.equals(date.toIso())))
          .watch()
          .map((rows) => {for (final r in rows) r.targetId});

  Future<Set<String>> get(LogicalDate date) async => {
    for (final r in await (_db.select(
      _db.suggestionSnoozes,
    )..where((t) => t.deletedAt.isNull() & t.date.equals(date.toIso()))).get())
      r.targetId,
  };

  /// Leaves [targetId] out of the suggestions of [date]; repeats are ignored.
  Future<void> snooze({
    required String targetType,
    required String targetId,
    required LogicalDate date,
  }) async {
    if (targetType != 'task' && targetType != 'routine') {
      throw ArgumentError.value(targetType, 'targetType');
    }
    if ((await get(date)).contains(targetId)) return;
    final now = _nowMs;
    await _db
        .into(_db.suggestionSnoozes)
        .insert(
          SuggestionSnoozesCompanion.insert(
            id: _ids.newId(),
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            targetType: targetType,
            targetId: targetId,
            date: date.toIso(),
          ),
        );
  }

  /// Takes every snooze of [date] back.
  Future<void> clear(LogicalDate date) async {
    await (_db.update(
      _db.suggestionSnoozes,
    )..where((t) => t.deletedAt.isNull() & t.date.equals(date.toIso()))).write(
      SuggestionSnoozesCompanion(
        updatedAt: Value(_nowMs),
        deviceId: Value(await _deviceId()),
        deletedAt: Value(_nowMs),
      ),
    );
  }
}
