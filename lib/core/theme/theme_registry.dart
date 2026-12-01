import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/themes/sade.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';

/// One registered theme: its light and dark token sets. A `null` variant is
/// "registered but not designed yet" (filled in ROADMAP 0.4.1); resolving it
/// falls back to Sade so the app never shows a half-built theme.
class AppThemeSpec {
  const new({required this.id, this.light, this.dark});

  final AppThemeId id;
  final ThemeTokens? light;
  final ThemeTokens? dark;

  /// Variant for [brightness], or `null` while it is not designed.
  ThemeTokens? variant(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;

  /// True when both variants exist.
  bool get isComplete => light != null && dark != null;
}

/// All five themes (DNT-6). Only Sade is filled in 0.3.9; Belge, Gece, Akış
/// and Pastel arrive in 0.4.1.
final Map<AppThemeId, AppThemeSpec> appThemes = Map.unmodifiable({
  AppThemeId.sade: AppThemeSpec(
    id: AppThemeId.sade,
    light: sadeLight,
    dark: sadeDark,
  ),
  for (final id in AppThemeId.values.where((id) => id != AppThemeId.sade))
    id: AppThemeSpec(id: id),
});

/// Tokens of [id] for [brightness]; falls back to Sade for variants that
/// are not designed yet.
ThemeTokens resolveTokens(AppThemeId id, Brightness brightness) =>
    appThemes[id]!.variant(brightness) ??
    appThemes[AppThemeId.sade]!.variant(brightness)!;
