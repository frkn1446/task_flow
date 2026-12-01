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
    this.monoFamily,
  });

  /// Builds the Sade-style scale: [family] with the sizes and weights of
  /// `TOKENS.md`, tinted by [text] and [secondary].
  factory standard({
    required String family,
    required Color text,
    required Color secondary,
    String? monoFamily,
  }) {
    TextStyle style(
      double size,
      FontWeight weight, {
      Color? color,
      double letterSpacing = 0,
      bool tabular = false,
    }) => TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      color: color ?? text,
      letterSpacing: letterSpacing,
      height: 1.3,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
    return TokenTypography(
      family: family,
      monoFamily: monoFamily,
      display: style(30, FontWeight.w700, letterSpacing: -0.6),
      heading: style(18, FontWeight.w600, letterSpacing: -0.2),
      body: style(15, FontWeight.w400),
      bodyStrong: style(15, FontWeight.w600),
      meta: style(13, FontWeight.w500, color: secondary, tabular: true),
      caption: style(12, FontWeight.w500, color: secondary, tabular: true),
      label: style(11, FontWeight.w600, color: secondary, letterSpacing: 0.88),
      timerDigits: style(
        26,
        FontWeight.w600,
        letterSpacing: -0.52,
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

  /// Upper-case section labels; callers upper-case the text.
  final TextStyle label;

  final TextStyle timerDigits;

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
}
