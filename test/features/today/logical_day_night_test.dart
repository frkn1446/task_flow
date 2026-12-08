import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/notification_plan/notification_plan.dart';
import 'package:task_flow/core/engines/pace/pace.dart';
import 'package:task_flow/core/engines/stats/stats.dart';
import 'package:task_flow/core/engines/suggest/suggest.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/planning/presentation/plan_screen.dart';
import 'package:task_flow/features/planning/presentation/plan_sync_providers.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/stats/presentation/stats_providers.dart';
import 'package:task_flow/features/suggest/presentation/suggest_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/today/presentation/budget_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/features/weekly_review/presentation/weekly_providers.dart';

import '../../support/harness.dart';

/// Between midnight and the start of the day (04:00) it is still yesterday
/// (ENGINES §1). Everything that dates an instant or places a time of day on
/// a day has to agree (DNT-31).
///
/// The times are chosen so that neither the calendar day nor the UTC day of
/// the instant equals the logical day, whatever the zone of the machine.
void main() {
  LogicalDate day(int d, [int month = 12]) => LogicalDate(2026, month, d);

  /// A container whose clock starts at [now].
  (AppHarness, ProviderContainer) open(DateTime now) {
    final h = AppHarness()..clock.jumpTo(now);
    final c = ProviderContainer(overrides: h.overrides());
    addTearDown(c.dispose);
    return (h, c);
  }

  Future<void> turn(
    ProviderContainer c,
    SettingDef<bool> setting, {
    required bool on,
  }) => c.read(settingsStoreProvider).write(setting, on);

  /// Lets the live queries of [provider]'s inputs deliver.
  Future<T> settled<T>(
    ProviderContainer c,
    ProviderListenable<T> provider,
  ) async {
    final subscription = c.listen(provider, (_, _) {});
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    return subscription.read();
  }

  test('the planning screen opens on tomorrow from noon and at night', () {
    bool tomorrow(int hour) => plansTomorrowByDefault(
      DateTime(2026, 12, 2, hour),
      dayStartMinutes: 240,
    );
    expect(tomorrow(1), isTrue);
    expect(tomorrow(5), isFalse);
    expect(tomorrow(11), isFalse);
    expect(tomorrow(12), isTrue);
  });

  group('statistics', () {
    test('a task done at 03:30 belongs to the day before', () async {
      final (_, c) = open(DateTime(2026, 12, 2, 3, 30));
      final tasks = c.read(taskRepositoryProvider);
      final task = await tasks.create(title: 'Gece işi');
      await tasks.complete(task.id);

      final done = await settled(c, statTasksProvider);
      expect(done.single.doneOn, day(1));
      c.read(statsPeriodChoiceProvider.notifier).set(StatsPeriod.day);
      expect((await settled(c, statsOverviewProvider)).completed, 1);
    });
  });

  group('weekly review', () {
    test('Sunday night still counts for the week that ends', () async {
      // Monday 03:30: the logical day is Sunday 29 November.
      final (_, c) = open(DateTime(2026, 11, 30, 3, 30));
      final tasks = c.read(taskRepositoryProvider);
      final task = await tasks.create(title: 'Pazar gecesi');
      await tasks.complete(task.id);

      final summary = await settled(c, weekSummaryProvider);
      expect(summary.completedTasks, 1);
    });
  });

  group('pace', () {
    test('a project made at 03:30 starts its pace the day before', () async {
      final (_, c) = open(DateTime(2026, 12, 2, 3, 30));
      final project = await c
          .read(projectRepositoryProvider)
          .create(
            name: 'Kitap',
            deadline: day(11),
            targetUnit: 'sayfa',
            targetTotal: 100,
          );
      final series = await settled(c, projectPaceSeriesProvider(project));
      expect(series.first.date, day(1));
    });

    test('a task target without a start counts from the night too', () async {
      // Made at 03:30 on 28 November, still the 27th. Ten days to the 7th;
      // on the 1st four are gone, so 40 of 100 are expected and 29 is
      // behind. Dated by the calendar it would still pass as on track.
      final (h, c) = open(DateTime(2026, 11, 28, 3, 30));
      final tasks = c.read(taskRepositoryProvider);
      final made = await tasks.create(title: 'Makale', deadline: day(7));
      await tasks.update(made.copyWith(targetUnit: 'sayfa', targetTotal: 100));
      h.clock.jumpTo(DateTime(2026, 12, 1, 9, 30));
      await c
          .read(progressLogRepositoryProvider)
          .add(ownerType: 'task', ownerId: made.id, date: day(1), amount: 29);
      final task = (await tasks.get(made.id))!;
      final pace = await settled(c, taskPaceProvider(task));
      expect(pace!.status, PaceStatus.behind);
    });
  });

  group('suggestions', () {
    test('a project untouched since a night counts that night right', () async {
      // Made at 02:00 on 28 November, which is still the 27th: on the 1st of
      // December that is four days, past the "neglected" mark of three.
      final (h, c) = open(DateTime(2026, 11, 28, 2));
      final project = await c
          .read(projectRepositoryProvider)
          .create(name: 'Unutulan');
      await c
          .read(taskRepositoryProvider)
          .create(title: 'Bekleyen iş', projectId: project.id);
      h.clock.jumpTo(DateTime(2026, 12, 1, 9, 30));

      final result = await settled(c, suggestionsProvider(1, 120, null));
      final reasons = result.ranked.single.reasons;
      expect(
        reasons.where((r) => r.kind == SuggestReasonKind.projectIdle),
        hasLength(1),
      );
      expect(reasons.single.value, 4);
    });
  });

  group('idle nudge', () {
    test('counts from a task done in the night', () async {
      final (h, c) = open(DateTime(2026, 12, 2, 3, 30));
      await turn(c, AppSettings.notifyNudge, on: true);
      await turn(c, AppSettings.notifyQuiet, on: false);
      final tasks = c.read(taskRepositoryProvider);
      final done = await tasks.create(title: 'Bitti', plannedDate: day(1));
      await tasks.create(title: 'Açık', plannedDate: day(1));
      await tasks.complete(done.id);
      h.clock.jumpTo(DateTime(2026, 12, 2, 3, 45));

      await settled(c, todayDataProvider(1));
      final plan = await settled(c, plannedNotificationsProvider);
      final nudge = plan.singleWhere((n) => n.kind == NotifKind.nudge);
      // Two hours after the task, not two hours after "now".
      expect(nudge.at, DateTime(2026, 12, 2, 5, 30));
    });
  });

  group('day budget in wake mode', () {
    test('after midnight the waking window is over', () async {
      final (_, c) = open(DateTime(2026, 12, 2, 1));
      await turn(c, AppSettings.wakeMode, on: true);
      await c
          .read(taskRepositoryProvider)
          .create(title: 'İş', plannedDate: day(1), estimateMin: 30);
      final budget = await settled(c, dayBudgetProvider(1));
      expect(budget.result.remainingTime, 0);
    });
  });

  group('notification times (engine)', () {
    const settings = NotificationSettings(
      evening: false,
      morning: false,
      summary: false,
      weekly: false,
      quiet: false,
      deadlineDays: 0,
    );

    test('quiet hours read the nudge in local time', () {
      // A stored (UTC) activity at 22:00: two hours later is midnight, which
      // is quiet, so the nudge waits for 07:00.
      final plan = planNotifications(
        now: DateTime(2026, 12, 1, 22, 5),
        settings: const NotificationSettings(
          evening: false,
          morning: false,
          summary: false,
          weekly: false,
          reminders: false,
          nudge: true,
        ),
        days: [PlanDay(date: day(1))],
        lastActivity: DateTime(2026, 12, 1, 22).toUtc(),
        hasOpenWork: true,
      );
      expect(plan.single.at, DateTime(2026, 12, 2, 7));
    });

    test('a night routine of a day rings after midnight', () {
      final plan = planNotifications(
        now: DateTime(2026, 12, 1, 9),
        settings: settings,
        days: [PlanDay(date: day(1))],
        routines: [
          RoutineStartInput(id: 'r', title: 'İlaç', date: day(1), timeMin: 60),
        ],
      );
      expect(plan.single.at, DateTime(2026, 12, 2, 1));
    });

    test('a reminder for later tonight is not taken as past', () {
      // 00:30 on the 2nd, still the 1st: "today 02:00" is ahead.
      final plan = planNotifications(
        now: DateTime(2026, 12, 2, 0, 30),
        settings: settings,
        days: [PlanDay(date: day(1))],
        reminders: [
          ReminderInput(id: 'x', date: day(1), title: 'Çamaşır', timeMin: 120),
        ],
      );
      expect(plan.single.at, DateTime(2026, 12, 2, 2));
    });
  });
}
