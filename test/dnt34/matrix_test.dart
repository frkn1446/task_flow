import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/features/timer/data/surface_actions.dart';
import 'package:task_flow/features/timer/data/work_service.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/widgets/presentation/widget_refresh.dart';

import '../features/today/today_support.dart';
import 'work_support.dart';

/// Every cell of docs/DINAMIK_DENETIM.md §2: kind × action × surface. The
/// name of a test is the code of its cell; audit_doc_test.dart checks that
/// the document and this list are the same.
enum JobAction {
  baslat('start'),
  duraklat('pause'),
  devam('resume'),
  bastan('restart'),
  birak('leave'),
  bitir('finish'),
  atla('skip'),
  ertele('postpone'),
  gerial('undo'),
  sil('delete');

  new(this.sent);

  /// What a surface would send for it.
  final String sent;
}

/// The surfaces outside the app, by their code in the document.
const Map<String, Surface> outside = {
  'bil': Surface.notification,
  'wid': Surface.widget,
  'kut': Surface.tile,
};

String cell(JobKind kind, JobAction action, String surface) =>
    '${kind.name}-${action.name}-$surface';

Iterable<String> get matrixCodes => [
  for (final kind in JobKind.values)
    for (final action in JobAction.values)
      for (final surface in ['uyg', ...outside.keys])
        cell(kind, action, surface),
];

class _Widgets implements WidgetPort {
  WidgetSnapshot? last;

  @override
  Future<void> update(WidgetSnapshot snapshot) async => last = snapshot;
}

