import 'dart:async';
import 'dart:io' show Platform;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/app/locale.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/budget/budget.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';
import 'package:task_flow/core/engines/notification_plan/notification_plan.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/plan_notification_port.dart';
import 'package:task_flow/core/notifications/plan_sync.dart';
import 'package:task_flow/core/platform/device_bit_provider.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/calendar/presentation/day_info_provider.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/budget_text.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

part 'plan_sync_providers.g.dart';

/// How many days ahead the notifications are armed.
const planHorizonDays = 7;

/// The notification layer: the Android code on Android, nothing elsewhere.
/// Tests override it with a fake.
@Riverpod(keepAlive: true)
PlanNotificationPort planNotificationPort(Ref ref) => Platform.isAndroid
    ? const ChannelPlanNotificationPort()
    : const NoopPlanNotificationPort();

/// Whether the plan is kept in sync with the system (Android only).
@riverpod
bool planSyncEnabled(Ref ref) => Platform.isAndroid;

class _MetaBaseline implements PlanBaselineStore {
  const new(this._meta);

  static const key = 'plan_notifications';

  final AppMetaStore _meta;

  @override
  Future<String?> read() => _meta.get(key);

  @override
  Future<void> write(String json) => _meta.set(key, json);
}

/// The notification settings as the engine takes them.
@riverpod
NotificationSettings notificationSettings(Ref ref) {
  T s<T extends Object>(SettingDef<T> def) => ref.watch(settingProvider(def));
  return NotificationSettings(
    evening: s(AppSettings.notifyEvening),
    eveningMin: s(AppSettings.notifyEveningTime),
    morning: s(AppSettings.notifyMorning),
    morningMin: s(AppSettings.notifyMorningTime),
    summary: s(AppSettings.notifySummary),
    summaryMin: s(AppSettings.notifySummaryTime),
    weekly: s(AppSettings.notifyWeekly),
    weeklyMin: s(AppSettings.notifyWeeklyTime),
    reminders: s(AppSettings.notifyReminders),
    deadlineDays: s(AppSettings.notifyDeadlineDays),
    deadlineMin: s(AppSettings.notifyDeadlineTime),
    quiet: s(AppSettings.notifyQuiet),
    quietStartMin: s(AppSettings.notifyQuietStart),
    quietEndMin: s(AppSettings.notifyQuietEnd),
    quietSkip: s(AppSettings.notifyQuietMode) == 'skip',
    nudge: s(AppSettings.notifyNudge),
    nudgeHours: s(AppSettings.notifyNudgeHours),
  );
}

/// What should be armed now: the engine over the live data.
@riverpod
List<PlannedNotification> plannedNotifications(Ref ref) {
  final today = ref.watch(todayProvider);
  final now = ref.watch(clockProvider).now();
  final settings = ref.watch(notificationSettingsProvider);
  final ranges = ref.watch(lockedRangesProvider);
  final dayStart = ref.watch(settingProvider(AppSettings.dayStart));
  final window = [for (var i = 0; i < planHorizonDays; i++) today.addDays(i)];

  final days = <PlanDay>[];
  for (final date in window) {
    final info = ref.watch(dayInfoProvider(date));
    final plan = ref.watch(dayPlanProvider(date)).value;
    days.add(
      PlanDay(
        date: date,
        locked: isFullyLocked(ranges, date),
        planned: plan?.plannedAt != null,
        minutesOver: _overAt(info.budget, settings.summaryMin),
        minutesWork: info.budget.remainingWork,
      ),
    );
  }

  final tasks = ref.watch(allTasksProvider).value ?? const [];
  final projects = ref.watch(projectsProvider).value ?? const [];
  final reminders = ref.watch(remindersProvider).value ?? const [];
  final taskTimes = ref.watch(taskTimesProvider);
  final entries = ref.watch(routineEntriesProvider);

  final routineStarts = <RoutineStartInput>[];
  for (final e in entries) {
    final r = e.routine;
    if (!r.active ||
        !r.remind ||
        r.timeMode != TimeMode.exact ||
        r.exactTime == null) {
      continue;
    }
    for (final date in window) {
      final locked = isFullyLocked(ranges, date);
      if (locked && !r.schedule.continueOnLocked) continue;
      if (isScheduled(
        r.schedule.rule,
        r.schedule.startDate,
        r.schedule.endDate,
        date,
      )) {
        routineStarts.add(
          RoutineStartInput(
            id: r.id,
            title: r.title,
            date: date,
            timeMin: r.exactTime!,
          ),
        );
      }
    }
  }

  // The last activity of today: the end of a timer session or a task done.
  DateTime? last;
  for (final t in tasks) {
    final done = t.doneAt;
    if (t.isDone &&
        done != null &&
        logicalDateOfInstant(done, dayStartMinutes: dayStart) == today) {
      if (last == null || done.isAfter(last)) last = done;
    }
  }
  final records = ref.watch(daySessionsProvider(today)).value ?? const [];
  for (final r in records) {
    final end = r.session.endedAt;
    if (end == null) continue;
    final at = DateTime.fromMillisecondsSinceEpoch(end);
    if (last == null || at.isAfter(last)) last = at;
  }
  final view = ref.watch(todayDataProvider(ref.watch(deviceBitProvider))).view;
  final hasOpenWork =
      view.routines.isNotEmpty || view.tasks.isNotEmpty || view.next.isNotEmpty;

  return planNotifications(
    dayStartMinutes: dayStart,
    lastActivity: last,
    hasOpenWork: hasOpenWork,
    now: now,
    settings: settings,
    days: days,
    reminders: [
      for (final r in reminders)
        // The hour of a task counts while the task is open on that day.
        if (!r.date.isBefore(today) &&
            (r.taskId == null || taskTimes.containsKey(r.taskId)))
          ReminderInput(
            id: r.id,
            date: r.date,
            title: r.title,
            timeMin: r.timeMin,
            taskId: r.taskId,
          ),
    ],
    deadlines: [
      for (final t in ref.watch(activeTasksProvider))
        if (t.isOpen && t.deadline != null && !t.deadline!.isBefore(today))
          DeadlineInput(
            id: 't-${t.id}',
            title: t.title,
            date: t.deadline!,
            target: '/task/${t.id}',
          ),
      for (final p in projects)
        if (p.status == ProjectStatus.active &&
            p.deadline != null &&
            !p.deadline!.isBefore(today))
          DeadlineInput(
            id: 'p-${p.id}',
            title: p.name,
            date: p.deadline!,
            target: '/projects/${p.id}',
          ),
    ],
    routines: routineStarts,
  );
}

