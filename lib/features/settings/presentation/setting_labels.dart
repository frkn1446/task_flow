import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Resolves the ARB keys of the settings registry to localized text.
///
/// `AppLocalizations` has no lookup by key, so every key used by a registry
/// entry is listed in [_strings]; a test makes sure none is missing.
class SettingLabels {
  const new(this.l10n, {this.clock12 = false});

  final AppLocalizations l10n;

  /// How times of day are written.
  final bool clock12;

  /// Every ARB key the registry may ask for.
  static Map<String, String Function(AppLocalizations)> get _strings => {
    'settingsGroupAppearance': (l) => l.settingsGroupAppearance,
    'settingsGroupToday': (l) => l.settingsGroupToday,
    'settingsGroupTasks': (l) => l.settingsGroupTasks,
    'settingsGroupTimeAndBudget': (l) => l.settingsGroupTimeAndBudget,
    'settingsGroupTimer': (l) => l.settingsGroupTimer,
    'settingsGroupNotifications': (l) => l.settingsGroupNotifications,
    'settingsGroupRoutines': (l) => l.settingsGroupRoutines,
    'settingsGroupGamification': (l) => l.settingsGroupGamification,
    'settingsGroupDevice': (l) => l.settingsGroupDevice,
    'settingsGroupData': (l) => l.settingsGroupData,
    'settingsGroupDesktop': (l) => l.settingsGroupDesktop,
    'settingAppearanceThemeTitle': (l) => l.settingAppearanceThemeTitle,
    'settingAppearanceThemeDescription': (l) =>
        l.settingAppearanceThemeDescription,
    'settingAppearanceThemeOptionSade': (l) =>
        l.settingAppearanceThemeOptionSade,
    'settingAppearanceThemeOptionBelge': (l) =>
        l.settingAppearanceThemeOptionBelge,
    'settingAppearanceThemeOptionGece': (l) =>
        l.settingAppearanceThemeOptionGece,
    'settingAppearanceThemeOptionAkis': (l) =>
        l.settingAppearanceThemeOptionAkis,
    'settingAppearanceThemeOptionPastel': (l) =>
        l.settingAppearanceThemeOptionPastel,
    'settingAppearanceModeTitle': (l) => l.settingAppearanceModeTitle,
    'settingAppearanceModeDescription': (l) =>
        l.settingAppearanceModeDescription,
    'settingAppearanceModeOptionSystem': (l) =>
        l.settingAppearanceModeOptionSystem,
    'settingAppearanceModeOptionLight': (l) =>
        l.settingAppearanceModeOptionLight,
    'settingAppearanceModeOptionDark': (l) => l.settingAppearanceModeOptionDark,
    'settingAppearanceDensityTitle': (l) => l.settingAppearanceDensityTitle,
    'settingAppearanceDensityDescription': (l) =>
        l.settingAppearanceDensityDescription,
    'settingAppearanceDensityOptionComfortable': (l) =>
        l.settingAppearanceDensityOptionComfortable,
    'settingAppearanceDensityOptionCompact': (l) =>
        l.settingAppearanceDensityOptionCompact,
    'settingAppearanceCornersTitle': (l) => l.settingAppearanceCornersTitle,
    'settingAppearanceCornersDescription': (l) =>
        l.settingAppearanceCornersDescription,
    'settingAppearanceCornersOptionTheme': (l) =>
        l.settingAppearanceCornersOptionTheme,
    'settingAppearanceCornersOptionSharp': (l) =>
        l.settingAppearanceCornersOptionSharp,
    'settingAppearanceCornersOptionRound': (l) =>
        l.settingAppearanceCornersOptionRound,
    'settingAppearanceListStyleTitle': (l) => l.settingAppearanceListStyleTitle,
    'settingAppearanceListStyleDescription': (l) =>
        l.settingAppearanceListStyleDescription,
    'settingAppearanceListStyleOptionTheme': (l) =>
        l.settingAppearanceListStyleOptionTheme,
    'settingAppearanceListStyleOptionLines': (l) =>
        l.settingAppearanceListStyleOptionLines,
    'settingAppearanceListStyleOptionCards': (l) =>
        l.settingAppearanceListStyleOptionCards,
    'settingTimeWeekStartTitle': (l) => l.settingTimeWeekStartTitle,
    'settingTimeWeekStartDescription': (l) => l.settingTimeWeekStartDescription,
    'settingTimeWeekStartOptionMonday': (l) =>
        l.settingTimeWeekStartOptionMonday,
    'settingTimeWeekStartOptionSunday': (l) =>
        l.settingTimeWeekStartOptionSunday,
    'settingTimeClockTitle': (l) => l.settingTimeClockTitle,
    'settingTimeClockDescription': (l) => l.settingTimeClockDescription,
    'settingTimeClockOptionH24': (l) => l.settingTimeClockOptionH24,
    'settingTimeClockOptionH12': (l) => l.settingTimeClockOptionH12,
    'settingTimeDayStartTitle': (l) => l.settingTimeDayStartTitle,
    'settingTimeDayStartDescription': (l) => l.settingTimeDayStartDescription,
    'settingAppearanceTextScaleTitle': (l) => l.settingAppearanceTextScaleTitle,
    'settingAppearanceTextScaleDescription': (l) =>
        l.settingAppearanceTextScaleDescription,
    'settingAppearanceAccentTitle': (l) => l.settingAppearanceAccentTitle,
    'settingAppearanceAccentDescription': (l) =>
        l.settingAppearanceAccentDescription,
    'settingAppearanceHighContrastTitle': (l) =>
        l.settingAppearanceHighContrastTitle,
    'settingAppearanceHighContrastDescription': (l) =>
        l.settingAppearanceHighContrastDescription,
    'settingTasksDefaultDurationTitle': (l) =>
        l.settingTasksDefaultDurationTitle,
    'settingTasksDefaultDurationDescription': (l) =>
        l.settingTasksDefaultDurationDescription,
    'settingTodayUpcomingModeTitle': (l) => l.settingTodayUpcomingModeTitle,
    'settingTodayUpcomingModeDescription': (l) =>
        l.settingTodayUpcomingModeDescription,
    'settingTodayUpcomingModeOptionFaded': (l) =>
        l.settingTodayUpcomingModeOptionFaded,
    'settingTodayUpcomingModeOptionCompact': (l) =>
        l.settingTodayUpcomingModeOptionCompact,
    'settingTodayUpcomingModeOptionAll': (l) =>
        l.settingTodayUpcomingModeOptionAll,
    'settingTodayDimmedCountTitle': (l) => l.settingTodayDimmedCountTitle,
    'settingTodayDimmedCountDescription': (l) =>
        l.settingTodayDimmedCountDescription,
    'settingTodayIfTimeCountTitle': (l) => l.settingTodayIfTimeCountTitle,
    'settingTodayIfTimeCountDescription': (l) =>
        l.settingTodayIfTimeCountDescription,
    'settingTodayIfTimeShowTitle': (l) => l.settingTodayIfTimeShowTitle,
    'settingTodayIfTimeShowDescription': (l) =>
        l.settingTodayIfTimeShowDescription,
    'settingTodayIfTimeShowOptionAlways': (l) =>
        l.settingTodayIfTimeShowOptionAlways,
    'settingTodayIfTimeShowOptionAfterPlan': (l) =>
        l.settingTodayIfTimeShowOptionAfterPlan,
    'settingTodayFreeFirstTitle': (l) => l.settingTodayFreeFirstTitle,
    'settingTodayFreeFirstDescription': (l) =>
        l.settingTodayFreeFirstDescription,
    'settingTodayRowTapTitle': (l) => l.settingTodayRowTapTitle,
    'settingTodayRowTapDescription': (l) => l.settingTodayRowTapDescription,
    'settingTodayRowTapOptionDetail': (l) => l.settingTodayRowTapOptionDetail,
    'settingTodayRowTapOptionStart': (l) => l.settingTodayRowTapOptionStart,
    'settingTodaySwipeRightTitle': (l) => l.settingTodaySwipeRightTitle,
    'settingTodaySwipeRightDescription': (l) =>
        l.settingTodaySwipeRightDescription,
    'settingTodaySwipeRightOptionComplete': (l) =>
        l.settingTodaySwipeRightOptionComplete,
    'settingTodaySwipeRightOptionPostpone': (l) =>
        l.settingTodaySwipeRightOptionPostpone,
    'settingTodaySwipeRightOptionNone': (l) =>
        l.settingTodaySwipeRightOptionNone,
    'settingTodaySwipeLeftTitle': (l) => l.settingTodaySwipeLeftTitle,
    'settingTodaySwipeLeftDescription': (l) =>
        l.settingTodaySwipeLeftDescription,
    'settingTodaySwipeLeftOptionComplete': (l) =>
        l.settingTodaySwipeLeftOptionComplete,
    'settingTodaySwipeLeftOptionPostpone': (l) =>
        l.settingTodaySwipeLeftOptionPostpone,
    'settingTodaySwipeLeftOptionNone': (l) => l.settingTodaySwipeLeftOptionNone,
    'settingAppearanceHapticsTitle': (l) => l.settingAppearanceHapticsTitle,
    'settingAppearanceHapticsDescription': (l) =>
        l.settingAppearanceHapticsDescription,
    'settingTasksShrinkPhotosTitle': (l) => l.settingTasksShrinkPhotosTitle,
    'settingTasksShrinkPhotosDescription': (l) =>
        l.settingTasksShrinkPhotosDescription,
    'settingTasksPrioritySystemTitle': (l) => l.settingTasksPrioritySystemTitle,
    'settingTasksPrioritySystemDescription': (l) =>
        l.settingTasksPrioritySystemDescription,
    'settingTasksPrioritySystemOptionThree': (l) =>
        l.settingTasksPrioritySystemOptionThree,
    'settingTasksPrioritySystemOptionFour': (l) =>
        l.settingTasksPrioritySystemOptionFour,
    'settingTasksPrioritySystemOptionEisenhower': (l) =>
        l.settingTasksPrioritySystemOptionEisenhower,
    'settingTasksTrashDaysTitle': (l) => l.settingTasksTrashDaysTitle,
    'settingTasksTrashDaysDescription': (l) =>
        l.settingTasksTrashDaysDescription,
    'settingRoutinesAllowedMissesTitle': (l) =>
        l.settingRoutinesAllowedMissesTitle,
    'settingRoutinesAllowedMissesDescription': (l) =>
        l.settingRoutinesAllowedMissesDescription,
    'settingRoutinesDefaultAdvanceTitle': (l) =>
        l.settingRoutinesDefaultAdvanceTitle,
    'settingRoutinesDefaultAdvanceDescription': (l) =>
        l.settingRoutinesDefaultAdvanceDescription,
    'settingRoutinesDefaultAdvanceOptionManual': (l) =>
        l.settingRoutinesDefaultAdvanceOptionManual,
    'settingRoutinesDefaultAdvanceOptionAuto': (l) =>
        l.settingRoutinesDefaultAdvanceOptionAuto,
    'settingTimerChimeTitle': (l) => l.settingTimerChimeTitle,
    'settingTimerChimeDescription': (l) => l.settingTimerChimeDescription,
    'settingTimerChimeIntervalTitle': (l) => l.settingTimerChimeIntervalTitle,
    'settingTimerChimeIntervalDescription': (l) =>
        l.settingTimerChimeIntervalDescription,
    'settingTimerAlertSoundTitle': (l) => l.settingTimerAlertSoundTitle,
    'settingTimerAlertSoundDescription': (l) =>
        l.settingTimerAlertSoundDescription,
    'settingTimerVibrateTitle': (l) => l.settingTimerVibrateTitle,
    'settingTimerVibrateDescription': (l) => l.settingTimerVibrateDescription,
    'settingTimerPomodoroTitle': (l) => l.settingTimerPomodoroTitle,
    'settingTimerPomodoroDescription': (l) => l.settingTimerPomodoroDescription,
    'settingTimerPomodoroWorkTitle': (l) => l.settingTimerPomodoroWorkTitle,
    'settingTimerPomodoroWorkDescription': (l) =>
        l.settingTimerPomodoroWorkDescription,
    'settingTimerPomodoroBreakTitle': (l) => l.settingTimerPomodoroBreakTitle,
    'settingTimerPomodoroBreakDescription': (l) =>
        l.settingTimerPomodoroBreakDescription,
    'settingTimerPomodoroRoundsTitle': (l) => l.settingTimerPomodoroRoundsTitle,
    'settingTimerPomodoroRoundsDescription': (l) =>
        l.settingTimerPomodoroRoundsDescription,
    'settingTimerSuggestNextTitle': (l) => l.settingTimerSuggestNextTitle,
    'settingTimerSuggestNextDescription': (l) =>
        l.settingTimerSuggestNextDescription,
    'settingTimerDndTitle': (l) => l.settingTimerDndTitle,
    'settingTimerDndDescription': (l) => l.settingTimerDndDescription,
    'settingTimerLiveUpdateTitle': (l) => l.settingTimerLiveUpdateTitle,
    'settingTimerLiveUpdateDescription': (l) =>
        l.settingTimerLiveUpdateDescription,
    'settingNotifyEveningTitle': (l) => l.settingNotifyEveningTitle,
    'settingNotifyEveningDescription': (l) => l.settingNotifyEveningDescription,
    'settingNotifyEveningTimeTitle': (l) => l.settingNotifyEveningTimeTitle,
    'settingNotifyEveningTimeDescription': (l) =>
        l.settingNotifyEveningTimeDescription,
    'settingNotifyMorningTitle': (l) => l.settingNotifyMorningTitle,
    'settingNotifyMorningDescription': (l) => l.settingNotifyMorningDescription,
    'settingNotifyMorningTimeTitle': (l) => l.settingNotifyMorningTimeTitle,
    'settingNotifyMorningTimeDescription': (l) =>
        l.settingNotifyMorningTimeDescription,
    'settingNotifySummaryTitle': (l) => l.settingNotifySummaryTitle,
    'settingNotifySummaryDescription': (l) => l.settingNotifySummaryDescription,
    'settingNotifySummaryTimeTitle': (l) => l.settingNotifySummaryTimeTitle,
    'settingNotifySummaryTimeDescription': (l) =>
        l.settingNotifySummaryTimeDescription,
    'settingNotifyWeeklyTitle': (l) => l.settingNotifyWeeklyTitle,
    'settingNotifyWeeklyDescription': (l) => l.settingNotifyWeeklyDescription,
    'settingNotifyWeeklyTimeTitle': (l) => l.settingNotifyWeeklyTimeTitle,
    'settingNotifyWeeklyTimeDescription': (l) =>
        l.settingNotifyWeeklyTimeDescription,
    'settingNotifyRemindersTitle': (l) => l.settingNotifyRemindersTitle,
    'settingNotifyRemindersDescription': (l) =>
        l.settingNotifyRemindersDescription,
    'settingNotifyDeadlineDaysTitle': (l) => l.settingNotifyDeadlineDaysTitle,
    'settingNotifyDeadlineDaysDescription': (l) =>
        l.settingNotifyDeadlineDaysDescription,
    'settingNotifyDeadlineTimeTitle': (l) => l.settingNotifyDeadlineTimeTitle,
    'settingNotifyDeadlineTimeDescription': (l) =>
        l.settingNotifyDeadlineTimeDescription,
    'settingNotifyQuietTitle': (l) => l.settingNotifyQuietTitle,
    'settingNotifyQuietDescription': (l) => l.settingNotifyQuietDescription,
    'settingNotifyQuietStartTitle': (l) => l.settingNotifyQuietStartTitle,
    'settingNotifyQuietStartDescription': (l) =>
        l.settingNotifyQuietStartDescription,
    'settingNotifyQuietEndTitle': (l) => l.settingNotifyQuietEndTitle,
    'settingNotifyQuietEndDescription': (l) =>
        l.settingNotifyQuietEndDescription,
    'settingNotifyQuietModeTitle': (l) => l.settingNotifyQuietModeTitle,
    'settingNotifyQuietModeDescription': (l) =>
        l.settingNotifyQuietModeDescription,
    'settingNotifyQuietModeOptionShift': (l) =>
        l.settingNotifyQuietModeOptionShift,
    'settingNotifyQuietModeOptionSkip': (l) =>
        l.settingNotifyQuietModeOptionSkip,
    'settingNotifyNudgeTitle': (l) => l.settingNotifyNudgeTitle,
    'settingNotifyNudgeDescription': (l) => l.settingNotifyNudgeDescription,
    'settingNotifyNudgeHoursTitle': (l) => l.settingNotifyNudgeHoursTitle,
    'settingNotifyNudgeHoursDescription': (l) =>
        l.settingNotifyNudgeHoursDescription,
    'settingGamificationLevelTitle': (l) => l.settingGamificationLevelTitle,
    'settingGamificationLevelDescription': (l) =>
        l.settingGamificationLevelDescription,
    'settingGamificationLevelOptionOff': (l) =>
        l.settingGamificationLevelOptionOff,
    'settingGamificationLevelOptionLight': (l) =>
        l.settingGamificationLevelOptionLight,
    'settingGamificationLevelOptionMedium': (l) =>
        l.settingGamificationLevelOptionMedium,
    'settingGamificationLevelOptionHeavy': (l) =>
        l.settingGamificationLevelOptionHeavy,
    'settingGamificationConfettiTitle': (l) =>
        l.settingGamificationConfettiTitle,
    'settingGamificationConfettiDescription': (l) =>
        l.settingGamificationConfettiDescription,
    'settingAppearanceAmoledTitle': (l) => l.settingAppearanceAmoledTitle,
    'settingAppearanceAmoledDescription': (l) =>
        l.settingAppearanceAmoledDescription,
    'settingBudgetAvailMonTitle': (l) => l.settingBudgetAvailMonTitle,
    'settingBudgetAvailMonDescription': (l) =>
        l.settingBudgetAvailMonDescription,
    'settingBudgetAvailTueTitle': (l) => l.settingBudgetAvailTueTitle,
    'settingBudgetAvailTueDescription': (l) =>
        l.settingBudgetAvailTueDescription,
    'settingBudgetAvailWedTitle': (l) => l.settingBudgetAvailWedTitle,
    'settingBudgetAvailWedDescription': (l) =>
        l.settingBudgetAvailWedDescription,
    'settingBudgetAvailThuTitle': (l) => l.settingBudgetAvailThuTitle,
    'settingBudgetAvailThuDescription': (l) =>
        l.settingBudgetAvailThuDescription,
    'settingBudgetAvailFriTitle': (l) => l.settingBudgetAvailFriTitle,
    'settingBudgetAvailFriDescription': (l) =>
        l.settingBudgetAvailFriDescription,
    'settingBudgetAvailSatTitle': (l) => l.settingBudgetAvailSatTitle,
    'settingBudgetAvailSatDescription': (l) =>
        l.settingBudgetAvailSatDescription,
    'settingBudgetAvailSunTitle': (l) => l.settingBudgetAvailSunTitle,
    'settingBudgetAvailSunDescription': (l) =>
        l.settingBudgetAvailSunDescription,
    'settingBudgetWakeModeTitle': (l) => l.settingBudgetWakeModeTitle,
    'settingBudgetWakeModeDescription': (l) =>
        l.settingBudgetWakeModeDescription,
    'settingBudgetWakeStartTitle': (l) => l.settingBudgetWakeStartTitle,
    'settingBudgetWakeStartDescription': (l) =>
        l.settingBudgetWakeStartDescription,
    'settingAppearanceFontTitle': (l) => l.settingAppearanceFontTitle,
    'settingAppearanceFontDescription': (l) =>
        l.settingAppearanceFontDescription,
    'settingAppearanceFontOptionTheme': (l) =>
        l.settingAppearanceFontOptionTheme,
    'settingAppearanceFontOptionInter': (l) =>
        l.settingAppearanceFontOptionInter,
    'settingAppearanceFontOptionManrope': (l) =>
        l.settingAppearanceFontOptionManrope,
    'settingAppearanceFontOptionJakarta': (l) =>
        l.settingAppearanceFontOptionJakarta,
    'settingBudgetWakeEndTitle': (l) => l.settingBudgetWakeEndTitle,
    'settingBudgetWakeEndDescription': (l) => l.settingBudgetWakeEndDescription,
  };

