import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/themes/theme_helpers.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';

/// Turns design tokens into a `ThemeData`. Stock Material widgets inherit
/// colours, fonts and shapes from here; the tokens themselves ride along as
/// a `ThemeExtension` (`context.tokens`). Ink splashes are switched off:
/// feedback comes from the component kit (DNT-7, ROADMAP 0.4).
ThemeData buildThemeData(ThemeTokens tokens) {
  final c = tokens.colors;
  final scheme = ColorScheme(
    brightness: tokens.brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    secondary: c.accent,
    onSecondary: c.onAccent,
    error: c.danger,
    onError: c.onDanger,
    surface: c.surface,
    onSurface: c.text,
    onSurfaceVariant: c.textSecondary,
    outline: c.controlBorder,
    outlineVariant: c.divider,
    surfaceContainerHighest: c.surfaceMuted,
    scrim: c.scrim,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: tokens.brightness,
    colorScheme: scheme,
    fontFamily: tokens.typography.family,
    textTheme: tokens.typography.toTextTheme(),
    scaffoldBackgroundColor: c.background,
    canvasColor: c.background,
    dividerColor: c.divider,
    dividerTheme: DividerThemeData(
      color: c.divider,
      thickness: tokens.borders.hairline,
      space: tokens.borders.hairline,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: clear,
    hoverColor: clear,
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: clear,
      titleTextStyle: tokens.typography.heading,
    ),
    extensions: [tokens],
  );
}
