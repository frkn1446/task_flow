import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/ids/ids.dart';

/// The note of each weekly review (DATA_MODEL `weekly_reviews`).
class WeeklyReviewRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  Future<WeeklyReviewRow?> _row(LogicalDate weekStart) =>
      (_db.select(_db.weeklyReviews)..where(
            (t) => t.deletedAt.isNull() & t.weekStart.equals(weekStart.toIso()),
          ))
          .getSingleOrNull();

  /// The note of the week that starts on [weekStart], or `null`.
  Future<String?> note(LogicalDate weekStart) async =>
      (await _row(weekStart))?.notes;

  /// Saves the note; a blank one is stored as none.
  Future<void> setNote(LogicalDate weekStart, String text) async {
    final notes = text.trim().isEmpty ? null : text;
    final now = _nowMs;
    final existing = await _row(weekStart);
    if (existing == null) {
      await _db
          .into(_db.weeklyReviews)
          .insert(
            WeeklyReviewsCompanion.insert(
              id: _ids.newId(),
              createdAt: now,
              updatedAt: now,
              deviceId: await _deviceId(),
              weekStart: weekStart.toIso(),
              notes: Value(notes),
            ),
          );
      return;
    }
    await (_db.update(
      _db.weeklyReviews,
    )..where((t) => t.id.equals(existing.id))).write(
      WeeklyReviewsCompanion(
        updatedAt: Value(now),
        deviceId: Value(await _deviceId()),
        notes: Value(notes),
      ),
    );
  }
}
