import 'package:task_flow/core/settings/setting_def.dart';
import 'package:task_flow/core/settings/setting_scope.dart';

/// Theme ids (DNT-6). Kept as strings so a stored value survives renames of
/// the Dart-side enum; `lib/core/theme` maps them to token sets.
const themeIds = ['sade', 'belge', 'gece', 'akis', 'pastel'];

/// Brightness choice: follow the system or force light/dark.
const themeModes = ['system', 'light', 'dark'];

/// Font choice (DECISIONS K6): the theme's own or one of the embedded ones.
const fontIds = ['theme', 'inter', 'manrope', 'jakarta'];

/// Row spacing of lists.
const densities = ['comfortable', 'compact'];

/// Corner rounding: the theme's own, nearly square or very round.
const cornerStyles = ['theme', 'sharp', 'round'];

/// How list rows are drawn: the theme's way, divided by lines or as cards.
const listStyles = ['theme', 'lines', 'cards'];

/// The day calendars start a week with.
const weekStarts = ['monday', 'sunday'];

/// 24-hour or 12-hour clock.
const clockFormats = ['h24', 'h12'];

/// How later steps of a sequential project look (DECISIONS D2): faded with
/// "+N", only the active one with "+N", or all faded.
const upcomingModes = ['faded', 'compact', 'all'];

/// What tapping a task row does (DECISIONS D9).
const rowTapActions = ['detail', 'start'];

/// What quiet hours do with a notification inside them.
const quietModes = ['shift', 'skip'];

/// How much of the game is on (DECISIONS L3).
const gamificationLevels = ['off', 'light', 'medium', 'heavy'];

/// What a swipe on a task row does (DECISIONS D8).
const swipeActions = ['complete', 'postpone', 'none'];

/// How priority is shown (ENGINES §9): 3 levels, 4 levels, Eisenhower.
const prioritySystems = ['three', 'four', 'eisenhower'];

/// When the "if time allows" section shows (DNT-14): always at the bottom,
/// or only once the plan is done.
const ifTimeShows = ['always', 'afterPlan'];

/// How a chain routine moves to its next step by default (DECISIONS E6).
const advanceModes = ['manual', 'auto'];

/// The settings registry (DESIGN §5). New settings are added here and
/// appear on the settings screen automatically. Appearance settings are
/// per device (a tablet and a phone may differ); time and task defaults
/// follow the user.
abstract final class AppSettings {
  static final SettingDef<String> theme = SettingDef.choice(
    key: 'appearance.theme',
    group: SettingGroup.appearance,
    scope: SettingScope.device,
    defaultValue: 'sade',
    arbKey: 'settingAppearanceTheme',
    choices: themeIds,
  );

  static final SettingDef<String> themeMode = SettingDef.choice(
    key: 'appearance.mode',
    group: SettingGroup.appearance,
    scope: SettingScope.device,
    defaultValue: 'system',
    arbKey: 'settingAppearanceMode',
    choices: themeModes,
  );

  static final SettingDef<String> font = SettingDef.choice(
    key: 'appearance.font',
    group: SettingGroup.appearance,
    scope: SettingScope.device,
    defaultValue: 'theme',
    arbKey: 'settingAppearanceFont',
    choices: fontIds,
  );

  static final SettingDef<int> textScale = SettingDef.percent(
    key: 'appearance.textScale',
    group: SettingGroup.appearance,
    scope: SettingScope.device,
    defaultValue: 100,
    arbKey: 'settingAppearanceTextScale',
    min: 80,
    max: 150,
  );

  static final SettingDef<int> accent = SettingDef.swatch(
    key: 'appearance.accent',
    group: SettingGroup.appearance,
    scope: SettingScope.device,
    defaultValue: 0,
    arbKey: 'settingAppearanceAccent',
  );

  static final SettingDef<String> density = SettingDef.choice(
    key: 'appearance.density',
    group: SettingGroup.appearance,
    scope: SettingScope.device,
    defaultValue: 'comfortable',
    arbKey: 'settingAppearanceDensity',
    choices: densities,
  );