  /// ARB keys that can be resolved (used by tests).
  static Iterable<String> get knownKeys => _strings.keys;

  /// Text for [arbKey]; throws [StateError] for an unlisted key.
  String text(String arbKey) {
    final lookup = _strings[arbKey];
    if (lookup == null) {
      throw StateError('No label registered for ARB key $arbKey');
    }
    return lookup(l10n);
  }

  String group(SettingGroup group) => text(group.arbKey);

  String title(SettingDef<Object> def) => text(def.titleArbKey);

  String description(SettingDef<Object> def) => text(def.descriptionArbKey);

  String option(SettingDef<Object> def, String option) =>
      text(def.optionArbKey(option));

  /// The value as shown in the list: `Açık`, `Gece`, `04:00`, `25 dk`.
  String value(SettingDef<Object> def, Object value) => switch (def.type) {
    SettingType.toggle => (value as bool) ? l10n.settingsOn : l10n.settingsOff,
    SettingType.choice => option(def, value as String),
    SettingType.duration => formatMinutes(Minutes(value as int)),
    SettingType.timeOfDay => timeOfDayText(
      l10n,
      value as int,
      clock12: clock12,
    ),
    SettingType.integer => '$value',
    SettingType.percent => '$value %',
    SettingType.swatch => '${(value as int) + 1}',
  };
}
