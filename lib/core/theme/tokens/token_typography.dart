import 'package:material_ui/material_ui.dart';

/// Type scale of a theme (DESIGN §6 rule 3: at most 3 sizes and 2 weights
/// per screen; numbers are tabular).
class TokenTypography {
  const new({
    required this.family,
    required this.display,
    required this.heading,
    required this.body,
    required this.bodyStrong,
    required this.meta,
    required this.caption,
    required this.label,
    required this.timerDigits,
    required this.mono,
    this.monoFamily,
  });

  /// Builds a scale in [family] from the sizes and weights of one theme in
  /// `TOKENS.md`; the defaults are Sade's. Colours: [text] for primary
  /// lines, [secondary] for meta lines and labels.
  factory build({
    required String family,
    required Color text,
    required Color secondary,
    String? monoFamily,
    double displaySize = 30,
    FontWeight displayWeight = FontWeight.w700,
    double displaySpacingEm = -0.02,
    double headingSize = 18,
    FontWeight headingWeight = FontWeight.w600,
    double bodySize = 15,
    FontWeight bodyWeight = FontWeight.w400,
    FontWeight strongWeight = FontWeight.w600,
    double metaSize = 13,
    FontWeight metaWeight = FontWeight.w500,
    double captionSize = 12,
    double labelSize = 11,
    FontWeight labelWeight = FontWeight.w600,
    double labelSpacingEm = 0.08,
    Color? labelColor,
    double timerSize = 26,
    FontWeight timerWeight = FontWeight.w600,
  }) {
    TextStyle style(
      double size,
      FontWeight weight, {
      Color? color,
      double spacingEm = 0,
      bool tabular = false,
      String? fontFamily,
    }) => TextStyle(
      fontFamily: fontFamily ?? family,
      fontSize: size,
      fontWeight: weight,
      color: color ?? text,
      letterSpacing: spacingEm * size,
      height: 1.3,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
    return TokenTypography(
      family: family,
      monoFamily: monoFamily,
      display: style(displaySize, displayWeight, spacingEm: displaySpacingEm),
      heading: style(headingSize, headingWeight, spacingEm: -0.01),
      body: style(bodySize, bodyWeight),
      bodyStrong: style(bodySize, strongWeight),
      meta: style(metaSize, metaWeight, color: secondary, tabular: true),
      caption: style(captionSize, metaWeight, color: secondary, tabular: true),
      label: style(
        labelSize,
        labelWeight,
        color: labelColor ?? secondary,
        spacingEm: labelSpacingEm,
      ),
      timerDigits: style(
        timerSize,
        timerWeight,
        spacingEm: -0.02,
        tabular: true,
      ),
      mono: style(
        11,
        FontWeight.w500,
        color: secondary,
        fontFamily: monoFamily ?? family,
        tabular: true,
      ),
    );
  }

  final String family;

  /// Font for task ids (Gece theme), when the theme has one.
  final String? monoFamily;

  /// Screen titles ("Bugün").
  final TextStyle display;

  /// Dialog and section headings.
  final TextStyle heading;

  final TextStyle body;
  final TextStyle bodyStrong;

  /// Dates, durations, secondary lines.
  final TextStyle meta;

  final TextStyle caption;

  /// Section labels.
  final TextStyle label;

  final TextStyle timerDigits;

  /// Task ids (`TEZ-12`).
  final TextStyle mono;

  /// The scale as a Material [TextTheme], so stock widgets pick up the same
  /// font and sizes.
  TextTheme toTextTheme() => TextTheme(
    displayLarge: display,
    displayMedium: display,
    displaySmall: display,
    headlineLarge: display,
    headlineMedium: heading,
    headlineSmall: heading,
    titleLarge: heading,
    titleMedium: bodyStrong,
    titleSmall: bodyStrong,
    bodyLarge: body,
    bodyMedium: body,
    bodySmall: meta,
    labelLarge: bodyStrong,
    labelMedium: caption,
    labelSmall: label,
  );

  /// Same scale in [next] (font setting, DECISIONS K6). A theme's own mono
  /// face for task ids stays.
  TokenTypography withFamily(String next) {
    TextStyle swap(TextStyle s) => s.copyWith(fontFamily: next);
    return TokenTypography(
      family: next,
      monoFamily: monoFamily,
      display: swap(display),
      heading: swap(heading),
      body: swap(body),
      bodyStrong: swap(bodyStrong),
      meta: swap(meta),
      caption: swap(caption),
      label: swap(label),
      timerDigits: swap(timerDigits),
      mono: monoFamily == null ? swap(mono) : mono,
    );
  }

  /// Same styles with another text colour pair (high-contrast variant).
  TokenTypography recolor({required Color text, required Color secondary}) {
    TextStyle primary(TextStyle s) => s.copyWith(color: text);
    TextStyle quiet(TextStyle s) => s.copyWith(color: secondary);
    return TokenTypography(
      family: family,
      monoFamily: monoFamily,
      display: primary(display),
      heading: primary(heading),
      body: primary(body),
      bodyStrong: primary(bodyStrong),
      meta: quiet(meta),
      caption: quiet(caption),
      label: quiet(label),
      timerDigits: primary(timerDigits),
      mono: quiet(mono),
    );
  }
}
