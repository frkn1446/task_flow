import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/themes/theme_helpers.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_colors.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/theme/tokens/token_typography.dart';

// Pastel — modern pastel. Light values from `docs/design/TOKENS.md` (§5) and
// `docs/design/ref/Pastel.dc.html`; the dark variant is derived.

const _structure = TokenStructure(
  checkShape: CheckShape.circle,
  checkSize: 20,
  checkRadius: 10,
  rowLayout: RowLayout.card,
  headerLayout: HeaderLayout.card,
  sectionLayout: SectionLayout.heading,
  tabLayout: TabLayout.roundedTop,
  timerLayout: TimerLayout.tonal,
  budgetLayout: BudgetLayout.ring,
  buttonHeight: 46,
  buttonSmallHeight: 30,
  tabBarHeight: 82,
  fabSize: 56,
  todayHeader: TodayHeaderLayout.greeting,
);

const _radii = TokenRadii(
  card: 22,
  sheet: 26,
  control: 14,
  fab: 20,
  button: 16,
);

ThemeTokens _pastel(Brightness brightness, TokenColors colors) {
  final light = brightness == Brightness.light;
  return ThemeTokens(
    themeId: AppThemeId.pastel,
    brightness: brightness,
    colors: colors.copyWith(tabActive: colors.accentText),
    typography: TokenTypography.build(
      family: 'Plus Jakarta Sans',
      text: colors.text,
      secondary: colors.textSecondary,
      displaySize: 26,
      displayWeight: FontWeight.w800,
      headingWeight: FontWeight.w800,
      bodySize: 14,
      bodyWeight: FontWeight.w700,
      strongWeight: FontWeight.w700,
      metaWeight: FontWeight.w600,
      labelSize: 14,
      labelWeight: FontWeight.w800,
      labelSpacingEm: 0,
      labelColor: colors.text,
      timerSize: 24,
      timerWeight: FontWeight.w800,
    ),
    radii: _radii,
    structure: _structure,
    borders: const TokenBorders(control: 2),
    projectPalette: light ? projectPaletteLight : projectPaletteDark,
    listStyle: ListStyle.card,
    cardShadow: light
        ? [
            BoxShadow(
              color: rgba(0x5B47C2, 0.06),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ]
        : const [],
    fabShadow: light
        ? [
            BoxShadow(
              color: rgba(0x24212F, 0.22),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ]
        : const [],
    tabBarShadow: light
        ? [
            BoxShadow(
              color: rgba(0x5B47C2, 0.06),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ]
        : const [],
  );
}

TokenColors _light() {
  final ink = rgb(0x24212F);
  return TokenColors.build(
    ink: ink,
    background: rgb(0xF6F3FA),
    surface: rgb(0xFFFFFF),
    surfaceMuted: rgb(0xF1EEF6),
    text: ink,
    textSecondary: rgb(0x6C6880),
    textFaint: rgb(0xA7A2B6),
    textGhost: rgb(0xA7A2B6),
    divider: rgb(0xEFEAF8),
    dividerRow: rgb(0xEFEAF8),
    controlBorder: rgb(0xE3DEF0),
    checkboxBorder: rgb(0xCFC8DE),
    accentOptions: [rgb(0x7A5AF8), rgb(0xE06A93), rgb(0x2E9E83), rgb(0xE0844A)],
    tonals: [
      TonalColor(
        background: rgb(0xE7E0F8),
        solid: rgb(0x5B47C2),
        text: rgb(0x3A2C8F),
        muted: rgb(0x5B47C2),
      ),
      TonalColor(
        background: rgb(0xDDF2E8),
        solid: rgb(0x2E9E73),
        text: rgb(0x1E5C44),
        muted: rgb(0x2E6B52),
      ),
      TonalColor(
        background: rgb(0xFDE5D6),
        solid: rgb(0xB5532A),
        text: rgb(0x6B2E14),
        muted: rgb(0x8A4422),
      ),
      TonalColor(
        background: rgb(0xE3EAFE),
        solid: rgb(0x3E5BD9),
        text: rgb(0x243C9E),
        muted: rgb(0x3E5BD9),
      ),
    ],
    timerCard: rgb(0xE7E0F8),
    onTimerCard: ink,
    onTimerCardMuted: rgb(0x5B47C2),
    timerCaption: rgb(0x5B47C2),
    timerButton: rgb(0xFFFFFF),
    onTimerButton: rgb(0x3A2C8F),
    timerBorder: null,
    fab: ink,
    onFab: rgb(0xFFFFFF),
    fabBorder: null,
    barBackground: rgb(0xFFFFFF),
    barBorder: null,
    tabActive: rgb(0x7A5AF8),
    tabInactive: rgb(0x6C6880),
    tabIndicator: rgb(0xEEE8FC),
    budgetFree: rgb(0xEFEAF8),
    danger: rgb(0xC62828),
    onDanger: rgb(0xFFFFFF),
    success: rgb(0x2E9E73),
    scrim: rgba(0x24212F, 0.4),
    primaryButton: (accent) =>
        ButtonColors(fill: accent.strong, foreground: accent.onStrong),
    secondaryButton: ButtonColors(fill: ink, foreground: rgb(0xFFFFFF)),
    softButton: ButtonColors(fill: rgb(0xF1EEF6), foreground: rgb(0x4A4658)),
  );
}

TokenColors _dark() {
  final ink = rgb(0x17141F);
  return TokenColors.build(
    ink: ink,
    background: ink,
    surface: rgb(0x211D2C),
    surfaceMuted: rgb(0x2A2536),
    text: rgb(0xF1EEF8),
    textSecondary: rgb(0xA9A3BD),
    textFaint: rgb(0x7A7490),
    textGhost: rgb(0x7A7490),
    divider: rgb(0x2D2842),
    dividerRow: rgb(0x2D2842),
    controlBorder: rgb(0x3A3452),
    checkboxBorder: rgb(0x5A5470),
    accentOptions: [rgb(0xA58BFF), rgb(0xF08CB0), rgb(0x4FC9A6), rgb(0xF2A06B)],
    tonals: [
      TonalColor(
        background: rgb(0x2D2547),
        solid: rgb(0xA58BFF),
        text: rgb(0xD8CCFF),
        muted: rgb(0xBBA9FF),
      ),
      TonalColor(
        background: rgb(0x17352B),
        solid: rgb(0x4FC9A6),
        text: rgb(0x9BE3CB),
        muted: rgb(0x78D3B7),
      ),
      TonalColor(
        background: rgb(0x3F2619),
        solid: rgb(0xF2A06B),
        text: rgb(0xFFD2B5),
        muted: rgb(0xF2B88F),
      ),
      TonalColor(
        background: rgb(0x1F2A52),
        solid: rgb(0x7F9BFF),
        text: rgb(0xC2D0FF),
        muted: rgb(0xA3B7FF),
      ),
    ],
    timerCard: rgb(0x2D2547),
    onTimerCard: rgb(0xF1EEF8),
    onTimerCardMuted: rgb(0xBBA9FF),
    timerCaption: rgb(0xBBA9FF),
    timerButton: rgb(0xF1EEF8),
    onTimerButton: rgb(0x2D2547),
    timerBorder: null,
    fab: rgb(0xF1EEF8),
    onFab: ink,
    fabBorder: null,
    barBackground: rgb(0x211D2C),
    barBorder: null,
    tabActive: rgb(0xA58BFF),
    tabInactive: rgb(0xA9A3BD),
    tabIndicator: rgb(0x2F2750),
    budgetFree: rgb(0x2D2842),
    danger: rgb(0xF97066),
    onDanger: rgb(0x1A0705),
    success: rgb(0x4FC9A6),
    scrim: rgba(0x000000, 0.6),
    primaryButton: (accent) =>
        ButtonColors(fill: accent.strong, foreground: accent.onStrong),
    secondaryButton: ButtonColors(fill: rgb(0xF1EEF8), foreground: ink),
    softButton: ButtonColors(fill: rgb(0x2A2536), foreground: rgb(0xCFC9E0)),
  );
}

/// Pastel, light variant.
final ThemeTokens pastelLight = _pastel(Brightness.light, _light());

/// Pastel, dark variant.
final ThemeTokens pastelDark = _pastel(Brightness.dark, _dark());
