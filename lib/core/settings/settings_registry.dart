import 'package:task_flow/core/settings/setting_def.dart';
import 'package:task_flow/core/settings/setting_scope.dart';

/// Theme ids (DNT-6). Kept as strings so a stored value survives renames of
/// the Dart-side enum; `lib/core/theme` maps them to token sets.
const themeIds = ['sade', 'belge', 'gece', 'akis', 'pastel'];

/// Brightness choice: follow the system or force light/dark.
const themeModes = ['system', 'light', 'dark'];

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

  /// Every setting, in display order within its group.
  static final List<SettingDef<Object>> all = List.unmodifiable([
    theme,
    themeMode,
    textScale,
    accent,
    highContrast,
    dayStart,
    defaultDuration,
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
