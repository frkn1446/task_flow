import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/settings/settings.dart';

Map<String, dynamic> _arb(String name) =>
    jsonDecode(File('lib/l10n/$name').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final tr = _arb('app_tr.arb');
  final en = _arb('app_en.arb');

  group('SettingDef', () {
    test('toggle accepts only booleans', () {
      final def = SettingDef.toggle(
        key: 't.k',
        group: SettingGroup.tasks,
        scope: SettingScope.synced,
        defaultValue: false,
        arbKey: 'x',
      );
      expect(def.type, SettingType.toggle);
      expect(def.fromJson(true), isTrue);
      expect(def.fromJson(1), isNull);
      expect(def.fromJson('true'), isNull);
      expect(def.isValid(true), isTrue);
    });

    test('integer, duration and time of day are range checked', () {
      final integer = SettingDef.integer(
        key: 'i.k',
        group: SettingGroup.tasks,
        scope: SettingScope.synced,
        defaultValue: 3,
        arbKey: 'x',
        min: 1,
        max: 5,
      );
      expect(integer.type, SettingType.integer);
      expect(integer.fromJson(1), 1);
      expect(integer.fromJson(5), 5);
      expect(integer.fromJson(0), isNull);
      expect(integer.fromJson(6), isNull);
      expect(integer.fromJson(2.5), isNull);
      expect(integer.fromJson('2'), isNull);

      final time = AppSettings.dayStart;
      expect(time.type, SettingType.timeOfDay);
      expect(time.fromJson(0), 0);
      expect(time.fromJson(1439), 1439);
      expect(time.fromJson(1440), isNull);
      expect(time.fromJson(-1), isNull);

      final duration = AppSettings.defaultDuration;
      expect(duration.type, SettingType.duration);
      expect(duration.fromJson(25), 25);
      expect(duration.fromJson(0), isNull);
    });

    test('choice accepts only listed options', () {
      final def = AppSettings.theme;
      expect(def.type, SettingType.choice);
      expect(def.fromJson('gece'), 'gece');
      expect(def.fromJson('neon'), isNull);
      expect(def.fromJson(3), isNull);
      expect(def.isValid('pastel'), isTrue);
      expect(def.isValid('neon'), isFalse);
    });

    test('ARB keys derive from the base key', () {
      final def = AppSettings.theme;
      expect(def.titleArbKey, 'settingAppearanceThemeTitle');
      expect(def.descriptionArbKey, 'settingAppearanceThemeDescription');
      expect(def.optionArbKey('akis'), 'settingAppearanceThemeOptionAkis');
      expect(def.toString(), 'SettingDef(appearance.theme)');
    });
  });

  group('registry', () {
    test('keys are unique and look up correctly', () {
      final keys = AppSettings.all.map((d) => d.key).toList();
      expect(keys.toSet(), hasLength(keys.length));
      for (final def in AppSettings.all) {
        expect(AppSettings.byKey(def.key), same(def));
      }
      expect(AppSettings.byKey('does.not.exist'), isNull);
    });

    test('every default is valid for its own definition', () {
      for (final def in AppSettings.all) {
        expect(
          def.fromJson(def.defaultValue),
          def.defaultValue,
          reason: def.key,
        );
      }
    });

    test('inGroup keeps registry order', () {
      expect(AppSettings.inGroup(SettingGroup.appearance), [
        AppSettings.theme,
        AppSettings.themeMode,
        AppSettings.font,
        AppSettings.textScale,
        AppSettings.accent,
        AppSettings.density,
        AppSettings.corners,
        AppSettings.listStyle,
        AppSettings.weekStart,
        AppSettings.clockFormat,
        AppSettings.highContrast,
        AppSettings.amoled,
        AppSettings.haptics,
      ]);
      expect(AppSettings.inGroup(SettingGroup.today), [
        AppSettings.upcomingMode,
        AppSettings.dimmedCount,
        AppSettings.rowTap,
        AppSettings.swipeRight,
        AppSettings.swipeLeft,
        AppSettings.ifTimeCount,
        AppSettings.ifTimeShow,
        AppSettings.freeFirst,
      ]);
      expect(AppSettings.inGroup(SettingGroup.desktop), isEmpty);
    });

    test('task list settings match DESIGN §5 defaults', () {
      expect(AppSettings.upcomingMode.defaultValue, 'faded');
      expect(AppSettings.dimmedCount.defaultValue, 3);
      expect(AppSettings.rowTap.defaultValue, 'detail');
      expect(AppSettings.swipeRight.defaultValue, 'complete');
      expect(AppSettings.swipeLeft.defaultValue, 'postpone');
      expect(AppSettings.prioritySystem.defaultValue, 'three');
      expect(AppSettings.haptics.defaultValue, isTrue);
      expect(AppSettings.upcomingMode.choices, upcomingModes);
    });

    test('first settings match DESIGN §5 defaults', () {
      expect(AppSettings.theme.defaultValue, 'sade');
      expect(AppSettings.themeMode.defaultValue, 'system');
      expect(AppSettings.dayStart.defaultValue, 240);
      expect(AppSettings.defaultDuration.defaultValue, 25);
    });

    test('theme choices are the five DNT-6 themes', () {
      expect(AppSettings.theme.choices, [
        'sade',
        'belge',
        'gece',
        'akis',
        'pastel',
      ]);
    });

    test('every group, title, description and option has an ARB string', () {
      for (final group in SettingGroup.values) {
        expect(tr, contains(group.arbKey), reason: group.arbKey);
      }
      for (final def in AppSettings.all) {
        for (final key in [
          def.titleArbKey,
          def.descriptionArbKey,
          for (final option in def.choices) def.optionArbKey(option),
        ]) {
          expect(tr, contains(key), reason: key);
          expect(en, contains(key), reason: key);
        }
      }
    });
  });
}