  static final SettingDef<String> corners = SettingDef.choice(
    key: 'appearance.corners',
    group: SettingGroup.appearance,
    scope: SettingScope.device,
    defaultValue: 'theme',
    arbKey: 'settingAppearanceCorners',
    choices: cornerStyles,
  );

  static final SettingDef<String> listStyle = SettingDef.choice(
    key: 'appearance.listStyle',
    group: SettingGroup.appearance,
    scope: SettingScope.device,
    defaultValue: 'theme',
    arbKey: 'settingAppearanceListStyle',
    choices: listStyles,
  );

  static final SettingDef<String> weekStart = SettingDef.choice(
    key: 'time.weekStart',
    group: SettingGroup.appearance,
    scope: SettingScope.synced,
    defaultValue: 'monday',
    arbKey: 'settingTimeWeekStart',
    choices: weekStarts,
  );

  static final SettingDef<String> clockFormat = SettingDef.choice(
    key: 'time.clock',
    group: SettingGroup.appearance,
    scope: SettingScope.synced,
    defaultValue: 'h24',
    arbKey: 'settingTimeClock',
    choices: clockFormats,
  );

  static final SettingDef<bool> amoled = SettingDef.toggle(
    key: 'appearance.amoled',
    group: SettingGroup.appearance,
    scope: SettingScope.device,
    defaultValue: false,
    arbKey: 'settingAppearanceAmoled',
  );

  static final SettingDef<bool> highContrast = SettingDef.toggle(
    key: 'appearance.highContrast',
    group: SettingGroup.appearance,
    scope: SettingScope.device,
    defaultValue: false,
    arbKey: 'settingAppearanceHighContrast',
  );

  static final SettingDef<int> dayStart = SettingDef.timeOfDay(
    key: 'time.dayStart',
    group: SettingGroup.timeAndBudget,
    scope: SettingScope.synced,
    defaultValue: 240,
    arbKey: 'settingTimeDayStart',
  );

  static final SettingDef<int> defaultDuration = SettingDef.duration(
    key: 'tasks.defaultDuration',
    group: SettingGroup.tasks,
    scope: SettingScope.synced,
    defaultValue: 25,
    arbKey: 'settingTasksDefaultDuration',
    min: 1,
    max: 720,
  );

  static final SettingDef<bool> haptics = SettingDef.toggle(
    key: 'appearance.haptics',
    group: SettingGroup.appearance,
    scope: SettingScope.device,
    defaultValue: true,
    arbKey: 'settingAppearanceHaptics',
  );

  /// How the steps after the active one look (DECISIONS D2).
  static final SettingDef<String> upcomingMode = SettingDef.choice(
    key: 'today.upcomingMode',
    group: SettingGroup.today,
    scope: SettingScope.synced,
    defaultValue: 'faded',
    arbKey: 'settingTodayUpcomingMode',
    choices: upcomingModes,
  );

  static final SettingDef<int> dimmedCount = SettingDef.integer(
    key: 'today.dimmedCount',
    group: SettingGroup.today,
    scope: SettingScope.synced,
    defaultValue: 3,
    arbKey: 'settingTodayDimmedCount',
    min: 1,
    max: 6,
  );

  /// What tapping a task row does (DECISIONS D9).
  static final SettingDef<String> rowTap = SettingDef.choice(
    key: 'today.rowTap',
    group: SettingGroup.today,
    scope: SettingScope.device,
    defaultValue: 'detail',
    arbKey: 'settingTodayRowTap',
    choices: rowTapActions,
  );

  /// What swiping a task right does (DECISIONS D8).
  static final SettingDef<String> swipeRight = SettingDef.choice(
    key: 'today.swipeRight',
    group: SettingGroup.today,
    scope: SettingScope.device,
    defaultValue: 'complete',
    arbKey: 'settingTodaySwipeRight',
    choices: swipeActions,
  );

