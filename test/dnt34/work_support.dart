import 'package:drift/drift.dart' show DataClass;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/db/ui_state_store.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/data/timer_repository.dart';
import 'package:task_flow/features/timer/data/work_service.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../support/fake_timer_port.dart';
import '../support/harness.dart';

/// The test clock's "today" (see `AppHarness`): Tuesday 2026-12-01.
final LogicalDate workDay = LogicalDate(2026, 12, 1);

/// The kinds of job of docs/DINAMIK_DENETIM.md, by the code used there.
enum JobKind {
  gorev,
  proje,
  rutin,
  adimli,
  kontrol,
  spor;

  bool get isTask => this == gorev || this == proje;
  bool get isStepped => this == adimli || this == spor;
  TimerTargetType get type =>
      isTask ? TimerTargetType.task : TimerTargetType.routine;
  RoutineKind get routineKind => switch (this) {
    JobKind.adimli => RoutineKind.chain,
    JobKind.kontrol => RoutineKind.check,
    JobKind.spor => RoutineKind.workout,
    _ => RoutineKind.single,
  };
}

/// The app's own providers over an in-memory database, without any screen.
class WorkApp {
  factory() {
    final harness = AppHarness();
    final port = FakeTimerNotificationPort();
    final container = ProviderContainer(
      overrides: [
        ...harness.overrides(),
        timerNotificationPortProvider.overrideWithValue(port),
      ],
    );
    addTearDown(container.dispose);
    return WorkApp._(harness, port, container);
  }

  new _(this.harness, this.port, this.container);

  final AppHarness harness;
  final FakeTimerNotificationPort port;
  final ProviderContainer container;

  WorkService get work => container.read(workServiceProvider);
  TimerRepository get sessions => container.read(timerRepositoryProvider);
  TaskRepository get tasks => container.read(taskRepositoryProvider);
  RoutineRepository get routines => container.read(routineRepositoryProvider);
  UiStateStore get ui => container.read(uiStateStoreProvider);

  void advance(Duration by) =>
      harness.clock.jumpTo(harness.clock.now().add(by));

  void minutes(int n) => advance(Duration(minutes: n));

  int get now => harness.clock.now().toUtc().millisecondsSinceEpoch;

  /// Lets the live queries answer. After the wait come many turns of the
  /// event loop: on a busy machine the timer is due before the queries had
  /// theirs.
  Future<void> settle() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    for (var i = 0; i < 200; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  /// A job of [kind] that is open today, 30 minutes long; returns its id. A
  /// project task has a second one behind it.
  Future<String> job(JobKind kind, {int? min = 30, String? title}) async {
    final name = title ?? kind.name;
    if (kind.isTask) {
      final tasks = container.read(taskRepositoryProvider);
      final projectId = kind == JobKind.proje
          ? (await container
                    .read(projectRepositoryProvider)
                    .create(name: 'Proje'))
                .id
          : null;
      final task = await tasks.create(
        title: name,
        estimateMin: min,
        projectId: projectId,
        plannedDate: workDay,
      );
      if (projectId != null) {
        await tasks.create(title: 'sonraki', projectId: projectId);
      }
      return task.id;
    }
    final routines = container.read(routineRepositoryProvider);
    final routine = await routines.create(
      title: name,
      kind: kind.routineKind,
      startDate: workDay,
      estimateMin: kind.isStepped ? null : min,
    );
    if (kind.isStepped) {
      for (final step in ['a', 'b', 'c']) {
        await routines.addStep(
          routine.id,
          title: step,
          durationSec: min == null ? null : min * 20,
        );
      }
    }
    return routine.id;
  }

  Future<TimerRecord> start(JobKind kind, String id) async =>
      (await work.start(kind.type, id))!;

  /// Whether the job still wants to be done on [day].
  Future<bool> isOpen(JobKind kind, String id, {LogicalDate? day}) async {
    if (kind.isTask) {
      final task = await container.read(taskRepositoryProvider).get(id);
      return task != null && !task.isDone;
    }
    if (await container.read(routineRepositoryProvider).get(id) == null) {
      return false;
    }
    return await outcome(id, day: day) == null;
  }

  Future<RoutineOutcome?> outcome(String id, {LogicalDate? day}) async =>
      (await container
              .read(routineLogRepositoryProvider)
              .get(id, day ?? workDay))
          ?.outcome;

  Future<int> workedMinutes(JobKind kind, String id) async =>
      await sessions.workedMs(kind.type, id) ~/ minuteMs;

  /// Every live row that decides what the user sees, without the stamps a
  /// write leaves (when, by which device). Two equal pictures = the same app.
  Future<Map<String, Object?>> picture() async {
    final db = harness.db;
    Iterable<Map<String, Object?>> live(
      List<DataClass> rows, {
      String? dropWhen,
    }) sync* {
      for (final row in rows) {
        final json = row.toJson();
        if (json['deletedAt'] != null) continue;
        if (dropWhen != null && json['state'] == dropWhen) continue;
        yield json
          ..remove('updatedAt')
          ..remove('deviceId')
          ..remove('createdAt');
      }
    }

    Map<String, Object?> byId(Iterable<Map<String, Object?>> rows) => {
      for (final r in rows) '${r['id'] ?? r['key']}': '$r',
    };
    return {
      ...byId(live(await db.select(db.tasks).get())),
      ...byId(live(await db.select(db.projects).get())),
      ...byId(live(await db.select(db.routines).get())),
      ...byId(live(await db.select(db.routineLogs).get())),
      ...byId(live(await db.select(db.progressLogs).get())),
      ...byId(
        live(await db.select(db.timerSessions).get(), dropWhen: 'cancelled'),
      ),
      ...byId(live(await db.select(db.uiState).get())),
    };
  }
}
