// Value object with final fields; `@immutable` would need package:meta.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';

/// The channels the plan uses (ENGINES §15). Timer channels are handled by
/// the timer itself.
enum NotifChannel { planning, dailySummary, reminders, weekly, nudge }

/// What a planned notification says; the app turns it into text.
enum NotifKind {
  planEvening,
  planMorning,
  summary,
  weekly,
  reminder,
  deadline,
  routine,
  nudge,
}

/// One notification to set up.
final class PlannedNotification {
  const new({
    required this.id,
    required this.at,
    required this.channel,
    required this.kind,
    this.title,
    this.minutesOver,
    this.minutesWork,
    this.target,
  });

  /// Reads what [toJson] wrote; throws [FormatException] on unknown names.
  factory fromJson(Map<String, Object?> json) => PlannedNotification(
    id: json['id']! as String,
    at: DateTime.parse(json['at']! as String),
    channel: NotifChannel.values.byName(json['channel']! as String),
    kind: NotifKind.values.byName(json['kind']! as String),
    title: json['title'] as String?,
    minutesOver: json['over'] as int?,
    minutesWork: json['work'] as int?,
    target: json['target'] as String?,
  );

  /// Stable id: the same fact always yields the same id.
  final String id;

  /// Local wall-clock time.
  final DateTime at;
  final NotifChannel channel;
  final NotifKind kind;

  /// The reminder / deadline / routine name.
  final String? title;

  /// Summary: free time and work left, in minutes.
  final int? minutesOver;
  final int? minutesWork;

  /// A deep-link path the tap opens (`/plan`, `/task/<id>`…).
  final String? target;

  Map<String, Object?> toJson() => {
    'id': id,
    'at': at.toIso8601String(),
    'channel': channel.name,
    'kind': kind.name,
    'title': title,
    'over': minutesOver,
    'work': minutesWork,
    'target': target,
  };

  @override
  bool operator ==(Object other) =>
      other is PlannedNotification &&
      other.id == id &&
      other.at == at &&
      other.channel == channel &&
      other.kind == kind &&
      other.title == title &&
      other.minutesOver == minutesOver &&
      other.minutesWork == minutesWork &&
      other.target == target;

  @override
  int get hashCode => Object.hash(
    id,
    at,
    channel,
    kind,
    title,
    minutesOver,
    minutesWork,
    target,
  );
}

/// The notification settings the plan depends on (minutes after midnight).
final class NotificationSettings {
  const new({
    this.evening = true,
    this.eveningMin = 21 * 60,
    this.morning = true,
    this.morningMin = 8 * 60,
    this.summary = true,
    this.summaryMin = 17 * 60,
    this.weekly = true,
    this.weeklyMin = 20 * 60,
    this.reminders = true,
    this.deadlineDays = 1,
    this.deadlineMin = 9 * 60,
    this.quiet = true,
    this.quietStartMin = 23 * 60,
    this.quietEndMin = 7 * 60,
    this.quietSkip = false,
    this.nudge = false,
    this.nudgeHours = 2,
  });

  final bool evening;
  final int eveningMin;
  final bool morning;
  final int morningMin;
  final bool summary;
  final int summaryMin;
  final bool weekly;
  final int weeklyMin;
  final bool reminders;

  /// Days before a deadline to remind; 0 = off.
  final int deadlineDays;
  final int deadlineMin;
  final bool quiet;
  final int quietStartMin;
  final int quietEndMin;

  /// Quiet-hour notifications are dropped instead of moved.
  final bool quietSkip;

  /// The idle nudge (off by default) and the hours of idleness it waits.
  final bool nudge;
  final int nudgeHours;
}

/// A reminder set by hand.
final class ReminderInput {
  const new({
    required this.id,
    required this.date,
    required this.title,
    this.timeMin,
    this.taskId,
  });

  final String id;
  final LogicalDate date;
  final String title;
  final int? timeMin;
  final String? taskId;
}

