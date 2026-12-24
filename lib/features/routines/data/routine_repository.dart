import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/db/session_closer.dart';
import 'package:task_flow/core/engines/fractional_index/fractional_index.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';

/// `visible_on` of a workout: phone and tablet only (bits 1 and 2).
const workoutVisibleOn = 3;

/// `visible_on` of every other routine: all devices.
const allDevicesMask = 15;

/// Reads and writes routines and their steps (ROADMAP 1.5.2). Drift rows
/// never leave this class.
///
/// Deleting is soft (`deleted_at`). A deleted routine keeps its steps, logs
/// and attachments untouched; they come back with it.
class RoutineRepository {
  new(this._db, this._clock, this._ids, this._deviceId);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  SimpleSelectStatement<$RoutinesTable, RoutineRow> _liveQuery() =>
      _db.select(_db.routines)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm.asc(t.sortKey),
          (t) => OrderingTerm.asc(t.id),
        ]);

  /// All routines that are not in the trash, in order (active or not).
  Stream<List<Routine>> watchAll() =>
      _liveQuery().watch().map((rows) => rows.map(_toModel).toList());

  Future<List<Routine>> getAll() async =>
      (await _liveQuery().get()).map(_toModel).toList();

  /// A live routine, or `null`.
  Future<Routine?> get(String id) async {
    final row = await (_db.select(
      _db.routines,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  /// Routines in the trash, newest deletion first.
  Future<List<Routine>> getDeleted() async {
    final rows =
        await (_db.select(_db.routines)
              ..where((t) => t.deletedAt.isNotNull())
              ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
            .get();
    return rows.map(_toModel).toList();
  }

  /// Creates a routine at the end of the list. Only [title] and [kind] are
  /// needed: the rule defaults to every day, starting [startDate] (callers
  /// pass today).
  Future<Routine> create({
    required String title,
    required RoutineKind kind,
    required LogicalDate startDate,
    RecurrenceRule rule = const RecurrenceRule.daily(),
    String? notes,
    String? emoji,
    int? color,
    String? projectId,
    int? estimateMin,
    int? priority,
    LogicalDate? endDate,
    TimeMode timeMode = TimeMode.none,
    DayPart? dayPart,
    int? exactTime,
    AdvanceMode advanceMode = AdvanceMode.manual,
    bool carryOver = false,
    bool continueOnLocked = false,
    bool remind = false,
  }) async {
    final fields = _validated(
      title: title,
      startDate: startDate,
      endDate: endDate,
      estimateMin: estimateMin,
      priority: priority,
      timeMode: timeMode,
      dayPart: dayPart,
      exactTime: exactTime,
    );
    final live = await getAll();
    final now = _nowMs;
    final id = _ids.newId();
    await _db
        .into(_db.routines)
        .insert(
          RoutinesCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            title: fields.title,
            kind: kind.storageName,
            rule: rule.encode(),
            startDate: startDate.toIso(),
            sortKey: keyBetween(live.isEmpty ? null : live.last.sortKey, null),
            notes: Value(_blankToNull(notes)),
            emoji: Value(_blankToNull(emoji)),
            color: Value(color),
            projectId: Value(projectId),
            estimateMin: Value(estimateMin),
            priority: Value(priority),
            endDate: Value(endDate?.toIso()),
            timeMode: Value(timeMode.storageName),
            dayPart: Value(fields.dayPart?.storageName),
            exactTime: Value(fields.exactTime),
            advanceMode: Value(advanceMode.storageName),
            carryOver: Value(carryOver),
            continueOnLocked: Value(continueOnLocked),
            remind: Value(remind),
            // A workout is not for the desktop (DESIGN §5, DNT-14): phone
            // and tablet only.
            visibleOn: Value(
              kind == RoutineKind.workout ? workoutVisibleOn : allDevicesMask,
            ),
          ),
        );
    return (await get(id))!;
  }

  /// Saves every editable field of [routine] (not the id, order or
  /// creation time). Throws for invalid values or an unknown id.
  Future<void> update(Routine routine) async {
    final fields = _validated(
      title: routine.title,
      startDate: routine.startDate,
      endDate: routine.endDate,
      estimateMin: routine.estimateMin,
      priority: routine.priority,
      timeMode: routine.timeMode,
      dayPart: routine.dayPart,
      exactTime: routine.exactTime,
    );
    await _write(
      routine.id,
      RoutinesCompanion(
        title: Value(fields.title),
        kind: Value(routine.kind.storageName),
        rule: Value(routine.rule.encode()),
        startDate: Value(routine.startDate.toIso()),
        endDate: Value(routine.endDate?.toIso()),
        notes: Value(_blankToNull(routine.notes)),
        emoji: Value(_blankToNull(routine.emoji)),
        color: Value(routine.color),
        projectId: Value(routine.projectId),
        estimateMin: Value(routine.estimateMin),
        priority: Value(routine.priority),
        timeMode: Value(routine.timeMode.storageName),
        dayPart: Value(fields.dayPart?.storageName),
        exactTime: Value(fields.exactTime),
        advanceMode: Value(routine.advanceMode.storageName),
        carryOver: Value(routine.carryOver),
        continueOnLocked: Value(routine.continueOnLocked),
        remind: Value(routine.remind),
        active: Value(routine.active),
      ),
    );
  }

  /// Turns a routine on or off without losing anything.
  Future<void> setActive(String id, {required bool active}) =>
      _db.transaction(() async {
        if (!active) {
          await SessionCloser(_db, _deviceId).closeRoutines([id], _nowMs);
        }
        await _write(id, RoutinesCompanion(active: Value(active)));
      });

  /// Moves the routine to the trash; its open timer ends with it (DNT-34).
  Future<void> softDelete(String id) => _db.transaction(() async {
    await SessionCloser(_db, _deviceId).closeRoutines([id], _nowMs);
    await _write(id, RoutinesCompanion(deletedAt: Value(_nowMs)));
  });

  /// Takes a routine back out of the trash.
  Future<void> restore(String id) => _write(
    id,
    const RoutinesCompanion(deletedAt: Value(null)),
    onlyLive: false,
  );

  // ---- steps ----------------------------------------------------------

  SimpleSelectStatement<$RoutineStepsTable, RoutineStepRow> _stepQuery(
    String routineId,
  ) => _db.select(_db.routineSteps)
    ..where((t) => t.routineId.equals(routineId) & t.deletedAt.isNull())
    ..orderBy([
      (t) => OrderingTerm.asc(t.sortKey),
      (t) => OrderingTerm.asc(t.id),
    ]);

  /// The live steps of one routine in order.
  Stream<List<RoutineStep>> watchSteps(String routineId) =>
      _stepQuery(routineId).watch().map((rows) => rows.map(_toStep).toList());

  /// One live step by id, or `null`.
  Future<RoutineStep?> getStep(String id) async {
    final row = await (_db.select(
      _db.routineSteps,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    return row == null ? null : _toStep(row);
  }

  Future<List<RoutineStep>> getSteps(String routineId) async =>
      (await _stepQuery(routineId).get()).map(_toStep).toList();

  /// The live steps of every live routine, grouped by routine.
  Stream<Map<String, List<RoutineStep>>> watchAllSteps() {
    final query = _db.select(_db.routineSteps)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortKey),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.watch().map((rows) {
      final byRoutine = <String, List<RoutineStep>>{};
      for (final row in rows) {
        byRoutine.putIfAbsent(row.routineId, () => []).add(_toStep(row));
      }
      return byRoutine;
    });
  }

  /// Adds a step at the end of a chain or workout.
  Future<RoutineStep> addStep(
    String routineId, {
    required String title,
    int? durationSec,
    int weekdayMask = allWeekdaysMask,
    int? sets,
    int? reps,
    double? weight,
    int? restSec,
  }) async {
    final routine = await get(routineId);
    if (routine == null) throw StateError('Routine $routineId does not exist');
    if (!routine.kind.hasSteps) {
      throw StateError('A ${routine.kind.storageName} routine has no steps');
    }
    final trimmed = _validTitle(title);
    _validStep(durationSec, weekdayMask);
    final live = await getSteps(routineId);
    final now = _nowMs;
    final id = _ids.newId();
    await _db
        .into(_db.routineSteps)
        .insert(
          RoutineStepsCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            deviceId: await _deviceId(),
            routineId: routineId,
            title: trimmed,
            sortKey: keyBetween(live.isEmpty ? null : live.last.sortKey, null),
            durationSec: Value(durationSec),
            weekdayMask: Value(weekdayMask),
            sets: Value(sets),
            reps: Value(reps),
            weight: Value(weight),
            restSec: Value(restSec),
          ),
        );
    return (await getSteps(routineId)).firstWhere((s) => s.id == id);
  }

  /// Saves the editable fields of [step].
  Future<void> updateStep(RoutineStep step) async {
    final trimmed = _validTitle(step.title);
    _validStep(step.durationSec, step.weekdayMask);
    await _writeStep(
      step.id,
      RoutineStepsCompanion(
        title: Value(trimmed),
        durationSec: Value(step.durationSec),
        weekdayMask: Value(step.weekdayMask),
        sets: Value(step.sets),
        reps: Value(step.reps),
        weight: Value(step.weight),
        restSec: Value(step.restSec),
      ),
    );
  }

  Future<void> deleteStep(String id) =>
      _writeStep(id, RoutineStepsCompanion(deletedAt: Value(_nowMs)));

  /// Puts step [id] between [afterId] and [beforeId] of its routine.
  Future<void> moveStep(
    String routineId,
    String id, {
    String? afterId,
    String? beforeId,
  }) async {
    final live = await getSteps(routineId);
    String? keyOf(String? other) =>
        other == null ? null : live.firstWhere((s) => s.id == other).sortKey;
    final key = keyBetween(keyOf(afterId), keyOf(beforeId));
    await _writeStep(id, RoutineStepsCompanion(sortKey: Value(key)));
    if (needsRebalance(key)) {
      final keys = rebalance(live.length);
      await _db.transaction(() async {
        for (final (i, step) in live.indexed) {
          await _writeStep(
            step.id,
            RoutineStepsCompanion(sortKey: Value(keys[i])),
          );
        }
      });
    }
  }

  // ---- helpers --------------------------------------------------------

  ({String title, DayPart? dayPart, int? exactTime}) _validated({
    required String title,
    required LogicalDate startDate,
    required LogicalDate? endDate,
    required int? estimateMin,
    required int? priority,
    required TimeMode timeMode,
    required DayPart? dayPart,
    required int? exactTime,
  }) {
    final trimmed = _validTitle(title);
    if (endDate != null && endDate.isBefore(startDate)) {
      throw ArgumentError.value(endDate, 'endDate', 'is before the start');
    }
    if (estimateMin != null && estimateMin < 1) {
      throw ArgumentError.value(estimateMin, 'estimateMin', 'must be positive');
    }
    if (priority != null && (priority < 1 || priority > 4)) {
      throw ArgumentError.value(priority, 'priority', 'must be 1..4');
    }
    switch (timeMode) {
      case TimeMode.none:
        return (title: trimmed, dayPart: null, exactTime: null);
      case TimeMode.dayPart:
        if (dayPart == null) {
          throw ArgumentError.notNull('dayPart');
        }
        return (title: trimmed, dayPart: dayPart, exactTime: null);
      case TimeMode.exact:
        if (exactTime == null || exactTime < 0 || exactTime > 1439) {
          throw ArgumentError.value(exactTime, 'exactTime', 'must be 0..1439');
        }
        return (title: trimmed, dayPart: null, exactTime: exactTime);
    }
  }

  String _validTitle(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(title, 'title', 'is blank');
    return trimmed;
  }

  void _validStep(int? durationSec, int weekdayMask) {
    if (durationSec != null && durationSec < 1) {
      throw ArgumentError.value(durationSec, 'durationSec', 'must be positive');
    }
    if (weekdayMask < 1 || weekdayMask > allWeekdaysMask) {
      throw ArgumentError.value(weekdayMask, 'weekdayMask', 'must be 1..127');
    }
  }

  String? _blankToNull(String? text) {
    final trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _write(
    String id,
    RoutinesCompanion changes, {
    bool onlyLive = true,
  }) async {
    final stamped = changes.copyWith(
      updatedAt: Value(_nowMs),
      deviceId: Value(await _deviceId()),
    );
    final changed =
        await (_db.update(_db.routines)..where(
              (t) => onlyLive
                  ? t.id.equals(id) & t.deletedAt.isNull()
                  : t.id.equals(id),
            ))
            .write(stamped);
    if (changed == 0) throw StateError('Routine $id does not exist');
  }

  Future<void> _writeStep(String id, RoutineStepsCompanion changes) async {
    final stamped = changes.copyWith(
      updatedAt: Value(_nowMs),
      deviceId: Value(await _deviceId()),
    );
    final changed = await (_db.update(
      _db.routineSteps,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(stamped);
    if (changed == 0) throw StateError('Routine step $id does not exist');
  }

  Routine _toModel(RoutineRow row) => Routine(
    id: row.id,
    title: row.title,
    kind: RoutineKind.fromStorage(row.kind),
    rule: RecurrenceRule.parse(row.rule),
    startDate: LogicalDate.parse(row.startDate),
    sortKey: row.sortKey,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt, isUtc: true),
    notes: row.notes,
    emoji: row.emoji,
    color: row.color,
    projectId: row.projectId,
    estimateMin: row.estimateMin,
    priority: row.priority,
    endDate: row.endDate == null ? null : LogicalDate.parse(row.endDate!),
    timeMode: TimeMode.fromStorage(row.timeMode),
    dayPart: row.dayPart == null ? null : DayPart.fromStorage(row.dayPart!),
    exactTime: row.exactTime,
    advanceMode: AdvanceMode.fromStorage(row.advanceMode),
    carryOver: row.carryOver,
    continueOnLocked: row.continueOnLocked,
    remind: row.remind,
    active: row.active,
    visibleOn: row.visibleOn,
  );

  RoutineStep _toStep(RoutineStepRow row) => RoutineStep(
    id: row.id,
    routineId: row.routineId,
    title: row.title,
    sortKey: row.sortKey,
    durationSec: row.durationSec,
    weekdayMask: row.weekdayMask,
    sets: row.sets,
    reps: row.reps,
    weight: row.weight,
    restSec: row.restSec,
  );
}