/// What will no longer fit at minute [at] of the day of [r], if nothing is
/// done until then; the notification is written ahead of its time.
int _overAt(BudgetResult r, int at) {
  final wait = at > r.nowMinute ? at - r.nowMinute : 0;
  final left = r.dayEndMinute - r.nowMinute - wait;
  final time = left < r.remainingTime ? left : r.remainingTime;
  final over = r.remainingWork - (time < 0 ? 0 : time);
  return over < 0 ? 0 : over;
}

/// "Kalan 1 sa 40 dk · 18:40'ta biter. Bugüne 20 dk fazla."
String _summaryText(AppLocalizations l10n, PlannedNotification n) {
  final work = n.minutesWork ?? 0;
  if (work == 0) return l10n.notifSummaryDone;
  final line = l10n.budgetLine(
    formatMinutes(Minutes(work)),
    l10n.atTime(n.at.hour * 60 + n.at.minute + work, clock12: false),
  );
  final over = n.minutesOver ?? 0;
  return over == 0
      ? line
      : '$line. ${l10n.budgetExcess(formatMinutes(Minutes(over)))}';
}

/// The text of a planned notification (Turkish, like the app).
ScheduledNotification notificationText(
  AppLocalizations l10n,
  PlannedNotification n,
) {
  final (title, text) = switch (n.kind) {
    NotifKind.planEvening => (
      l10n.notifPlanEveningTitle,
      l10n.notifPlanEveningText,
    ),
    NotifKind.planMorning => (
      l10n.notifPlanMorningTitle,
      l10n.notifPlanMorningText,
    ),
    NotifKind.summary => (l10n.notifSummaryTitle, _summaryText(l10n, n)),
    NotifKind.weekly => (l10n.notifWeeklyTitle, l10n.notifWeeklyText),
    NotifKind.reminder => (n.title ?? '', l10n.notifReminderText),
    NotifKind.deadline => (n.title ?? '', l10n.notifDeadlineText),
    NotifKind.routine => (n.title ?? '', l10n.notifRoutineText),
    NotifKind.nudge => (l10n.notifNudgeTitle, l10n.notifNudgeText),
  };
  return ScheduledNotification(
    id: n.id,
    atMs: n.at.toUtc().millisecondsSinceEpoch,
    channel: n.channel.name,
    title: title,
    text: text,
    target: n.target ?? '/today',
  );
}

/// The sync that applies [plannedNotificationsProvider] to the system.
@Riverpod(keepAlive: true)
PlanSync planSync(Ref ref) => PlanSync(
  port: ref.watch(planNotificationPortProvider),
  store: _MetaBaseline(AppMetaStore(ref.watch(appDatabaseProvider))),
  build: (n) => notificationText(lookupAppLocalizations(appLocale), n),
  logger: ref.watch(appLoggerProvider),
);
