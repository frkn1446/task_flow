import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/settings/settings.dart';

/// ROADMAP 4.3.1: the registry holds the settings of DESIGN §5, group by
/// group, with the documented defaults. What §5 lists but is not built yet
/// is named in DECISIONS (C32).
void main() {
  final byKey = {for (final d in AppSettings.all) d.key: d};

  test('every group of the table that exists has settings', () {
    for (final group in [
      SettingGroup.appearance,
      SettingGroup.today,
      SettingGroup.tasks,
      SettingGroup.timeAndBudget,
      SettingGroup.timer,
      SettingGroup.notifications,
      SettingGroup.routines,
      SettingGroup.gamification,
    ]) {
      expect(AppSettings.inGroup(group), isNotEmpty, reason: group.name);
    }
  });

  test('keys are unique and every setting has a group and a default', () {
    expect(byKey.length, AppSettings.all.length);
    for (final d in AppSettings.all) {
      expect(d.isValid(d.defaultValue), isTrue, reason: d.key);
    }
  });

  test('defaults of DESIGN §5', () {
    Object? v(String key) => byKey[key]!.defaultValue;
    expect(v('appearance.amoled'), false);
    expect(v('tasks.defaultDuration'), 25);
    expect(v('timer.chime'), true);
    expect(v('timer.chimeInterval'), 10);
    expect(v('timer.pomodoro'), false);
    expect(v('notify.evening'), true);
    expect(v('notify.eveningTime'), 21 * 60);
    expect(v('notify.morningTime'), 8 * 60);
    expect(v('notify.summaryTime'), 17 * 60);
    expect(v('notify.weeklyTime'), 20 * 60);
    expect(v('notify.nudge'), false);
    expect(v('notify.nudgeHours'), 2);
    expect(v('notify.quiet'), true);
    expect(v('notify.quietStart'), 23 * 60);
    expect(v('notify.quietEnd'), 7 * 60);
    expect(v('notify.deadlineDays'), 1);
    expect(v('gamification.level'), 'light');
    expect(v('gamification.confetti'), true);
    expect(v('budget.wakeMode'), false);
    expect(v('today.dimmedCount'), 3);
    expect(v('tasks.trashDays'), 30);
  });
}
