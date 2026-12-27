import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/contrast.dart';

/// A soft colour family: background, a solid colour of the same hue, and
/// text colours for use on the background. Used for tags (Belge), timeline
/// capsules (Akış) and pastel cards (Pastel).
class TonalColor {
  const new({
    required this.background,
    required this.solid,
    required this.text,
    required this.muted,
  });

  final Color background;
  final Color solid;

  /// Text on [background].
  final Color text;

  /// Secondary text on [background].
  final Color muted;
}

/// Fill, text and optional outline of one button kind.
class ButtonColors {
  const new({required this.fill, required this.foreground, this.border});

  final Color fill;
  final Color foreground;
  final Color? border;
}

/// Colour tokens of one theme variant (light or dark), DESIGN §6 and
/// `docs/design/TOKENS.md`. Accent colours follow DNT-11: [accent] is the
/// approved reference colour, [accentStrong] and [accentText] are derived
/// for contrast.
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
    required this.accentStrong,
    required this.accentText,
    required this.onAccent,
    required this.onAccentStrong,
    required this.accentOptions,
    required this.tonals,
    required this.timerCard,
    required this.onTimerCard,
    required this.onTimerCardMuted,
    required this.timerCaption,
    required this.timerButton,
    required this.onTimerButton,
    required this.timerBorder,
    required this.fab,
    required this.onFab,
    required this.fabBorder,
    required this.barBackground,
    required this.barBorder,
    required this.tabActive,
    required this.tabInactive,
    required this.tabIndicator,
    required this.primaryButton,
    required this.secondaryButton,
    required this.softButton,
    required this.budgetFree,
    required this.danger,
    required this.onDanger,
    required this.success,
    required this.scrim,
  });

  /// Builds a variant from the raw design values, deriving the accent
  /// colours (DNT-11). [accentOptions] lists the four selectable accents,
  /// the first being the default; [accentIndex] picks one.
  factory build({
    required Color background,
    required Color surface,
    required Color surfaceMuted,
    required Color text,
    required Color textSecondary,
    required Color textFaint,
    required Color textGhost,
    required Color divider,
    required Color dividerRow,
    required Color controlBorder,
    required Color checkboxBorder,
    required List<Color> accentOptions,
    required List<TonalColor> tonals,
    required Color timerCard,
    required Color onTimerCard,
    required Color onTimerCardMuted,
    required Color timerCaption,
    required Color timerButton,
    required Color onTimerButton,
    required Color? timerBorder,
    required Color fab,
    required Color onFab,
    required Color? fabBorder,
    required Color barBackground,
    required Color? barBorder,
    required Color tabActive,
    required Color tabInactive,
    required Color? tabIndicator,
    required Color budgetFree,
    required Color danger,
    required Color onDanger,
    required Color success,
    required Color scrim,
    required ButtonColors Function(AccentSet accent) primaryButton,
    required ButtonColors secondaryButton,
    required ButtonColors softButton,
    required Color ink,
    int accentIndex = 0,
  }) {
    final accent = AccentSet.derive(
      accent: accentOptions[accentIndex],
      background: background,
      surface: surface,
      ink: ink,
    );
    return TokenColors(
      background: background,
      surface: surface,
      surfaceMuted: surfaceMuted,
      text: text,
      textSecondary: textSecondary,
      textFaint: textFaint,
      textGhost: ensureContrast(
        textGhost,
        [background, surface],
        darken: background.computeLuminance() >= 0.5,
        ratio: Contrast.large,
      ),
      divider: divider,
      dividerRow: dividerRow,
      controlBorder: controlBorder,
      checkboxBorder: checkboxBorder,
      accent: accent.accent,
      accentStrong: accent.strong,
      accentText: accent.text,
      onAccent: accent.onAccent,
      onAccentStrong: accent.onStrong,
      accentOptions: accentOptions,
      tonals: tonals,
      timerCard: timerCard,
      onTimerCard: onTimerCard,
      onTimerCardMuted: onTimerCardMuted,
      timerCaption: timerCaption,
      timerButton: timerButton,
      onTimerButton: onTimerButton,
      timerBorder: timerBorder,
      fab: fab,
      onFab: onFab,
      fabBorder: fabBorder,
      barBackground: barBackground,
      barBorder: barBorder,
      tabActive: tabActive,
      tabInactive: tabInactive,
      tabIndicator: tabIndicator,
      primaryButton: primaryButton(accent),
      secondaryButton: secondaryButton,
      softButton: softButton,
      budgetFree: budgetFree,
      danger: danger,
      onDanger: onDanger,
      success: success,
      scrim: scrim,
    );
  }

  /// Screen background.
  final Color background;

  /// Cards, sheets and dialogs.
  final Color surface;

  /// Chips and quiet fills.
  final Color surfaceMuted;

  final Color text;

  /// Secondary text; meets 4.5:1 on [background] and [surface].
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

  /// Approved reference accent: fills, bars, rings, icons (DNT-11).
  final Color accent;

  /// [accent] adjusted so text on it reaches 4.5:1.
  final Color accentStrong;

  /// [accentStrong] adjusted so accent-coloured text on the page reaches
  /// 4.5:1.
  final Color accentText;

  /// Glyph colour on [accent] fills (checkmarks).
  final Color onAccent;

  /// Text colour on [accentStrong] fills.
  final Color onAccentStrong;

  /// The four accent colours offered by the theme (first = default).
  final List<Color> accentOptions;

  /// Four soft colour families.
  final List<TonalColor> tonals;

  final Color timerCard;
  final Color onTimerCard;
  final Color onTimerCardMuted;

  /// Colour of the caption line ("Tez · çalışıyor").
  final Color timerCaption;
  final Color timerButton;
  final Color onTimerButton;
  final Color? timerBorder;

  /// Floating add button.
  final Color fab;
  final Color onFab;
  final Color? fabBorder;

  /// Tab bar / navigation rail.
  final Color barBackground;
  final Color? barBorder;
  final Color tabActive;
  final Color tabInactive;
  final Color? tabIndicator;

  final ButtonColors primaryButton;
  final ButtonColors secondaryButton;
  final ButtonColors softButton;

  /// Unused part of the day budget bar.
  final Color budgetFree;

  final Color danger;
  final Color onDanger;
  final Color success;

  /// Dim layer behind sheets and dialogs.
  final Color scrim;

  /// The accent to use for information-carrying graphics (rings, bars,
  /// checks): the reference [accent] when it reaches 3:1 on the page and on
  /// cards, otherwise [accentStrong] (DNT-11).
  Color get accentGraphic =>
      contrastRatio(accent, background) >= Contrast.large &&
          contrastRatio(accent, surface) >= Contrast.large
      ? accent
      : accentStrong;

  /// [danger] made readable on [timerCard], which is dark in some light
  /// themes: the overtime of a timer (DNT-36).
  Color get timerAlert => ensureContrast(danger, [
    timerCard,
  ], darken: timerCard.computeLuminance() >= 0.5);

  /// The same colours with one of the theme's four accents.
  TokenColors withAccentIndex(int index) {
    final choice = accentOptions[index.clamp(0, accentOptions.length - 1)];
    final isDark = background.computeLuminance() < 0.5;
    final set = AccentSet.derive(
      accent: choice,
      background: background,
      surface: surface,
      ink: isDark ? background : text,
    );
    return copyWith(
      accent: set.accent,
      accentStrong: set.strong,
      accentText: set.text,
      onAccent: set.onAccent,
      onAccentStrong: set.onStrong,
      primaryButton: primaryButton.fill == accentStrong
          ? ButtonColors(fill: set.strong, foreground: set.onStrong)
          : null,
      fab: fab == accent ? set.accent : null,
      tabActive: tabActive == accentText ? set.text : null,
    );
  }

  /// Higher-contrast variant (DESIGN §6 accessibility setting): body and
  /// secondary text at maximum strength, firm borders, accent text and fills
  /// at their contrast-safe versions.
  TokenColors withHighContrast() {
    final isDark = background.computeLuminance() < 0.5;
    final strongText = isDark
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF000000);
    return copyWith(
      text: strongText,
      textSecondary: strongText,
      textFaint: textSecondary,
      textGhost: textSecondary,
      divider: textSecondary,
      dividerRow: controlBorder,
      controlBorder: textSecondary,
      checkboxBorder: textSecondary,
      accent: accentText,
      tabInactive: strongText,
      tabActive: accentText,
    );
  }

  TokenColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? text,
    Color? textSecondary,
    Color? textFaint,
    Color? textGhost,
    Color? divider,
    Color? dividerRow,
    Color? controlBorder,
    Color? checkboxBorder,
    Color? accent,
    Color? accentStrong,
    Color? accentText,
    Color? onAccent,
    Color? onAccentStrong,
    Color? tabActive,
    Color? tabInactive,
    Color? fab,
    ButtonColors? primaryButton,
  }) => TokenColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    text: text ?? this.text,
    textSecondary: textSecondary ?? this.textSecondary,
    textFaint: textFaint ?? this.textFaint,
    textGhost: textGhost ?? this.textGhost,
    divider: divider ?? this.divider,
    dividerRow: dividerRow ?? this.dividerRow,
    controlBorder: controlBorder ?? this.controlBorder,
    checkboxBorder: checkboxBorder ?? this.checkboxBorder,
    accent: accent ?? this.accent,
    accentStrong: accentStrong ?? this.accentStrong,
    accentText: accentText ?? this.accentText,
    onAccent: onAccent ?? this.onAccent,
    onAccentStrong: onAccentStrong ?? this.onAccentStrong,
    accentOptions: accentOptions,
    tonals: tonals,
    timerCard: timerCard,
    onTimerCard: onTimerCard,
    onTimerCardMuted: onTimerCardMuted,
    timerCaption: timerCaption,
    timerButton: timerButton,
    onTimerButton: onTimerButton,
    timerBorder: timerBorder,
    fab: fab ?? this.fab,
    onFab: onFab,
    fabBorder: fabBorder,
    barBackground: barBackground,
    barBorder: barBorder,
    tabActive: tabActive ?? this.tabActive,
    tabInactive: tabInactive ?? this.tabInactive,
    tabIndicator: tabIndicator,
    primaryButton: primaryButton ?? this.primaryButton,
    secondaryButton: secondaryButton,
    softButton: softButton,
    budgetFree: budgetFree,
    danger: danger,
    onDanger: onDanger,
    success: success,
    scrim: scrim,
  );
}
