import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/build_theme_data.dart';
import 'package:task_flow/core/theme/fonts.dart';
import 'package:task_flow/core/theme/theme_registry.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';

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

/// The text size multiplier chosen in settings (`appearance.textScale`,
/// percent) as a factor: 100 % → 1.0. It multiplies the system font scale.
@riverpod
double appTextScale(Ref ref) =>
    ref.watch(settingProvider(AppSettings.textScale)) / 100;

/// The font family chosen in settings (`appearance.font`); `null` keeps the
/// theme's own.
@riverpod
String? selectedFontFamily(Ref ref) =>
    switch (ref.watch(settingProvider(AppSettings.font))) {
      'inter' => AppFont.inter.family,
      'manrope' => AppFont.manrope.family,
      'jakarta' => AppFont.plusJakartaSans.family,
      _ => null,
    };

ThemeTokens _tokens(Ref ref, Brightness brightness) => resolveTokens(
  ref.watch(selectedThemeIdProvider),
  brightness,
  accentIndex: ref.watch(settingProvider(AppSettings.accent)),
  highContrast: ref.watch(settingProvider(AppSettings.highContrast)),
  amoled: ref.watch(settingProvider(AppSettings.amoled)),
  fontFamily: ref.watch(selectedFontFamilyProvider),
  density: ref.watch(settingProvider(AppSettings.density)),
  corners: ref.watch(settingProvider(AppSettings.corners)),
  listStyle: ref.watch(settingProvider(AppSettings.listStyle)),
);

/// Tokens of the chosen theme in light (with accent and contrast options).
@riverpod
ThemeTokens lightTokens(Ref ref) => _tokens(ref, Brightness.light);

/// Tokens of the chosen theme in dark.
@riverpod
ThemeTokens darkTokens(Ref ref) => _tokens(ref, Brightness.dark);

/// `ThemeData` for the chosen theme in light.
@riverpod
ThemeData lightThemeData(Ref ref) =>
    buildThemeData(ref.watch(lightTokensProvider));

/// `ThemeData` for the chosen theme in dark.
@riverpod
ThemeData darkThemeData(Ref ref) =>
    buildThemeData(ref.watch(darkTokensProvider));
