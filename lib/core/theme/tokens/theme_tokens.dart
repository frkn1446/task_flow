import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/tokens/token_colors.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/theme/tokens/token_typography.dart';

/// Every design token of one theme variant (DESIGN §6): colour scheme,
/// accent, surfaces, type scale, radii, spacing, borders, shadows, list
/// style, icon stroke, project palette, motion and the structural choices
/// that make the five themes differ in layout, not only colour.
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
    required this.structure,
    required this.projectPalette,
    this.space = const TokenSpacing(),
    this.borders = const TokenBorders(),
    this.motion = const TokenMotion(),
    this.listStyle = ListStyle.flat,
    this.iconStroke = 2,
    this.fabShadow = const [],
    this.cardShadow = const [],
    this.tabBarShadow = const [],
  });

  final AppThemeId themeId;
  final Brightness brightness;
  final TokenColors colors;
  final TokenTypography typography;
  final TokenSpacing space;
  final TokenRadii radii;
  final TokenBorders borders;
  final TokenMotion motion;
  final TokenStructure structure;
  final ListStyle listStyle;

  /// Stroke width of the line icon set (TOKENS: 1.8–2.2).
  final double iconStroke;

  /// Shadow of the floating add button.
  final List<BoxShadow> fabShadow;

  /// Shadow of cards (empty in flat themes).
  final List<BoxShadow> cardShadow;

  /// Shadow of the tab bar (floating and rounded variants).
  final List<BoxShadow> tabBarShadow;

  /// Colours offered for projects, in order.
  final List<Color> projectPalette;

  bool get isDark => brightness == Brightness.dark;

  /// The same theme with the [index]-th of its four accent colours.
  ThemeTokens withAccentIndex(int index) =>
      copyWith(colors: colors.withAccentIndex(index));

  /// The high-contrast variant of this theme (accessibility setting).
  ThemeTokens withHighContrast() {
    final high = colors.withHighContrast();
    return copyWith(
      colors: high,
      typography: typography.recolor(
        text: high.text,
        secondary: high.textSecondary,
      ),
      borders: const TokenBorders(hairline: 1.5, control: 2),
    );
  }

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
    TokenStructure? structure,
    ListStyle? listStyle,
    double? iconStroke,
    List<BoxShadow>? fabShadow,
    List<BoxShadow>? cardShadow,
    List<BoxShadow>? tabBarShadow,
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
    structure: structure ?? this.structure,
    listStyle: listStyle ?? this.listStyle,
    iconStroke: iconStroke ?? this.iconStroke,
    fabShadow: fabShadow ?? this.fabShadow,
    cardShadow: cardShadow ?? this.cardShadow,
    tabBarShadow: tabBarShadow ?? this.tabBarShadow,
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
    // Reduced motion (system "remove animations"): no durations (4.1.4).
    if (MediaQuery.maybeDisableAnimationsOf(this) ?? false) {
      return tokens!.copyWith(
        motion: const TokenMotion(
          fast: Duration.zero,
          base: Duration.zero,
          slow: Duration.zero,
        ),
      );
    }
    return tokens!;
  }
}
