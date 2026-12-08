import 'package:flutter/widgets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// How dates and times are written, from the settings: which day a week
/// starts on and whether the clock has 12 or 24 hours. The app puts it above
/// the navigator; without it the defaults hold (Monday, 24 hours).
///
/// The week start only changes how weeks are drawn. What a week *counts*
/// (`times_per_week`, streaks, the weekly review) stays Monday to Sunday
/// (ENGINES §2, §6; DECISIONS C27).
class DisplayPrefs extends InheritedWidget {
  const new({
    required super.child,
    this.firstWeekday = DateTime.monday,
    this.clock12 = false,
    super.key,
  });

  /// ISO weekday the week starts on (1 = Monday, 7 = Sunday).
  final int firstWeekday;

  final bool clock12;

  static DisplayPrefs? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DisplayPrefs>();

  @override
  bool updateShouldNotify(DisplayPrefs oldWidget) =>
      oldWidget.firstWeekday != firstWeekday || oldWidget.clock12 != clock12;
}

extension DisplayPrefsContext on BuildContext {
  /// ISO weekday the week starts on.
  int get firstWeekday =>
      DisplayPrefs._of(this)?.firstWeekday ?? DateTime.monday;

  bool get clock12 => DisplayPrefs._of(this)?.clock12 ?? false;

  /// The ISO weekdays in the order they are drawn.
  List<int> get weekdayOrder => [
    for (var i = 0; i < 7; i++) (firstWeekday - 1 + i) % 7 + 1,
  ];
}

/// A time of day given in minutes after midnight: `19:40`, or `ÖS 7:40` with
/// the 12-hour clock.
String timeOfDayText(
  AppLocalizations l10n,
  int minutesAfterMidnight, {
  required bool clock12,
}) {
  final hour = (minutesAfterMidnight ~/ 60) % 24;
  final minute = (minutesAfterMidnight % 60).toString().padLeft(2, '0');
  if (!clock12) return '${hour.toString().padLeft(2, '0')}:$minute';
  final short = '${hour % 12 == 0 ? 12 : hour % 12}:$minute';
  return hour < 12 ? l10n.timeAm(short) : l10n.timePm(short);
}