  /// What swiping a task left does (DECISIONS D8).
  static final SettingDef<String> swipeLeft = SettingDef.choice(
    key: 'today.swipeLeft',
    group: SettingGroup.today,
    scope: SettingScope.device,
    defaultValue: 'postpone',
    arbKey: 'settingTodaySwipeLeft',
    choices: swipeActions,
  );

  /// How many pool items "Vakit kalırsa" shows (DNT-14); 0 hides it.
  static final SettingDef<int> ifTimeCount = SettingDef.integer(
    key: 'today.ifTimeAllowsCount',
    group: SettingGroup.today,
    scope: SettingScope.synced,
    defaultValue: 1,
    arbKey: 'settingTodayIfTimeCount',
    min: 0,
    max: 5,
  );

  /// When "Vakit kalırsa" shows (DNT-14).
  static final SettingDef<String> ifTimeShow = SettingDef.choice(
    key: 'today.ifTimeAllowsShow',
    group: SettingGroup.today,
    scope: SettingScope.synced,
    defaultValue: 'always',
    arbKey: 'settingTodayIfTimeShow',
    choices: ifTimeShows,
  );

  /// Whether a free project also shows its first open task on Today
  /// (ENGINES §3).
  static final SettingDef<bool> freeFirst = SettingDef.toggle(
    key: 'today.showFirstOfFree',
    group: SettingGroup.today,
    scope: SettingScope.synced,
    defaultValue: true,
    arbKey: 'settingTodayFreeFirst',
  );

  static final SettingDef<String> prioritySystem = SettingDef.choice(
    key: 'tasks.prioritySystem',
    group: SettingGroup.tasks,
    scope: SettingScope.synced,
    defaultValue: 'three',
    arbKey: 'settingTasksPrioritySystem',
    choices: prioritySystems,
  );

  /// Whether photos are scaled down when attached (DECISIONS X7).
  static final SettingDef<bool> shrinkPhotos = SettingDef.toggle(
    key: 'tasks.shrinkPhotos',
    group: SettingGroup.tasks,
    scope: SettingScope.device,
    defaultValue: true,
    arbKey: 'settingTasksShrinkPhotos',
  );

  /// Missed days per week that do not break a streak (ENGINES §7).
  static final SettingDef<int> allowedMisses = SettingDef.integer(
    key: 'routines.allowedMisses',
    group: SettingGroup.routines,
    scope: SettingScope.synced,
    defaultValue: 1,
    arbKey: 'settingRoutinesAllowedMisses',
    min: 0,
    max: 3,
  );

  /// The step change a new chain routine starts with (DECISIONS E6).
  static final SettingDef<String> defaultAdvance = SettingDef.choice(
    key: 'routines.defaultAdvance',
    group: SettingGroup.routines,
    scope: SettingScope.synced,
    defaultValue: 'manual',
    arbKey: 'settingRoutinesDefaultAdvance',
    choices: advanceModes,
  );

  static final SettingDef<bool> timerChime = SettingDef.toggle(
    key: 'timer.chime',
    group: SettingGroup.timer,
    scope: SettingScope.synced,
    defaultValue: true,
    arbKey: 'settingTimerChime',
  );

  static final SettingDef<int> timerChimeInterval = SettingDef.integer(
    key: 'timer.chimeInterval',
    group: SettingGroup.timer,
    scope: SettingScope.synced,
    defaultValue: 10,
    arbKey: 'settingTimerChimeInterval',
    min: 1,
    max: 60,
  );

  static final SettingDef<bool> timerAlertSound = SettingDef.toggle(
    key: 'timer.alertSound',
    group: SettingGroup.timer,
    scope: SettingScope.synced,
    defaultValue: true,
    arbKey: 'settingTimerAlertSound',
  );

