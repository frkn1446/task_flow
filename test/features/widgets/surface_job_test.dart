import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/features/widgets/presentation/widget_refresh.dart';

import '../../dnt34/work_support.dart';

class _Capture implements WidgetPort {
  final sent = <WidgetSnapshot>[];
  bool broken = false;

  @override
  Future<void> update(WidgetSnapshot snapshot) async {
    if (broken) throw StateError('no widgets');
    sent.add(snapshot);
  }
}

/// The headless engine's side of a tap (DNT-34 F7): the database is written
/// through the one service, then every widget gets the new truth.
void main() {
  late WorkApp app;
  late _Capture widgets;

  setUp(() {
    app = WorkApp();
    widgets = _Capture();
  });

  Future<WidgetSnapshot> tap(List<String> args, {DateTime? at}) async {
    await runSurfaceJob(
      args,
      at: at,
      db: app.harness.db,
      logger: MemoryLogger(),
      clock: app.harness.clock,
      timerPort: app.port,
      widgetPort: widgets,
    );
    return widgets.sent.last;
  }

  test('✓ on a routine closes it; a second tap changes nothing', () async {
    final id = await app.job(JobKind.rutin);
    await app.job(JobKind.gorev, title: 'Fatura');
    final after = await tap(['widget', 'complete', 'routine', id]);
    expect(after.jobs.single.title, 'Fatura');
    expect(await app.isOpen(JobKind.rutin, id), isFalse);
    final state = await app.picture();
    expect(await tap(['widget', 'complete', 'routine', id]), after);
    expect(await app.picture(), state);
  });

  test('▶, pause and Bitir from the widget', () async {
    final id = await app.job(JobKind.gorev);
    final started = await tap(['widget', 'start', 'task', id]);
    expect(started.runEndAt, app.now + 30 * 60000);
    expect(app.port.shown.last.targetKey, 'task:$id');
    app.minutes(10);
    // A quick tap on a timer the widget drew before it had an id.
    final paused = await tap(['widget', 'pause', '']);
    expect(paused.runEndAt, 0);
    expect(paused.jobs.single.leftMin, 20);
    final session = (await app.sessions.active())!;
    final done = await tap(['widget', 'finish', session.id]);
    expect(done.jobs, isEmpty);
    expect(await app.isOpen(JobKind.gorev, id), isFalse);
  });

  test('what counts is the tap, not when the engine was up', () async {
    final id = await app.job(JobKind.gorev);
    final tapped = app.harness.clock.now();
    app.advance(const Duration(seconds: 4));
    final started = await tap(['widget', 'start', 'task', id], at: tapped);
    expect(started.runEndAt, tapped.millisecondsSinceEpoch + 30 * 60000);
    app.minutes(2);
    final paused = app.harness.clock.now();
    app.advance(const Duration(seconds: 3));
    final after = await tap(['widget', 'pause', ''], at: paused);
    expect(after.jobs.single.elapsedMs, 2 * 60000 + 4000);
  });

  test('a new day: yesterday’s paused timer is closed', () async {
    final id = await app.job(JobKind.rutin);
    final session = await app.start(JobKind.rutin, id);
    app.minutes(5);
    await app.work.timer.pause(session.id);
    app.minutes(24 * 60);
    final s = await tap(['refresh']);
    expect(await app.sessions.active(), isNull);
    expect(s.jobs.single.leftMin, 30);
    expect(s.dayEndsAt, DateTime(2026, 12, 3, 4).millisecondsSinceEpoch);
  });

  test('a failure is thrown, so the early drawing is taken back', () async {
    final id = await app.job(JobKind.gorev);
    widgets.broken = true;
    await expectLater(
      tap(['widget', 'complete', 'task', id]),
      throwsStateError,
    );
    await expectLater(tap(['nowhere', 'pause', 'x']), throwsArgumentError);
  });
}
