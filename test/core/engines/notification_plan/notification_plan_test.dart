import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/notification_plan/notification_plan.dart';

void main() {
  // Tuesday 2026-12-01, 10:00.
  final now = DateTime(2026, 12, 1, 10);
  LogicalDate d(int day) => LogicalDate(2026, 12, day);
  const s = NotificationSettings();

  List<PlannedNotification> plan({
    NotificationSettings settings = s,
    List<PlanDay>? days,
    List<ReminderInput> reminders = const [],
    List<DeadlineInput> deadlines = const [],
    List<RoutineStartInput> routines = const [],
    DateTime? at,
  }) => planNotifications(
    now: at ?? now,
    settings: settings,
    days: days ?? [PlanDay(date: d(1)), PlanDay(date: d(2))],
    reminders: reminders,
    deadlines: deadlines,
    routines: routines,
  );

  List<String> ids(List<PlannedNotification> l) => [for (final n in l) n.id];

  test('default day: morning is past, summary and evening come', () {
    final l = plan();
    expect(ids(l), [
      'summary:2026-12-01',
      'plan-evening:2026-12-01',
      'plan-morning:2026-12-02',
      'summary:2026-12-02',
      'plan-evening:2026-12-02',
    ]);
    expect(l.first.at, DateTime(2026, 12, 1, 17));
    expect(l.first.target, '/today');
  });

  test('a planned evening drops tomorrow morning and the evening call', () {
    final l = plan(
      days: [
        PlanDay(date: d(1)),
        PlanDay(date: d(2), planned: true),
      ],
    );
    expect(ids(l), contains('summary:2026-12-02'));
    expect(ids(l), isNot(contains('plan-morning:2026-12-02')));
    expect(ids(l), isNot(contains('plan-evening:2026-12-01')));
  });

  test('a locked day gets no planning or summary; tomorrow locked: no '
      'evening call', () {
    final l = plan(
      days: [
        PlanDay(date: d(1)),
        PlanDay(date: d(2), locked: true),
      ],
    );
    // The evening of the locked day itself still plans the day after.
    expect(ids(l), ['summary:2026-12-01', 'plan-evening:2026-12-02']);
  });

  test('the summary carries the work left and what does not fit', () {
    final l = plan(
      days: [PlanDay(date: d(1), minutesOver: 130, minutesWork: 200)],
    );
    final n = l.firstWhere((n) => n.kind == NotifKind.summary);
    expect(n.minutesOver, 130);
    expect(n.minutesWork, 200);
  });

  test('switches turn their notifications off', () {
    const off = NotificationSettings(
      evening: false,
      morning: false,
      summary: false,
      weekly: false,
    );
    expect(plan(settings: off), isEmpty);
  });

  test('weekly review on Sundays only', () {
    final l = plan(
      days: [
        PlanDay(date: d(5)),
        PlanDay(date: d(6)),
      ],
    );
    expect(ids(l).where((i) => i.startsWith('weekly')), ['weekly:2026-12-06']);
    expect(l.firstWhere((n) => n.id.startsWith('weekly')).at.hour, 20);
  });

  test('quiet hours move a notification to their end, or drop it', () {
    const late = NotificationSettings(eveningMin: 23 * 60 + 30);
    final moved = plan(
      settings: late,
      days: [PlanDay(date: d(1))],
    ).firstWhere((n) => n.kind == NotifKind.planEvening);
    expect(moved.at, DateTime(2026, 12, 2, 7));
    const skip = NotificationSettings(
      eveningMin: 23 * 60 + 30,
      quietSkip: true,
    );
    expect(
      plan(
        settings: skip,
        days: [PlanDay(date: d(1))],
      ).where((n) => n.kind == NotifKind.planEvening),
      isEmpty,
    );
    // After midnight, before the end: same morning.
    expect(
      applyQuietHours(DateTime(2026, 12, 2, 3), s),
      DateTime(2026, 12, 2, 7),
    );
    // A non-wrapping window and the switch off.
    const day = NotificationSettings(quietStartMin: 600, quietEndMin: 720);
    expect(
      applyQuietHours(DateTime(2026, 12, 2, 9), day),
      DateTime(2026, 12, 2, 9),
    );
    expect(
      applyQuietHours(DateTime(2026, 12, 2, 11), day),
      DateTime(2026, 12, 2, 12),
    );
    const none = NotificationSettings(quiet: false);
    expect(
      applyQuietHours(DateTime(2026, 12, 2, 3), none),
      DateTime(2026, 12, 2, 3),
    );
  });

  test('reminders: timed, all day at the default time, linked to a task', () {
    final l = plan(
      days: const [],
      reminders: [
        ReminderInput(id: 'a', date: d(3), title: 'Ara', timeMin: 14 * 60),
        ReminderInput(id: 'b', date: d(3), title: 'Gün', taskId: 't1'),
      ],
    );
    expect(l.first.at, DateTime(2026, 12, 3, 9));
    expect(l.first.target, '/task/t1');
    expect(l.last.at, DateTime(2026, 12, 3, 14));
    expect(l.last.target, '/calendar');
    expect(l.last.title, 'Ara');
  });

  test('deadline reminder a day before; 0 days turns it off', () {
    final dl = [
      DeadlineInput(id: 'p', title: 'Tez', date: d(10), target: '/projects/p'),
    ];
    final l = plan(days: const [], deadlines: dl);
    expect(l.single.at, DateTime(2026, 12, 9, 9));
    expect(l.single.kind, NotifKind.deadline);
    expect(
      plan(
        days: const [],
        deadlines: dl,
        settings: const NotificationSettings(deadlineDays: 0),
      ),
      isEmpty,
    );
    expect(
      plan(
        days: const [],
        deadlines: dl,
        settings: const NotificationSettings(reminders: false),
      ),
      isEmpty,
    );
  });

  test('routine starts, one per day; the past is left out', () {
    final l = plan(
      days: const [],
      routines: [
        RoutineStartInput(id: 'r', title: 'Spor', date: d(1), timeMin: 9 * 60),
        RoutineStartInput(id: 'r', title: 'Spor', date: d(2), timeMin: 9 * 60),
      ],
    );
    expect(ids(l), ['routine:r:2026-12-02']);
  });

  test('equal notifications compare equal', () {
    final a = plan(days: [PlanDay(date: d(1))]);
    final b = plan(days: [PlanDay(date: d(1))]);
    expect(a, b);
    expect(a.first.hashCode, b.first.hashCode);
    expect(a.first == a.last, isFalse);
  });

  test(
    'the diff cancels what is gone and schedules what is new or changed',
    () {
      final old = plan(
        days: [
          PlanDay(date: d(1)),
          PlanDay(date: d(2)),
        ],
      );
      final next = plan(
        days: [
          PlanDay(date: d(1), minutesOver: 60),
          PlanDay(date: d(2), locked: true),
        ],
      );
      final diff = diffNotifications(old, next);
      expect(
        diff.cancel,
        containsAll(['summary:2026-12-02', 'plan-morning:2026-12-02']),
      );
      expect(ids(diff.schedule), ['summary:2026-12-01']);
      final same = diffNotifications(old, old);
      expect(same.cancel, isEmpty);
      expect(same.schedule, isEmpty);
    },
  );

  test('ids are time ordered, ties by id', () {
    final l = plan(
      days: const [],
      reminders: [
        ReminderInput(id: 'b', date: d(3), title: 'B', timeMin: 600),
        ReminderInput(id: 'a', date: d(3), title: 'A', timeMin: 600),
      ],
    );
    expect(ids(l), ['reminder:a', 'reminder:b']);
  });

  test('json round trip keeps every field', () {
    final n = PlannedNotification(
      id: 'x',
      at: DateTime(2026, 12, 3, 9),
      channel: NotifChannel.dailySummary,
      kind: NotifKind.summary,
      title: 'T',
      minutesOver: 5,
      minutesWork: 6,
      target: '/today',
    );
    expect(PlannedNotification.fromJson(n.toJson()), n);
    expect(
      () => PlannedNotification.fromJson({...n.toJson(), 'kind': 'zzz'}),
      throwsArgumentError,
    );
  });

  group('idle nudge (ROADMAP 3.2.1)', () {
    const on = NotificationSettings(
      nudge: true,
      evening: false,
      morning: false,
      summary: false,
      weekly: false,
    );
    List<PlannedNotification> nudge({
      NotificationSettings settings = on,
      DateTime? last,
      bool work = true,
      bool locked = false,
    }) => planNotifications(
      now: now,
      settings: settings,
      days: [PlanDay(date: d(1), locked: locked)],
      lastActivity: last,
      hasOpenWork: work,
    );

    test('off by default', () {
      expect(
        nudge(settings: const NotificationSettings())
            .where((n) => n.kind == NotifKind.nudge),
        isEmpty,
      );
    });

    test('two hours after the last activity, or after now', () {
      expect(
        nudge(last: DateTime(2026, 12, 1, 9)).single.at,
        DateTime(2026, 12, 1, 11),
      );
      expect(nudge().single.at, DateTime(2026, 12, 1, 12));
      expect(
        nudge(last: DateTime(2026, 12, 1, 11)).single.at,
        DateTime(2026, 12, 1, 13),
      );
      expect(nudge().single.kind, NotifKind.nudge);
      expect(nudge().single.target, '/suggest');
    });

    test('nothing to do, a locked day or quiet hours: no nudge', () {
      expect(nudge(work: false), isEmpty);
      expect(nudge(locked: true), isEmpty);
      const skip = NotificationSettings(
        nudge: true,
        quietSkip: true,
        evening: false,
        morning: false,
        summary: false,
        weekly: false,
      );
      expect(nudge(settings: skip, last: DateTime(2026, 12, 1, 21)), isEmpty);
    });

    test('the wait is a setting', () {
      const four = NotificationSettings(
        nudge: true,
        nudgeHours: 4,
        evening: false,
        morning: false,
        summary: false,
        weekly: false,
      );
      expect(nudge(settings: four).single.at, DateTime(2026, 12, 1, 14));
    });
  });
}
