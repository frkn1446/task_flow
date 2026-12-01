import 'package:material_ui/material_ui.dart';

/// Colour tokens of one theme variant (light or dark), DESIGN §6 and
/// `docs/design/TOKENS.md`.
class TokenColors {
  const new({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.text,
    required this.textSecondary,
    required this.textFaint,
    required this.textGhost,
    required this.divider,
    required this.dividerRow,
    required this.controlBorder,
    required this.checkboxBorder,
    required this.accent,
    required this.onAccent,
    required this.accentOptions,
    required this.timerCard,
    required this.onTimerCard,
    required this.onTimerCardMuted,
    required this.fab,
    required this.onFab,
    required this.budgetFree,
    required this.danger,
    required this.onDanger,
    required this.success,
    required this.scrim,
  });

  /// Screen background.
  final Color background;

  /// Cards, sheets and dialogs.
  final Color surface;

  /// Chips and quiet fills.
  final Color surfaceMuted;

  final Color text;

  /// Secondary text; meets 4.5:1 on [background].
  final Color textSecondary;

  /// Completed items; intentionally quiet (not for essential text).
  final Color textFaint;

  /// Upcoming items in a sequential project (faded on purpose).
  final Color textGhost;

  /// Section separators.
  final Color divider;

  /// Row separators (lighter than [divider]).
  final Color dividerRow;

  final Color controlBorder;

  /// Border of an empty check circle.
  final Color checkboxBorder;

  final Color accent;
  final Color onAccent;

  /// The four accent colours offered by the theme (first = default).
  final List<Color> accentOptions;

  final Color timerCard;
  final Color onTimerCard;
  final Color onTimerCardMuted;

  /// Floating add button.
  final Color fab;
  final Color onFab;

  /// Unused part of the day budget bar.
  final Color budgetFree;

  final Color danger;
  final Color onDanger;
  final Color success;

  /// Dim layer behind sheets and dialogs.
  final Color scrim;

  /// Same colours with another accent (user override, ROADMAP 0.4.4).
  TokenColors withAccent(Color accent, Color onAccent) => TokenColors(
    background: background,
    surface: surface,
    surfaceMuted: surfaceMuted,
    text: text,
    textSecondary: textSecondary,
    textFaint: textFaint,
    textGhost: textGhost,
    divider: divider,
    dividerRow: dividerRow,
    controlBorder: controlBorder,
    checkboxBorder: checkboxBorder,
    accent: accent,
    onAccent: onAccent,
    accentOptions: accentOptions,
    timerCard: timerCard,
    onTimerCard: onTimerCard,
    onTimerCardMuted: onTimerCardMuted,
    fab: fab,
    onFab: onFab,
    budgetFree: budgetFree,
    danger: danger,
    onDanger: onDanger,
    success: success,
    scrim: scrim,
  );
}