void main() {
  late WorkApp app;
  late _Widgets widgets;

  setUp(() {
    app = WorkApp();
    widgets = _Widgets();
  });

  /// A tap outside the app, the whole way through the headless entry.
  Future<WidgetSnapshot> tap(
    Surface surface,
    String action,
    List<String> args,
  ) async {
    await runSurfaceJob(
      [surface.name, action, ...args],
      db: app.harness.db,
      logger: MemoryLogger(),
      clock: app.harness.clock,
      timerPort: app.port,
      widgetPort: widgets,
    );
    return widgets.last!;
  }

  Future<TimerRecord?> open(JobKind kind, String id) =>
      app.sessions.openFor(kind.type, id);

  // --- In the app ---------------------------------------------------------

  Future<void> inApp(JobKind kind, JobAction action) async {
    final id = await app.job(kind);
    switch (action) {
      case JobAction.baslat:
        final other = await app.job(JobKind.gorev, title: 'öteki');
        await app.start(JobKind.gorev, other);
        final session = await app.start(kind, id);
        expect(session.isRunning, isTrue);
        expect((await open(JobKind.gorev, other))!.isRunning, isFalse);
        expect((await app.start(kind, id)).id, session.id);
      case JobAction.duraklat:
        final session = await app.start(kind, id);
        app.minutes(10);
        await app.work.timer.pause(session.id);
        app.minutes(5);
        expect((await open(kind, id))!.isRunning, isFalse);
        expect(await app.workedMinutes(kind, id), 10);
        expect(app.port.last!.running, isFalse);
      case JobAction.devam:
        final session = await app.start(kind, id);
        app.minutes(10);
        await app.work.timer.pause(session.id);
        app.minutes(5);
        await app.work.timer.resume(session.id);
        app.minutes(5);
        expect((await open(kind, id))!.id, session.id);
        expect(await app.workedMinutes(kind, id), 15);
      case JobAction.bastan:
        await app.start(kind, id);
        app.minutes(10);
        final before = await app.picture();
        final change = await app.work.restart(kind.type, id);
        expect((await open(kind, id))!.isRunning, isTrue);
        expect(await app.workedMinutes(kind, id), 0);
        await change.undo();
        expect(await app.picture(), before);
      case JobAction.birak:
        final session = await app.start(kind, id);
        app.minutes(10);
        await app.work.leave(session.id);
        expect(await open(kind, id), isNull);
        expect(await app.isOpen(kind, id), isTrue);
        expect(await app.workedMinutes(kind, id), 10);
        final short = await app.start(kind, id);
        app.advance(const Duration(seconds: 40));
        await app.work.leave(short.id);
        expect(await app.workedMinutes(kind, id), 10);
      case JobAction.bitir:
        final session = await app.start(kind, id);
        app.minutes(10);
        await app.work.finish(session.id);
        expect(await open(kind, id), isNull);
        expect(await app.isOpen(kind, id), isFalse);
        expect(await app.workedMinutes(kind, id), 10);
      case JobAction.atla:
        await app.start(kind, id);
        app.minutes(10);
        if (kind == JobKind.gorev) {
          // A single task has nothing to go on with: it is put off instead.
          final before = await app.picture();
          expect(await app.work.skipTask(id), isNull);
          expect(await app.picture(), before);
          return;
        }
        if (kind.isTask) {
          await app.work.skipTask(id);
          expect(await app.isOpen(kind, id), isTrue);
        } else {
          await app.work.skipRoutines({id}, workDay);
          expect(
            await app.outcome(id),
            kind == JobKind.kontrol
                ? RoutineOutcome.notNeeded
                : RoutineOutcome.skipped,
          );
        }
        expect(await open(kind, id), isNull);
        expect(await app.workedMinutes(kind, id), 10);
      case JobAction.ertele:
        await app.start(kind, id);
        app.minutes(10);
        await app.work.postponeTask(id, workDay.addDays(1));
        expect(await open(kind, id), isNull);
        expect((await app.tasks.get(id))!.plannedDate, workDay.addDays(1));
      case JobAction.gerial:
        final session = await app.start(kind, id);
        app.minutes(10);
        final before = await app.picture();
        for (final step in <Future<WorkChange?> Function()>[
          () => app.work.finish(session.id),
          () => app.work.leave(session.id),
          () => app.work.restart(kind.type, id),
          if (kind.isTask)
            () => app.work.postponeTask(id, workDay.addDays(1))
          else
            () => app.work.skipRoutines({id}, workDay),
          if (kind.isTask)
            () => app.work.deleteTasks({id})
          else
            () => app.work.deleteRoutine(id),
        ]) {
          final change = await step();
          expect(await app.picture(), isNot(before));
          await change!.undo();
          expect(await app.picture(), before);
        }
      case JobAction.sil:
        await app.start(kind, id);
        app.minutes(10);
        final change = kind.isTask
            ? await app.work.deleteTasks({id})
            : await app.work.deleteRoutine(id);
        expect(await app.sessions.open(), isEmpty);
        expect(await app.isOpen(kind, id), isFalse);
        await change.undo();
        expect(await app.isOpen(kind, id), isTrue);
        expect((await open(kind, id))!.isRunning, isTrue);
    }
  }

  // --- Outside ------------------------------------------------------------

  Future<void> fromOutside(
    JobKind kind,
    JobAction action,
    Surface surface,
  ) async {
    final id = await app.job(kind);
    final job = [if (kind.isTask) 'task' else 'routine', id];
    final key = job.join(':');
    if (action == JobAction.baslat) {
      if (surface != Surface.widget) {
        final before = await app.picture();
        await tap(surface, 'start', job);
        expect(await app.picture(), before);
        if (surface == Surface.tile) {
          // Without a timer the tile opens "Şimdi ne yapsam?".
          expect(deepLinkLocation(Uri.parse('taskflow://suggest')), '/suggest');
          expect(_kotlin('QuickTiles'), contains('taskflow://suggest'));
        }
        return;
      }
      final shown = await tap(surface, 'start', job);
      expect((await open(kind, id))!.isRunning, isTrue);
      expect(app.port.last!.targetKey, key);
      expect(shown.runEndAt, app.now + 30 * minuteMs);
      return;
    }

    final session = await app.start(kind, id);
    app.minutes(10);
    final offered = surfaceActions[surface]!.contains(action.sent);
    if (action == JobAction.devam) {
      await app.work.timer.pause(session.id);
      app.minutes(5);
    }
    final before = await app.picture();
    final shown = await tap(surface, action.sent, [session.id]);
    if (!offered) {
      expect(await app.picture(), before);
      expect(shown.jobs.map((j) => j.key), contains(key));
      return;
    }
    switch (action) {
      case JobAction.duraklat:
        expect((await open(kind, id))!.isRunning, isFalse);
        // What is left is real and no longer runs (never 00:00).
        final row = shown.jobs.firstWhere((j) => j.key == key);
        expect(row.leftMin, 20);
        expect(row.plannedMs - row.elapsedMs, 20 * minuteMs);
        expect(app.port.last!.elapsedMs, 10 * minuteMs);
        expect(shown.runEndAt, 0);
      case JobAction.devam:
        expect((await open(kind, id))!.isRunning, isTrue);
        expect(shown.runEndAt, app.now + 20 * minuteMs);
        expect(app.port.last!.running, isTrue);
      case JobAction.bitir:
        expect(await app.isOpen(kind, id), isFalse);
        expect(await open(kind, id), isNull);
        expect(await app.workedMinutes(kind, id), 10);
        expect(shown.jobs.map((j) => j.key), isNot(contains(key)));
        // Finished in the app the job looks the same.
        final other = WorkApp();
        final twin = await other.job(kind);
        final s = await other.start(kind, twin);
        other.minutes(10);
        await other.work.finish(s.id);
        expect(await other.isOpen(kind, twin), isFalse);
        expect(await other.workedMinutes(kind, twin), 10);
      case _:
        fail('Not offered outside the app: $action');
    }
    expect(app.port.clears > 0, action == JobAction.bitir);
  }

  for (final kind in JobKind.values) {
    group(kind.name, () {
      for (final action in JobAction.values) {
        if (action != JobAction.ertele || kind.isTask) {
          test(cell(kind, action, 'uyg'), () => inApp(kind, action));
        }
        for (final MapEntry(key: code, value: surface) in outside.entries) {
          test(
            cell(kind, action, code),
            () => fromOutside(kind, action, surface),
          );
        }
      }
      if (!kind.isTask) {
        // A routine is not put off: its menu offers "Bugün atla" only.
        testWidgets(cell(kind, JobAction.ertele, 'uyg'), (tester) async {
          await TodayApp.open(
            tester,
            seed: (a) async {
              final r = await a.routines.create(
                title: 'Rutin',
                kind: kind.routineKind,
                startDate: testDay,
              );
              if (kind.isStepped) {
                await a.routines.addStep(r.id, title: 'a', durationSec: 60);
              }
            },
          );
          await tester.longPress(find.text('Rutin'));
          await tester.pumpAndSettle();
          expect(find.text('Bugün atla'), findsOneWidget);
          expect(find.text('Ertele'), findsNothing);
        });
      }
    });
  }

  test('there are 240 different cells', () {
    expect(matrixCodes.toSet(), hasLength(240));
  });
}

String _kotlin(String name) =>
    File('android/app/src/main/kotlin/com/furkan/task_flow/$name.kt')
        .readAsStringSync();