  static final SettingDef<bool> timerVibrate = SettingDef.toggle(
    key: 'timer.vibrate',
    group: SettingGroup.timer,
    scope: SettingScope.synced,
    defaultValue: true,
    arbKey: 'settingTimerVibrate',
  );

  static final SettingDef<bool> timerPomodoro = SettingDef.toggle(
    key: 'timer.pomodoro',
    group: SettingGroup.timer,
    scope: SettingScope.synced,
    defaultValue: false,
    arbKey: 'settingTimerPomodoro',
  );

  static final SettingDef<int> pomodoroWork = SettingDef.integer(
    key: 'timer.pomodoroWork',
    group: SettingGroup.timer,
    scope: SettingScope.synced,
    defaultValue: 25,
    arbKey: 'settingTimerPomodoroWork',
    min: 5,
    max: 90,
  );

  static final SettingDef<int> pomodoroBreak = SettingDef.integer(
    key: 'timer.pomodoroBreak',
    group: SettingGroup.timer,
    scope: SettingScope.synced,
    defaultValue: 5,
    arbKey: 'settingTimerPomodoroBreak',
    min: 1,
    max: 30,
  );

  static final SettingDef<int> pomodoroRounds = SettingDef.integer(
    key: 'timer.pomodoroRounds',
    group: SettingGroup.timer,
    scope: SettingScope.synced,
    defaultValue: 4,
    arbKey: 'settingTimerPomodoroRounds',
    min: 1,
    max: 8,
  );

  static final SettingDef<bool> timerSuggestNext = SettingDef.toggle(
    key: 'timer.suggestNext',
    group: SettingGroup.timer,
    scope: SettingScope.synced,
    defaultValue: true,
    arbKey: 'settingTimerSuggestNext',
  );

  static final SettingDef<bool> timerDnd = SettingDef.toggle(
    key: 'timer.dnd',
    group: SettingGroup.timer,
    scope: SettingScope.device,
    defaultValue: false,
    arbKey: 'settingTimerDnd',
  );

  static final SettingDef<bool> timerLiveUpdate = SettingDef.toggle(
    key: 'timer.liveUpdate',
    group: SettingGroup.timer,
    scope: SettingScope.device,
    defaultValue: true,
    arbKey: 'settingTimerLiveUpdate',
  );

  /// How long deleted things stay in the trash (DECISIONS C10).
  static final SettingDef<int> trashDays = SettingDef.integer(
    key: 'tasks.trashDays',
    group: SettingGroup.tasks,
    scope: SettingScope.synced,
    defaultValue: 30,
    arbKey: 'settingTasksTrashDays',
    min: 1,
    max: 365,
  );

  static final SettingDef<int> availableMon = SettingDef.duration(
    key: 'budget.availableMon',
    group: SettingGroup.timeAndBudget,
    scope: SettingScope.synced,
    defaultValue: 480,
    arbKey: 'settingBudgetAvailMon',
    min: 0,
    max: 1440,
  );

  static final SettingDef<int> availableTue = SettingDef.duration(
    key: 'budget.availableTue',
    group: SettingGroup.timeAndBudget,
    scope: SettingScope.synced,
    defaultValue: 480,
    arbKey: 'settingBudgetAvailTue',
    min: 0,
    max: 1440,
  );

  static final SettingDef<int> availableWed = SettingDef.duration(
    key: 'budget.availableWed',
    group: SettingGroup.timeAndBudget,
    scope: SettingScope.synced,
    defaultValue: 480,
    arbKey: 'settingBudgetAvailWed',
    min: 0,
    max: 1440,
  );

  static final SettingDef<int> availableThu = SettingDef.duration(
    key: 'budget.availableThu',
    group: SettingGroup.timeAndBudget,
    scope: SettingScope.synced,
    defaultValue: 480,
    arbKey: 'settingBudgetAvailThu',
    min: 0,
    max: 1440,
  );

  static final SettingDef<int> availableFri = SettingDef.duration(
    key: 'budget.availableFri',
    group: SettingGroup.timeAndBudget,
    scope: SettingScope.synced,
    defaultValue: 480,
    arbKey: 'settingBudgetAvailFri',
    min: 0,
    max: 1440,
  );

