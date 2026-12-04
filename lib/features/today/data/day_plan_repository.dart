import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/today/domain/day_plan.dart';

/// The per-day state (`day_plans`, ROADMAP 1.7.5): which days the closing
/// run has been through and whether the carry-over screen was settled.
class DayPlanRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  /// The state of [date], or `null` when nothing was recorded for it.
  Future<DayPlan?> get(LogicalDate date) async {
    final row = await _row(date);
    return row == null ? null : _toModel(row);
  }

  /// Watches the state of [date].
  Stream<DayPlan?> watch(LogicalDate date) =>
      (_db.select(_db.dayPlans)
            ..where((t) => t.date.equals(date.toIso()) & t.deletedAt.isNull()))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _toModel(row));

  /// The days from [from] to [to] (both included) the closing run has been
  /// through.
  Future<Set<LogicalDate>> closedDays(LogicalDate from, LogicalDate to) async {
    final rows =
        await (_db.select(_db.dayPlans)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.closedAt.isNotNull() &
                  t.date.isBiggerOrEqualValue(from.toIso()) &
                  t.date.isSmallerOrEqualValue(to.toIso()),
            ))
            .get();
    return {for (final row in rows) LogicalDate.parse(row.date)};
  }

  /// Records that the closing run went through [days].
  Future<void> markClosed(Iterable<LogicalDate> days) async {
    for (final day in days) {
      await _stamp(day, closed: true);
    }
  }

  /// Records that the carry-over screen of [date] was settled.
  Future<void> markCarryoverResolved(LogicalDate date) =>
      _stamp(date, carryover: true);

  /// The planning screen of [date] was confirmed (ROADMAP 2.6.3).
  Future<void> markPlanned(LogicalDate date) async {
    await _stamp(date);
    await (_db.update(
      _db.dayPlans,
    )..where((t) => t.date.equals(date.toIso()) & t.deletedAt.isNull())).write(
      DayPlansCompanion(
        updatedAt: Value(_nowMs),
        deviceId: Value(await _deviceId()),
        plannedAt: Value(_nowMs),
      ),
    );
  }

  /// "Today I only have N minutes": a one-time available time for [date];
  /// `null` goes back to the weekday setting (ROADMAP 2.1.3).
  Future<void> setAvailableOverride(LogicalDate date, int? minutes) async {
    if (minutes != null && minutes < 0) {
      throw ArgumentError.value(minutes, 'minutes', 'must not be negative');
    }
    await _stamp(date);
    await (_db.update(
      _db.dayPlans,
    )..where((t) => t.date.equals(date.toIso()) & t.deletedAt.isNull())).write(
      DayPlansCompanion(
        updatedAt: Value(_nowMs),
        deviceId: Value(await _deviceId()),
        availableMinOverride: Value(minutes),
      ),
    );
  }

  Future<void> _stamp(
    LogicalDate date, {
    bool closed = false,
    bool carryover = false,
  }) async {
    final now = _nowMs;
    final existing = await _row(date);
    if (existing == null) {
      await _db
          .into(_db.dayPlans)
          .insert(
            DayPlansCompanion.insert(
              id: _ids.newId(),
              createdAt: now,
              updatedAt: now,
              deviceId: await _deviceId(),
              date: date.toIso(),
              closedAt: Value(closed ? now : null),
              carryoverResolvedAt: Value(carryover ? now : null),
            ),
          );
      return;
    }
    await (_db.update(
      _db.dayPlans,
    )..where((t) => t.id.equals(existing.id))).write(
      DayPlansCompanion(
        updatedAt: Value(now),
        deviceId: Value(await _deviceId()),
        closedAt: closed
            ? Value(existing.closedAt ?? now)
            : const Value.absent(),
        carryoverResolvedAt: carryover
            ? Value(existing.carryoverResolvedAt ?? now)
            : const Value.absent(),
      ),
    );
  }

  Future<DayPlanRow?> _row(LogicalDate date) =>
      (_db.select(_db.dayPlans)
            ..where((t) => t.date.equals(date.toIso()) & t.deletedAt.isNull()))
          .getSingleOrNull();

  DayPlan _toModel(DayPlanRow row) => DayPlan(
    date: LogicalDate.parse(row.date),
    closedAt: _time(row.closedAt),
    carryoverResolvedAt: _time(row.carryoverResolvedAt),
    plannedAt: _time(row.plannedAt),
    availableMinOverride: row.availableMinOverride,
  );

  DateTime? _time(int? ms) =>
      ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}
