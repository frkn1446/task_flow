import 'package:task_flow/core/settings/setting_scope.dart';

/// How a setting is edited and validated.
enum SettingType {
  toggle,
  integer,
  duration,
  timeOfDay,
  choice,

  /// Whole percent, e.g. text size 100 %.
  percent,

  /// Index of one of a theme's accent colours.
  swatch,
}

/// Groups of the settings screen (DESIGN §5), in display order.
enum SettingGroup {
  appearance('settingsGroupAppearance'),
  today('settingsGroupToday'),
  tasks('settingsGroupTasks'),
  timeAndBudget('settingsGroupTimeAndBudget'),
  timer('settingsGroupTimer'),
  notifications('settingsGroupNotifications'),
  routines('settingsGroupRoutines'),
  gamification('settingsGroupGamification'),
  device('settingsGroupDevice'),
  data('settingsGroupData'),
  desktop('settingsGroupDesktop');

  new(this.arbKey);

  /// ARB key of the group title.
  final String arbKey;
}

/// One entry of the settings registry (DATA_MODEL §7, DESIGN §5): key, type,
/// default, scope, group and ARB key. The database only stores values that
/// differ from [defaultValue].
///
/// ARB keys derive from [arbKey]: `<arbKey>Title`, `<arbKey>Description`
/// and, for choices, `<arbKey>Option<Name>` (name capitalised).
final class SettingDef<T extends Object> {
  const new _({
    required this.key,
    required this.type,
    required this.group,
    required this.scope,
    required this.defaultValue,
    required this.arbKey,
    this.min,
    this.max,
    this.step = 1,
    this.choices = const [],
  });

  /// A boolean switch.
  static SettingDef<bool> toggle({
    required String key,
    required SettingGroup group,
    required SettingScope scope,
    required bool defaultValue,
    required String arbKey,
  }) => SettingDef<bool>._(
    key: key,
    type: SettingType.toggle,
    group: group,
    scope: scope,
    defaultValue: defaultValue,
    arbKey: arbKey,
  );

  /// A whole number in `[min, max]`.
  static SettingDef<int> integer({
    required String key,
    required SettingGroup group,
    required SettingScope scope,
    required int defaultValue,
    required String arbKey,
    required int min,
    required int max,
  }) => SettingDef<int>._(
    key: key,
    type: SettingType.integer,
    group: group,
    scope: scope,
    defaultValue: defaultValue,
    arbKey: arbKey,
    min: min,
    max: max,
  );

  /// A length of time in minutes, shown as `1 sa 40 dk`.
  static SettingDef<int> duration({
    required String key,
    required SettingGroup group,
    required SettingScope scope,
    required int defaultValue,
    required String arbKey,
    required int min,
    required int max,
  }) => SettingDef<int>._(
    key: key,
    type: SettingType.duration,
    group: group,
    scope: scope,
    defaultValue: defaultValue,
    arbKey: arbKey,
    min: min,
    max: max,
    step: 5,
  );

  /// A clock time as minutes after midnight (0–1439), shown as `04:00`.
  static SettingDef<int> timeOfDay({
    required String key,
    required SettingGroup group,
    required SettingScope scope,
    required int defaultValue,
    required String arbKey,
  }) => SettingDef<int>._(
    key: key,
    type: SettingType.timeOfDay,
    group: group,
    scope: scope,
    defaultValue: defaultValue,
    arbKey: arbKey,
    min: 0,
    max: 1439,
    step: 15,
  );

  /// A whole percentage in `[min, max]`, edited in steps of [step].
  static SettingDef<int> percent({
    required String key,
    required SettingGroup group,
    required SettingScope scope,
    required int defaultValue,
    required String arbKey,
    required int min,
    required int max,
    int step = 5,
  }) => SettingDef<int>._(
    key: key,
    type: SettingType.percent,
    group: group,
    scope: scope,
    defaultValue: defaultValue,
    arbKey: arbKey,
    min: min,
    max: max,
    step: step,
  );

  /// Index (0-3) of the theme's accent colour.
  static SettingDef<int> swatch({
    required String key,
    required SettingGroup group,
    required SettingScope scope,
    required int defaultValue,
    required String arbKey,
  }) => SettingDef<int>._(
    key: key,
    type: SettingType.swatch,
    group: group,
    scope: scope,
    defaultValue: defaultValue,
    arbKey: arbKey,
    min: 0,
    max: 3,
  );

  /// One of a fixed list of named options.
  static SettingDef<String> choice({
    required String key,
    required SettingGroup group,
    required SettingScope scope,
    required String defaultValue,
    required String arbKey,
    required List<String> choices,
  }) => SettingDef<String>._(
    key: key,
    type: SettingType.choice,
    group: group,
    scope: scope,
    defaultValue: defaultValue,
    arbKey: arbKey,
    choices: choices,
  );

  /// Stable storage key, `<area>.<name>`.
  final String key;
  final SettingType type;
  final SettingGroup group;
  final SettingScope scope;
  final T defaultValue;
  final String arbKey;
  final int? min;
  final int? max;

  /// Edit step of numeric settings (minutes, percent, ...).
  final int step;
  final List<String> choices;

  String get titleArbKey => '${arbKey}Title';

  String get descriptionArbKey => '${arbKey}Description';

  /// ARB key of the label of choice [option].
  String optionArbKey(String option) =>
      '${arbKey}Option${option[0].toUpperCase()}${option.substring(1)}';

  /// Whether [value] may be stored for this setting.
  bool isValid(T value) {
    if (value is int) return value >= min! && value <= max!;
    if (value is String) return choices.contains(value);
    return true;
  }

  /// Converts a decoded JSON value back to [T]; `null` when it does not fit
  /// (wrong type, out of range, unknown choice).
  T? fromJson(Object? json) {
    final candidate = switch (type) {
      SettingType.toggle => json is bool ? json : null,
      SettingType.integer ||
      SettingType.duration ||
      SettingType.timeOfDay ||
      SettingType.percent ||
      SettingType.swatch => json is int ? json : null,
      SettingType.choice => json is String ? json : null,
    };
    if (candidate is! T) return null;
    return isValid(candidate) ? candidate : null;
  }

  @override
  String toString() => 'SettingDef($key)';
}