/// A task or project deadline to remind about.
final class DeadlineInput {
  const new({
    required this.id,
    required this.title,
    required this.date,
    required this.target,
  });

  final String id;
  final String title;
  final LogicalDate date;
  final String target;
}

/// A routine that starts at [timeMin] on [date] and asked for a reminder.
final class RoutineStartInput {
  const new({
    required this.id,
    required this.title,
    required this.date,
    required this.timeMin,
  });

  final String id;
  final String title;
  final LogicalDate date;
  final int timeMin;
}

/// What the plan needs to know about one day.
final class PlanDay {
  const new({
    required this.date,
    this.locked = false,
    this.planned = false,
    this.minutesOver = 0,
    this.minutesWork = 0,
  });

  final LogicalDate date;

  /// Fully locked: no planning or summary notification.
  final bool locked;

  /// The planning screen was confirmed for this day.
  final bool planned;

  /// Minutes of work at the time of the summary that no longer fit.
  final int minutesOver;

  /// Minutes of work left.
  final int minutesWork;
}

/// A time on a calendar day (quiet hours are plain clock time).
DateTime _onCalendarDay(LogicalDate day, int minutes) =>
    DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);

/// Moves [at] out of quiet hours (or drops it: `null`). Quiet hours may
/// wrap midnight (23:00–07:00).
DateTime? applyQuietHours(DateTime at, NotificationSettings s) {
  if (!s.quiet) return at;
  final minute = at.hour * 60 + at.minute;
  final wraps = s.quietStartMin > s.quietEndMin;
  final inside = wraps
      ? minute >= s.quietStartMin || minute < s.quietEndMin
      : minute >= s.quietStartMin && minute < s.quietEndMin;
  if (!inside) return at;
  if (s.quietSkip) return null;
  final day = LogicalDate(at.year, at.month, at.day);
  // After the start but before midnight, the end is tomorrow morning.
  final endDay = wraps && minute >= s.quietStartMin ? day.addDays(1) : day;
  return _onCalendarDay(endDay, s.quietEndMin);
}

