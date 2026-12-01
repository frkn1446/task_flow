import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/build_theme_data.dart';
import 'package:task_flow/core/theme/theme_registry.dart';

part 'theme_providers.g.dart';

/// The theme chosen in settings (`appearance.theme`).
@riverpod
AppThemeId selectedThemeId(Ref ref) =>
    AppThemeId.fromId(ref.watch(settingProvider(AppSettings.theme)));

/// Light, dark or follow the system (`appearance.mode`).
@riverpod
ThemeMode selectedThemeMode(Ref ref) =>
    switch (ref.watch(settingProvider(AppSettings.themeMode))) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

/// `ThemeData` for the chosen theme in light.
@riverpod
ThemeData lightThemeData(Ref ref) => buildThemeData(
  resolveTokens(ref.watch(selectedThemeIdProvider), Brightness.light),
);

/// `ThemeData` for the chosen theme in dark.
@riverpod
ThemeData darkThemeData(Ref ref) => buildThemeData(
  resolveTokens(ref.watch(selectedThemeIdProvider), Brightness.dark),
);
