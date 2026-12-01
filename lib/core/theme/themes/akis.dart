import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/themes/theme_helpers.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_colors.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/theme/tokens/token_typography.dart';

// Akış — Structured feel. Light values from `docs/design/TOKENS.md` (§4) and
// `docs/design/ref/Akis.dc.html`; the dark variant is derived.

const _structure = TokenStructure(
  checkShape: CheckShape.circle,
  checkSize: 30,
  checkRadius: 15,
  rowLayout: RowLayout.capsule,
  headerLayout: HeaderLayout.dot,
  sectionLayout: SectionLayout.muted,
  tabLayout: TabLayout.floating,
  timerLayout: TimerLayout.card,
  budgetLayout: BudgetLayout.barLine,
  buttonHeight: 38,
  buttonSmallHeight: 30,
  tabBarHeight: 64,
  fabSize: 56,
);

const _radii = TokenRadii(
  card: 16,
  sheet: 22,
  control: 12,
  fab: 28,
  button: 999,
);

ThemeTokens _akis(Brightness brightness, TokenColors colors) {
  final light = brightness == Brightness.light;
  return ThemeTokens(
    themeId: AppThemeId.akis,
    brightness: brightness,
    colors: colors.copyWith(tabActive: colors.accentText),
    typography: TokenTypography.build(
      family: 'Manrope',
      text: colors.text,
      secondary: colors.textSecondary,
      displaySize: 26,
      displayWeight: FontWeight.w800,
      headingWeight: FontWeight.w800,
      bodyWeight: FontWeight.w700,
      strongWeight: FontWeight.w700,
      metaSize: 12,
      metaWeight: FontWeight.w600,
      labelSize: 11,
      labelWeight: FontWeight.w800,
      labelSpacingEm: 0.04,
      timerSize: 18,
      timerWeight: FontWeight.w800,
    ),
    radii: _radii,
    structure: _structure,
    borders: const TokenBorders(control: 2),
    projectPalette: light ? projectPaletteLight : projectPaletteDark,
    listStyle: ListStyle.capsule,
    cardShadow: light
        ? [
            BoxShadow(
              color: rgba(0x1D1B20, 0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ]
        : const [],
    fabShadow: light
        ? [
            BoxShadow(
              color: rgba(0x1D1B20, 0.18),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ]
        : const [],
    tabBarShadow: light
        ? [
            BoxShadow(
              color: rgba(0x1D1B20, 0.08),
              blurRadius: 24,
              offset: const Offset(0, 6),
            ),
          ]
        : const [],
  );
}

TokenColors _light() {
  final ink = rgb(0x1D1B20);
  return TokenColors.build(
    ink: ink,
    background: rgb(0xFBFAF8),
    surface: rgb(0xFFFFFF),
    surfaceMuted: rgb(0xEFECE8),
    text: ink,
    textSecondary: rgb(0x6E6A72),
    textFaint: rgb(0xA9A4AD),
    textGhost: rgb(0xA9A4AD),
    divider: rgb(0xE4E0DB),
    dividerRow: rgb(0xEFECE8),
    controlBorder: rgb(0xE4E0DB),
    checkboxBorder: rgb(0xCFC9C2),
    accentOptions: [rgb(0xF0603E), rgb(0x5B7CFA), rgb(0x1F8A5E), rgb(0x1D1B20)],
    // Timeline capsules: blue (solid), coral, green, amber.
    tonals: [
      TonalColor(
        background: rgb(0x5B7CFA),
        solid: rgb(0x5B7CFA),
        text: rgb(0xFFFFFF),
        muted: rgb(0xE8EDFF),
      ),
      TonalColor(
        background: rgb(0xF4D9CF),
        solid: rgb(0xF0603E),
        text: rgb(0x9A422C),
        muted: rgb(0x9A422C),
      ),
      TonalColor(
        background: rgb(0xCDEFE0),
        solid: rgb(0x1F8A5E),
        text: rgb(0x176B49),
        muted: rgb(0x176B49),
      ),
      TonalColor(
        background: rgb(0xFBE7B8),
        solid: rgb(0x9A6A06),
        text: rgb(0x7A5300),
        muted: rgb(0x7A5300),
      ),
    ],
    timerCard: rgb(0xFFFFFF),
    onTimerCard: ink,
    onTimerCardMuted: rgb(0x6E6A72),
    timerCaption: rgb(0x3E5BD9),
    timerButton: rgb(0xEEF1FF),
    onTimerButton: rgb(0x3E5BD9),
    timerBorder: null,
    fab: rgb(0xF0603E),
    onFab: rgb(0xFFFFFF),
    fabBorder: null,
    barBackground: rgb(0xFFFFFF),
    barBorder: null,
    tabActive: rgb(0xF0603E),
    tabInactive: rgb(0x6E6A72),
    tabIndicator: null,
    budgetFree: rgb(0xEFECE8),
    danger: rgb(0xC62828),
    onDanger: rgb(0xFFFFFF),
    success: rgb(0x1F8A5E),
    scrim: rgba(0x1D1B20, 0.4),
    primaryButton: (_) => ButtonColors(fill: ink, foreground: rgb(0xFFFFFF)),
    secondaryButton: ButtonColors(fill: ink, foreground: rgb(0xFFFFFF)),
    softButton: ButtonColors(fill: rgb(0xEFECE8), foreground: rgb(0x4A464E)),
  );
}

TokenColors _dark() {
  final ink = rgb(0x151317);
  return TokenColors.build(
    ink: ink,
    background: ink,
    surface: rgb(0x1F1D22),
    surfaceMuted: rgb(0x2A272D),
    text: rgb(0xF2EFF4),
    textSecondary: rgb(0xA8A3AE),
    textFaint: rgb(0x6F6A75),
    textGhost: rgb(0x6F6A75),
    divider: rgb(0x3A363E),
    dividerRow: rgb(0x2A272D),
    controlBorder: rgb(0x3A363E),
    checkboxBorder: rgb(0x5A555F),
    accentOptions: [rgb(0xFF7A59), rgb(0x7F9BFF), rgb(0x3DBE8B), rgb(0xF2EFF4)],
    tonals: [
      TonalColor(
        background: rgb(0x6F8CFF),
        solid: rgb(0x6F8CFF),
        text: rgb(0x0F1530),
        muted: rgb(0x1B2550),
      ),
      TonalColor(
        background: rgb(0x4A2B24),
        solid: rgb(0xFF7A59),
        text: rgb(0xFFB09C),
        muted: rgb(0xFFB09C),
      ),
      TonalColor(
        background: rgb(0x1F3D31),
        solid: rgb(0x3DBE8B),
        text: rgb(0x6EDDAA),
        muted: rgb(0x6EDDAA),
      ),
      TonalColor(
        background: rgb(0x4B3A12),
        solid: rgb(0xE0B040),
        text: rgb(0xF0C566),
        muted: rgb(0xF0C566),
      ),
    ],
    timerCard: rgb(0x1F1D22),
    onTimerCard: rgb(0xF2EFF4),
    onTimerCardMuted: rgb(0xA8A3AE),
    timerCaption: rgb(0x9DB3FF),
    timerButton: rgb(0x262B45),
    onTimerButton: rgb(0xB9C8FF),
    timerBorder: null,
    fab: rgb(0xFF7A59),
    onFab: ink,
    fabBorder: null,
    barBackground: rgb(0x1F1D22),
    barBorder: null,
    tabActive: rgb(0xFF7A59),
    tabInactive: rgb(0xA8A3AE),
    tabIndicator: null,
    budgetFree: rgb(0x2A272D),
    danger: rgb(0xF97066),
    onDanger: rgb(0x1A0705),
    success: rgb(0x3DBE8B),
    scrim: rgba(0x000000, 0.6),
    primaryButton: (_) => ButtonColors(fill: rgb(0xF2EFF4), foreground: ink),
    secondaryButton: ButtonColors(fill: rgb(0xF2EFF4), foreground: ink),
    softButton: ButtonColors(fill: rgb(0x2A272D), foreground: rgb(0xD0CBD6)),
  );
}

/// Akış, light variant.
final ThemeTokens akisLight = _akis(Brightness.light, _light());

/// Akış, dark variant.
final ThemeTokens akisDark = _akis(Brightness.dark, _dark());
