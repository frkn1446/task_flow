import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/themes/akis.dart';
import 'package:task_flow/core/theme/themes/belge.dart';
import 'package:task_flow/core/theme/themes/gece.dart';
import 'package:task_flow/core/theme/themes/pastel.dart';
import 'package:task_flow/core/theme/themes/sade.dart';
import 'package:task_flow/core/theme/themes/theme_helpers.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';

/// One registered theme: its light and dark token sets. A `null` variant
/// means "not designed yet"; resolving it falls back to Sade so the app never
/// shows a half-built theme.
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

/// All five themes (DNT-6), each with a light and a dark variant.
final Map<AppThemeId, AppThemeSpec> appThemes = Map.unmodifiable({
  AppThemeId.sade: AppThemeSpec(
    id: AppThemeId.sade,
    light: sadeLight,
    dark: sadeDark,
  ),
  AppThemeId.belge: AppThemeSpec(
    id: AppThemeId.belge,
    light: belgeLight,
    dark: belgeDark,
  ),
  AppThemeId.gece: AppThemeSpec(
    id: AppThemeId.gece,
    light: geceLight,
    dark: geceDark,
  ),
  AppThemeId.akis: AppThemeSpec(
    id: AppThemeId.akis,
    light: akisLight,
    dark: akisDark,
  ),
  AppThemeId.pastel: AppThemeSpec(
    id: AppThemeId.pastel,
    light: pastelLight,
    dark: pastelDark,
  ),
});

/// Tokens of [id] for [brightness], optionally with another accent colour
/// ([accentIndex], 0–3), another [fontFamily] and the high-contrast
/// adjustments.
ThemeTokens resolveTokens(
  AppThemeId id,
  Brightness brightness, {
  int accentIndex = 0,
  bool highContrast = false,
  bool amoled = false,
  String? fontFamily,
  String density = 'comfortable',
  String corners = 'theme',
  String listStyle = 'theme',
}) {
  var tokens =
      appThemes[id]!.variant(brightness) ??
      appThemes[AppThemeId.sade]!.variant(brightness)!;
  if (fontFamily != null) {
    tokens = tokens.copyWith(
      typography: tokens.typography.withFamily(fontFamily),
    );
  }
  if (accentIndex != 0) tokens = tokens.withAccentIndex(accentIndex);
  if (density == 'compact') {
    tokens = tokens.copyWith(space: const TokenSpacing.compact());
  }
  tokens = switch (corners) {
    'sharp' => tokens.copyWith(radii: tokens.radii.sharp),
    'round' => tokens.copyWith(radii: tokens.radii.round),
    _ => tokens,
  };
  final rows = tokens.structure.rowLayout;
  final wanted = switch (listStyle) {
    'cards' => RowLayout.card,
    // A theme that already draws lines keeps its own kind of line.
    'lines' => rows == RowLayout.hairlineTop ? rows : RowLayout.hairline,
    _ => rows,
  };
  if (wanted != rows) {
    tokens = tokens.copyWith(structure: tokens.structure.withRowLayout(wanted));
  }
  if (highContrast) tokens = tokens.withHighContrast();
  // Pure black behind everything in dark mode (OLED screens, ROADMAP 4.1.3).
  if (amoled && brightness == Brightness.dark) {
    tokens = tokens.copyWith(
      colors: tokens.colors.copyWith(
        background: rgb(0x000000),
        surface: rgb(0x0A0A0A),
      ),
    );
  }
  return tokens;
}