  static final SettingDef<int> availableSat = SettingDef.duration(
    key: 'budget.availableSat',
    group: SettingGroup.timeAndBudget,
    scope: SettingScope.synced,
    defaultValue: 240,
    arbKey: 'settingBudgetAvailSat',
    min: 0,
    max: 1440,
  );

  static final SettingDef<int> availableSun = SettingDef.duration(
    key: 'budget.availableSun',
    group: SettingGroup.timeAndBudget,
    scope: SettingScope.synced,
    defaultValue: 240,
    arbKey: 'settingBudgetAvailSun',
    min: 0,
    max: 1440,
  );

  static final SettingDef<bool> wakeMode = SettingDef.toggle(
    key: 'budget.wakeMode',
    group: SettingGroup.timeAndBudget,
    scope: SettingScope.synced,
    defaultValue: false,
    arbKey: 'settingBudgetWakeMode',
  );

  static final SettingDef<int> wakeStart = SettingDef.timeOfDay(
    key: 'budget.wakeStart',
    group: SettingGroup.timeAndBudget,
    scope: SettingScope.synced,
    defaultValue: 420,
    arbKey: 'settingBudgetWakeStart',
  );

  static final SettingDef<int> wakeEnd = SettingDef.timeOfDay(
    key: 'budget.wakeEnd',
    group: SettingGroup.timeAndBudget,
    scope: SettingScope.synced,
    defaultValue: 1380,
    arbKey: 'settingBudgetWakeEnd',
  );

  static final SettingDef<bool> notifyEvening = SettingDef.toggle(
    key: 'notify.evening',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: true,
    arbKey: 'settingNotifyEvening',
  );

  static final SettingDef<int> notifyEveningTime = SettingDef.timeOfDay(
    key: 'notify.eveningTime',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: 1260,
    arbKey: 'settingNotifyEveningTime',
  );

  static final SettingDef<bool> notifyMorning = SettingDef.toggle(
    key: 'notify.morning',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: true,
    arbKey: 'settingNotifyMorning',
  );

  static final SettingDef<int> notifyMorningTime = SettingDef.timeOfDay(
    key: 'notify.morningTime',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: 480,
    arbKey: 'settingNotifyMorningTime',
  );

  static final SettingDef<bool> notifySummary = SettingDef.toggle(
    key: 'notify.summary',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: true,
    arbKey: 'settingNotifySummary',
  );

  static final SettingDef<int> notifySummaryTime = SettingDef.timeOfDay(
    key: 'notify.summaryTime',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: 1020,
    arbKey: 'settingNotifySummaryTime',
  );

  static final SettingDef<bool> notifyWeekly = SettingDef.toggle(
    key: 'notify.weekly',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: true,
    arbKey: 'settingNotifyWeekly',
  );

  static final SettingDef<int> notifyWeeklyTime = SettingDef.timeOfDay(
    key: 'notify.weeklyTime',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: 1200,
    arbKey: 'settingNotifyWeeklyTime',
  );

  static final SettingDef<bool> notifyReminders = SettingDef.toggle(
    key: 'notify.reminders',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: true,
    arbKey: 'settingNotifyReminders',
  );

  static final SettingDef<int> notifyDeadlineDays = SettingDef.integer(
    key: 'notify.deadlineDays',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: 1,
    arbKey: 'settingNotifyDeadlineDays',
    min: 0,
    max: 14,
  );

  static final SettingDef<int> notifyDeadlineTime = SettingDef.timeOfDay(
    key: 'notify.deadlineTime',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: 540,
    arbKey: 'settingNotifyDeadlineTime',
  );

  static final SettingDef<bool> notifyQuiet = SettingDef.toggle(
    key: 'notify.quiet',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: true,
    arbKey: 'settingNotifyQuiet',
  );

