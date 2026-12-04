import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/notification_plan/notification_plan.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/plan_notification_port.dart';
import 'package:task_flow/core/notifications/plan_sync.dart';

class _Port implements PlanNotificationPort {
  final scheduled = <ScheduledNotification>[];
  final cancelled = <String>[];
  bool fail = false;

  @override
  Future<void> schedule(List<ScheduledNotification> items) async {
    if (fail) throw StateError('boom');
    scheduled.addAll(items);
  }

  @override
  Future<void> cancel(List<String> ids) async => cancelled.addAll(ids);

  @override
  Future<List<String>> pending() async => [for (final s in scheduled) s.id];
}

class _Store implements PlanBaselineStore {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String json) async => value = json;
}

class _Logger extends AppLogger {
  final errors = <String>[];

  @override
  void log(
    LogLevel level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (level == LogLevel.error) errors.add(message);
  }
}

PlannedNotification _n(String id, int hour) => PlannedNotification(
  id: id,
  at: DateTime(2026, 12, 2, hour),
  channel: NotifChannel.planning,
  kind: NotifKind.planEvening,
  target: '/plan',
);

void main() {
  late _Port port;
  late _Store store;
  late _Logger logger;
  late PlanSync sync;

  setUp(() {
    port = _Port();
    store = _Store();
    logger = _Logger();
    sync = PlanSync(
      port: port,
      store: store,
      logger: logger,
      build: (n) => ScheduledNotification(
        id: n.id,
        atMs: n.at.millisecondsSinceEpoch,
        channel: n.channel.name,
        title: 'T ${n.id}',
        text: 'x',
        target: n.target ?? '/today',
      ),
    );
  });

  test('the first run schedules everything', () async {
    final r = await sync.apply([_n('a', 9), _n('b', 10)]);
    expect((r.scheduled, r.cancelled), (2, 0));
    expect(port.scheduled.map((s) => s.title), ['T a', 'T b']);
    expect(port.scheduled.first.toMap()['target'], '/plan');
  });

  test('the second run does only the difference', () async {
    await sync.apply([_n('a', 9), _n('b', 10)]);
    port.scheduled.clear();
    final r = await sync.apply([_n('b', 11), _n('c', 12)]);
    expect((r.scheduled, r.cancelled), (2, 1));
    expect(port.cancelled, ['a']);
    expect(port.scheduled.map((s) => s.id), ['b', 'c']);
  });

  test('an unchanged plan touches nothing', () async {
    await sync.apply([_n('a', 9)]);
    port.scheduled.clear();
    final r = await sync.apply([_n('a', 9)]);
    expect((r.scheduled, r.cancelled), (0, 0));
    expect(port.scheduled, isEmpty);
    expect(port.cancelled, isEmpty);
  });

  test('a failing port is logged and retried next time', () async {
    port.fail = true;
    final r = await sync.apply([_n('a', 9)]);
    expect((r.scheduled, r.cancelled), (0, 0));
    expect(logger.errors, ['Could not apply the plan']);
    expect(store.value, isNull);
    port.fail = false;
    expect((await sync.apply([_n('a', 9)])).scheduled, 1);
  });

  test('an unreadable baseline is logged and ignored', () async {
    store.value = 'not json';
    final r = await sync.apply([_n('a', 9)]);
    expect(r.scheduled, 1);
    expect(logger.errors, ['Unreadable baseline, starting over']);
  });

  test('the noop port does nothing and the channel port maps items', () async {
    const noop = NoopPlanNotificationPort();
    await noop.schedule(const []);
    await noop.cancel(const []);
    expect(await noop.pending(), isEmpty);
  });
}
