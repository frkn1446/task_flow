import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/themes/theme_helpers.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_colors.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/theme/tokens/token_typography.dart';

// Sade — Things feel, the default theme. Light values are taken one to one
// from `docs/design/TOKENS.md` (§1) and `docs/design/ref/Sade.dc.html`;
// the dark variant is derived with its own surface tones (DESIGN §6 rule 5).

const _structure = TokenStructure(
  checkShape: CheckShape.circle,
  checkSize: 22,
  checkRadius: 11,
  rowLayout: RowLayout.hairline,
  headerLayout: HeaderLayout.dot,
  sectionLayout: SectionLayout.uppercase,
  tabLayout: TabLayout.flat,
  timerLayout: TimerLayout.darkCard,
  budgetLayout: BudgetLayout.segmentedBar,
  buttonHeight: 38,
  buttonSmallHeight: 30,
  tabBarHeight: 80,
  fabSize: 56,
);

const _radii = TokenRadii(
  card: 16,
  sheet: 20,
  control: 12,
  fab: 18,
  button: 999,
);

ThemeTokens _sade(Brightness brightness, TokenColors colors) => ThemeTokens(
  themeId: AppThemeId.sade,
  brightness: brightness,
  colors: colors.copyWith(tabActive: colors.accentText),
  typography: TokenTypography.build(
    family: 'Inter',
    text: colors.text,
    secondary: colors.textSecondary,
  ),
  radii: _radii,
  structure: _structure,
  projectPalette: brightness == Brightness.light
      ? projectPaletteLight
      : projectPaletteDark,
  // Only the add button casts a shadow (TOKENS §1).
  fabShadow: brightness == Brightness.light
      ? [
          BoxShadow(
            color: rgba(0x111318, 0.18),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ]
      : const [],
);

TokenColors _light() {
  final ink = rgb(0x111318);
  return TokenColors.build(
    ink: ink,
    background: rgb(0xFFFFFF),
    surface: rgb(0xFFFFFF),
    surfaceMuted: rgb(0xF3F4F6),
    text: ink,
    textSecondary: rgb(0x6B7280),
    textFaint: rgb(0x9AA0A9),
    textGhost: rgb(0xB3B8C0),
    divider: rgb(0xECEDF0),
    dividerRow: rgb(0xF1F2F4),
    controlBorder: rgb(0xE3E5E8),
    checkboxBorder: rgb(0xC9CDD3),
    accentOptions: [rgb(0x3B6FF5), rgb(0x0F766E), rgb(0x7C3AED), rgb(0xC2410C)],
    tonals: [
      TonalColor(
        background: rgb(0xE8EEFD),
        solid: rgb(0x3B6FF5),
        text: rgb(0x1E3A9E),
        muted: rgb(0x3A56B4),
      ),
      TonalColor(
        background: rgb(0xDDF3F0),
        solid: rgb(0x0F766E),
        text: rgb(0x0B4F4A),
        muted: rgb(0x1B6B64),
      ),
      TonalColor(
        background: rgb(0xEFE7FD),
        solid: rgb(0x7C3AED),
        text: rgb(0x4B1FA3),
        muted: rgb(0x6B3FC0),
      ),
      TonalColor(
        background: rgb(0xFCE9DE),
        solid: rgb(0xC2410C),
        text: rgb(0x7A2A08),
        muted: rgb(0x9A4116),
      ),
    ],
    timerCard: ink,
    onTimerCard: rgb(0xFFFFFF),
    onTimerCardMuted: rgb(0xA7ABB4),
    timerCaption: rgb(0xA7ABB4),
    timerButton: rgb(0xFFFFFF),
    onTimerButton: ink,
    timerBorder: null,
    fab: ink,
    onFab: rgb(0xFFFFFF),
    fabBorder: null,
    barBackground: rgb(0xFFFFFF),
    barBorder: rgb(0xECEDF0),
    tabActive: rgb(0x3B6FF5), // replaced by the derived accent text
    tabInactive: rgb(0x6B7280),
    tabIndicator: null,
    budgetFree: rgb(0xECEDF0),
    danger: rgb(0xC62828),
    onDanger: rgb(0xFFFFFF),
    success: rgb(0x16803C),
    scrim: rgba(0x111318, 0.4),
    primaryButton: (accent) =>
        ButtonColors(fill: accent.strong, foreground: accent.onStrong),
    secondaryButton: ButtonColors(
      fill: rgb(0xFFFFFF),
      foreground: ink,
      border: rgb(0xE3E5E8),
    ),
    softButton: ButtonColors(fill: rgb(0xF3F4F6), foreground: rgb(0x4B5160)),
  );
}

TokenColors _dark() {
  final ink = rgb(0x0E0F12);
  return TokenColors.build(
    ink: ink,
    background: ink,
    surface: rgb(0x16181D),
    surfaceMuted: rgb(0x1F2227),
    text: rgb(0xF2F3F5),
    textSecondary: rgb(0x9AA0A9),
    textFaint: rgb(0x6B717B),
    textGhost: rgb(0x4F545D),
    divider: rgb(0x23262C),
    dividerRow: rgb(0x1B1D22),
    controlBorder: rgb(0x2E3238),
    checkboxBorder: rgb(0x4F545D),
    accentOptions: [rgb(0x6B93FF), rgb(0x2DD4BF), rgb(0xA78BFA), rgb(0xFB923C)],
    tonals: [
      TonalColor(
        background: rgb(0x1B2547),
        solid: rgb(0x6B93FF),
        text: rgb(0xB9CAFF),
        muted: rgb(0x9DB3F5),
      ),
      TonalColor(
        background: rgb(0x12332F),
        solid: rgb(0x2DD4BF),
        text: rgb(0x8FE9DB),
        muted: rgb(0x6FD3C3),
      ),
      TonalColor(
        background: rgb(0x2B2347),
        solid: rgb(0xA78BFA),
        text: rgb(0xD3C6FD),
        muted: rgb(0xB9A7F7),
      ),
      TonalColor(
        background: rgb(0x3A2616),
        solid: rgb(0xFB923C),
        text: rgb(0xFFCFA3),
        muted: rgb(0xF2B07A),
      ),
    ],
    timerCard: rgb(0x23262D),
    onTimerCard: rgb(0xFFFFFF),
    onTimerCardMuted: rgb(0xA7ABB4),
    timerCaption: rgb(0xA7ABB4),
    timerButton: rgb(0xF2F3F5),
    onTimerButton: ink,
    timerBorder: null,
    fab: rgb(0xF2F3F5),
    onFab: ink,
    fabBorder: null,
    barBackground: ink,
    barBorder: rgb(0x23262C),
    tabActive: rgb(0x6B93FF),
    tabInactive: rgb(0x9AA0A9),
    tabIndicator: null,
    budgetFree: rgb(0x23262C),
    danger: rgb(0xF97066),
    onDanger: rgb(0x1A0705),
    success: rgb(0x4ADE80),
    scrim: rgba(0x000000, 0.6),
    primaryButton: (accent) =>
        ButtonColors(fill: accent.strong, foreground: accent.onStrong),
    secondaryButton: ButtonColors(
      fill: rgb(0x16181D),
      foreground: rgb(0xF2F3F5),
      border: rgb(0x2E3238),
    ),
    softButton: ButtonColors(fill: rgb(0x1F2227), foreground: rgb(0xB8BDC6)),
  );
}

/// Sade, light variant.
final ThemeTokens sadeLight = _sade(Brightness.light, _light());

/// Sade, dark variant.
final ThemeTokens sadeDark = _sade(Brightness.dark, _dark());
