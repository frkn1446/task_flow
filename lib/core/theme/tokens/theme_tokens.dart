import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/tokens/token_colors.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/theme/tokens/token_typography.dart';

/// Every design token of one theme variant (DESIGN §6): colour scheme,
/// accent, surfaces, type scale, radii, spacing, borders, shadows, list
/// style, icon stroke, project palette and motion.
///
/// Components read tokens through `context.tokens`; nothing outside
/// `lib/core/theme` hard-codes colours or sizes (ROADMAP 0.4.6 scans for it).
@immutable
class ThemeTokens extends ThemeExtension<ThemeTokens> {
  const new({
    required this.themeId,
    required this.brightness,
    required this.colors,
    required this.typography,
    required this.radii,
    required this.projectPalette,
    this.space = const TokenSpacing(),
    this.borders = const TokenBorders(),
    this.motion = const TokenMotion(),
    this.listStyle = ListStyle.flat,
    this.iconStroke = 2,
    this.fabShadow = const [],
    this.cardShadow = const [],
  });

  final AppThemeId themeId;
  final Brightness brightness;
  final TokenColors colors;
  final TokenTypography typography;
  final TokenSpacing space;
  final TokenRadii radii;
  final TokenBorders borders;
  final TokenMotion motion;
  final ListStyle listStyle;

  /// Stroke width of the line icon set (TOKENS: 1.8–2.2).
  final double iconStroke;

  /// Shadow of the floating add button.
  final List<BoxShadow> fabShadow;

  /// Shadow of cards (empty in flat themes).
  final List<BoxShadow> cardShadow;

  /// Colours offered for projects, in order.
  final List<Color> projectPalette;

  bool get isDark => brightness == Brightness.dark;

  @override
  ThemeTokens copyWith({
    AppThemeId? themeId,
    Brightness? brightness,
    TokenColors? colors,
    TokenTypography? typography,
    TokenSpacing? space,
    TokenRadii? radii,
    TokenBorders? borders,
    TokenMotion? motion,
    ListStyle? listStyle,
    double? iconStroke,
    List<BoxShadow>? fabShadow,
    List<BoxShadow>? cardShadow,
    List<Color>? projectPalette,
  }) => ThemeTokens(
    themeId: themeId ?? this.themeId,
    brightness: brightness ?? this.brightness,
    colors: colors ?? this.colors,
    typography: typography ?? this.typography,
    space: space ?? this.space,
    radii: radii ?? this.radii,
    borders: borders ?? this.borders,
    motion: motion ?? this.motion,
    listStyle: listStyle ?? this.listStyle,
    iconStroke: iconStroke ?? this.iconStroke,
    fabShadow: fabShadow ?? this.fabShadow,
    cardShadow: cardShadow ?? this.cardShadow,
    projectPalette: projectPalette ?? this.projectPalette,
  );

  /// Token sets are swapped, not blended: halfway through a theme change the
  /// nearer end wins. (Colour-scheme colours still animate through
  /// `ThemeData`.)
  @override
  ThemeTokens lerp(ThemeExtension<ThemeTokens>? other, double t) =>
      other is ThemeTokens && t >= 0.5 ? other : this;
}

/// `context.tokens` — the active theme's tokens.
extension ThemeTokensContext on BuildContext {
  ThemeTokens get tokens {
    final tokens = Theme.of(this).extension<ThemeTokens>();
    assert(
      tokens != null,
      'ThemeTokens missing: build the theme with buildThemeData',
    );
    return tokens!;
  }
}