  static final SettingDef<int> notifyQuietStart = SettingDef.timeOfDay(
    key: 'notify.quietStart',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: 1380,
    arbKey: 'settingNotifyQuietStart',
  );

  static final SettingDef<int> notifyQuietEnd = SettingDef.timeOfDay(
    key: 'notify.quietEnd',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: 420,
    arbKey: 'settingNotifyQuietEnd',
  );

  static final SettingDef<String> notifyQuietMode = SettingDef.choice(
    key: 'notify.quietMode',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: 'shift',
    arbKey: 'settingNotifyQuietMode',
    choices: quietModes,
  );

  static final SettingDef<bool> notifyNudge = SettingDef.toggle(
    key: 'notify.nudge',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: false,
    arbKey: 'settingNotifyNudge',
  );

  static final SettingDef<int> notifyNudgeHours = SettingDef.integer(
    key: 'notify.nudgeHours',
    group: SettingGroup.notifications,
    scope: SettingScope.synced,
    defaultValue: 2,
    arbKey: 'settingNotifyNudgeHours',
    min: 1,
    max: 8,
  );

  static final SettingDef<String> gamificationLevel = SettingDef.choice(
    key: 'gamification.level',
    group: SettingGroup.gamification,
    scope: SettingScope.synced,
    defaultValue: 'light',
    arbKey: 'settingGamificationLevel',
    choices: gamificationLevels,
  );

  static final SettingDef<bool> confetti = SettingDef.toggle(
    key: 'gamification.confetti',
    group: SettingGroup.gamification,
    scope: SettingScope.synced,
    defaultValue: true,
    arbKey: 'settingGamificationConfetti',
  );

  /// The weekday setting of the available time, Monday = 1.
  static SettingDef<int> availableFor(int weekday) => [
    availableMon,
    availableTue,
    availableWed,
    availableThu,
    availableFri,
    availableSat,
    availableSun,
  ][weekday - 1];

  /// Every setting, in display order within its group.
  static final List<SettingDef<Object>> all = List.unmodifiable([
    theme,
    themeMode,
    font,
    textScale,
    accent,
    density,
    corners,
    listStyle,
    weekStart,
    clockFormat,
    highContrast,
    amoled,
    haptics,
    dayStart,
    upcomingMode,
    dimmedCount,
    rowTap,
    swipeRight,
    swipeLeft,
    ifTimeCount,
    ifTimeShow,
    freeFirst,
    defaultDuration,
    prioritySystem,
    shrinkPhotos,
    trashDays,
    availableMon,
    availableTue,
    availableWed,
    availableThu,
    availableFri,
    availableSat,
    availableSun,
    wakeMode,
    wakeStart,
    wakeEnd,
    allowedMisses,
    defaultAdvance,
    timerChime,
    timerChimeInterval,
    timerAlertSound,
    timerVibrate,
    timerPomodoro,
    pomodoroWork,
    pomodoroBreak,
    pomodoroRounds,
    timerSuggestNext,
    timerDnd,
    timerLiveUpdate,
    notifyEvening,
    notifyEveningTime,
    notifyMorning,
    notifyMorningTime,
    notifySummary,
    notifySummaryTime,
    notifyWeekly,
    notifyWeeklyTime,
    notifyReminders,
    notifyDeadlineDays,
    notifyDeadlineTime,
    notifyQuiet,
    notifyQuietStart,
    notifyQuietEnd,
    notifyQuietMode,
    notifyNudge,
    notifyNudgeHours,
    gamificationLevel,
    confetti,
  ]);

  /// The setting stored under [key], or `null` for unknown keys (e.g. left
  /// over from a newer app version).
  static SettingDef<Object>? byKey(String key) {
    for (final def in all) {
      if (def.key == key) return def;
    }
    return null;
  }

  /// Settings of [group], in registry order.
  static List<SettingDef<Object>> inGroup(SettingGroup group) =>
      all.where((def) => def.group == group).toList();
}