/// The notifications to have set up from [now] on (ENGINES §15).
///
/// [days] are the logical days of the look-ahead window with their facts;
/// days outside it are not planned. A time before [dayStartMinutes] belongs
/// to the night after its day (ENGINES §1). Every result is in the future,
/// outside quiet hours, sorted by time then id.
List<PlannedNotification> planNotifications({
  required DateTime now,
  required NotificationSettings settings,
  required List<PlanDay> days,
  List<ReminderInput> reminders = const [],
  List<DeadlineInput> deadlines = const [],
  List<RoutineStartInput> routines = const [],
  DateTime? lastActivity,
  bool hasOpenWork = false,
  int dayStartMinutes = defaultDayStartMinutes,
}) {
  DateTime at(LogicalDate day, int minutes) =>
      timeOnLogicalDay(day, minutes, dayStartMinutes: dayStartMinutes);
  final byDate = {for (final d in days) d.date: d};
  final out = <PlannedNotification>[];

  void add(PlannedNotification n) {
    final shifted = applyQuietHours(n.at, settings);
    if (shifted == null || !shifted.isAfter(now)) return;
    out.add(
      shifted == n.at
          ? n
          : PlannedNotification(
              id: n.id,
              at: shifted,
              channel: n.channel,
              kind: n.kind,
              title: n.title,
              minutesOver: n.minutesOver,
              minutesWork: n.minutesWork,
              target: n.target,
            ),
    );
  }

  for (final day in days) {
    final iso = day.date.toIso();
    final tomorrow = byDate[day.date.addDays(1)];
    // "Plan tomorrow" the evening before, unless tomorrow is locked or
    // already planned. Without facts about tomorrow it is assumed open.
    if (settings.evening &&
        !(tomorrow?.locked ?? false) &&
        !(tomorrow?.planned ?? false)) {
      add(
        PlannedNotification(
          id: 'plan-evening:$iso',
          at: at(day.date, settings.eveningMin),
          channel: NotifChannel.planning,
          kind: NotifKind.planEvening,
          target: '/plan',
        ),
      );
    }
    if (settings.morning && !day.locked && !day.planned) {
      add(
        PlannedNotification(
          id: 'plan-morning:$iso',
          at: at(day.date, settings.morningMin),
          channel: NotifChannel.planning,
          kind: NotifKind.planMorning,
          target: '/plan',
        ),
      );
    }
    if (settings.summary && !day.locked) {
      add(
        PlannedNotification(
          id: 'summary:$iso',
          at: at(day.date, settings.summaryMin),
          channel: NotifChannel.dailySummary,
          kind: NotifKind.summary,
          minutesOver: day.minutesOver,
          minutesWork: day.minutesWork,
          target: '/today',
        ),
      );
    }
    if (settings.weekly && day.date.weekday == DateTime.sunday) {
      add(
        PlannedNotification(
          id: 'weekly:$iso',
          at: at(day.date, settings.weeklyMin),
          channel: NotifChannel.weekly,
          kind: NotifKind.weekly,
          target: '/weekly',
        ),
      );
    }
  }

  if (settings.reminders) {
    for (final r in reminders) {
      add(
        PlannedNotification(
          id: 'reminder:${r.id}',
          at: at(r.date, r.timeMin ?? settings.deadlineMin),
          channel: NotifChannel.reminders,
          kind: NotifKind.reminder,
          title: r.title,
          target: r.taskId == null ? '/calendar' : '/task/${r.taskId}',
        ),
      );
    }
    if (settings.deadlineDays > 0) {
      for (final d in deadlines) {
        add(
          PlannedNotification(
            id: 'deadline:${d.id}',
            at: at(
              d.date.addDays(-settings.deadlineDays),
              settings.deadlineMin,
            ),
            channel: NotifChannel.reminders,
            kind: NotifKind.deadline,
            title: d.title,
            target: d.target,
          ),
        );
      }
    }
    for (final r in routines) {
      add(
        PlannedNotification(
          id: 'routine:${r.id}:${r.date.toIso()}',
          at: at(r.date, r.timeMin),
          channel: NotifChannel.reminders,
          kind: NotifKind.routine,
          title: r.title,
          target: '/today',
        ),
      );
    }
  }

  // The idle nudge (ROADMAP 3.2.1): once, [nudgeHours] after the last
  // activity, only on an open day with work left. Quiet hours apply.
  final todayFacts = days.isEmpty ? null : days.first;
  if (settings.nudge &&
      hasOpenWork &&
      todayFacts != null &&
      !todayFacts.locked) {
    // Quiet hours are wall-clock time; a stored activity instant is UTC.
    final base = (lastActivity ?? now).toLocal();
    add(
      PlannedNotification(
        id: 'nudge',
        at: base.add(Duration(hours: settings.nudgeHours)),
        channel: NotifChannel.nudge,
        kind: NotifKind.nudge,
        target: '/suggest',
      ),
    );
  }

  out.sort((a, b) {
    final byTime = a.at.compareTo(b.at);
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  });
  return out;
}

/// What to change to get from the [current] schedule to the [wanted] one:
/// the ids to cancel and the notifications to (re)schedule — only the
/// difference (ROADMAP 2.6.2).
({List<String> cancel, List<PlannedNotification> schedule}) diffNotifications(
  Iterable<PlannedNotification> current,
  Iterable<PlannedNotification> wanted,
) {
  final have = {for (final n in current) n.id: n};
  final want = {for (final n in wanted) n.id: n};
  return (
    cancel: [
      for (final id in have.keys)
        if (!want.containsKey(id)) id,
    ],
    schedule: [
      for (final n in wanted)
        if (have[n.id] != n) n,
    ],
  );
}
