import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/themes/theme_helpers.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_colors.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/theme/tokens/token_typography.dart';

// Gece — Linear / Akiflow feel, dark by nature. The dark variant is the
// reference (`docs/design/TOKENS.md` §3, `ref/Gece.dc.html`); the light
// variant is derived.

const _structure = TokenStructure(
  checkShape: CheckShape.circle,
  checkSize: 16,
  checkRadius: 8,
  rowLayout: RowLayout.hairlineTop,
  headerLayout: HeaderLayout.compact,
  sectionLayout: SectionLayout.compact,
  tabLayout: TabLayout.flat,
  timerLayout: TimerLayout.bordered,
  budgetLayout: BudgetLayout.strip,
  buttonHeight: 32,
  buttonSmallHeight: 26,
  tabBarHeight: 78,
  fabSize: 52,
  showTaskIds: true,
  showPriorityBars: true,
  tabLabelBold: true,
  todayHeader: TodayHeaderLayout.inline,
);

const _radii = TokenRadii(
  card: 12,
  sheet: 14,
  control: 8,
  fab: 14,
  button: 8,
  chip: 6,
);

ThemeTokens _gece(Brightness brightness, TokenColors colors) => ThemeTokens(
  themeId: AppThemeId.gece,
  brightness: brightness,
  colors: colors.copyWith(tabActive: colors.text),
  typography: TokenTypography.build(
    family: 'Inter',
    monoFamily: 'JetBrains Mono',
    text: colors.text,
    secondary: colors.textSecondary,
    displaySize: 22,
    displayWeight: FontWeight.w600,
    displaySpacingEm: -0.01,
    headingSize: 16,
    bodySize: 14,
    strongWeight: FontWeight.w500,
    metaSize: 12,
    captionSize: 11,
    labelSize: 12,
    labelSpacingEm: 0,
    labelColor: colors.textSecondary,
    timerSize: 16,
  ),
  radii: _radii,
  structure: _structure,
  projectPalette: brightness == Brightness.light
      ? projectPaletteLight
      : projectPaletteDark,
  fabShadow: [
    BoxShadow(
      color: rgba(0x000000, brightness == Brightness.dark ? 0.5 : 0.18),
      blurRadius: 30,
      offset: const Offset(0, 10),
    ),
  ],
);

TokenColors _dark() {
  final ink = rgb(0x0D0E11);
  return TokenColors.build(
    ink: ink,
    background: ink,
    surface: rgb(0x16181D),
    surfaceMuted: rgb(0x121418),
    text: rgb(0xE8E9ED),
    textSecondary: rgb(0x8B8F99),
    textFaint: rgb(0x6B6F79),
    textGhost: rgb(0x5E626C),
    divider: rgb(0x23262D),
    dividerRow: rgb(0x1C1F25),
    controlBorder: rgb(0x2A2D35),
    checkboxBorder: rgb(0x4A4E58),
    accentOptions: [rgb(0x8A8FFF), rgb(0x4CC38A), rgb(0xF2A65A), rgb(0xE5E7EB)],
    tonals: [
      TonalColor(
        background: rgb(0x23264F),
        solid: rgb(0x8A8FFF),
        text: rgb(0xC5C8FF),
        muted: rgb(0xA7ABFF),
      ),
      TonalColor(
        background: rgb(0x143528),
        solid: rgb(0x4CC38A),
        text: rgb(0x9BE8C4),
        muted: rgb(0x78D6A9),
      ),
      TonalColor(
        background: rgb(0x40290F),
        solid: rgb(0xF2A65A),
        text: rgb(0xFAD3A8),
        muted: rgb(0xF2BB80),
      ),
      TonalColor(
        background: rgb(0x2A2D35),
        solid: rgb(0xE5E7EB),
        text: rgb(0xE8E9ED),
        muted: rgb(0xC9CBD1),
      ),
    ],
    timerCard: rgb(0x16181D),
    onTimerCard: rgb(0xE8E9ED),
    onTimerCardMuted: rgb(0x8B8F99),
    timerCaption: rgb(0x8B8F99),
    timerButton: rgb(0x1C1F25),
    onTimerButton: rgb(0xE8E9ED),
    timerBorder: rgb(0x2A2D35),
    fab: rgb(0x8A8FFF),
    onFab: ink,
    fabBorder: null,
    barBackground: ink,
    barBorder: rgb(0x1C1F25),
    tabActive: rgb(0xE8E9ED),
    tabInactive: rgb(0x8B8F99),
    tabIndicator: null,
    budgetFree: rgb(0x23262D),
    danger: rgb(0xF97066),
    onDanger: rgb(0x1A0705),
    success: rgb(0x4CC38A),
    scrim: rgba(0x000000, 0.65),
    primaryButton: (_) => ButtonColors(
      fill: rgb(0x16181D),
      foreground: rgb(0xE8E9ED),
      border: rgb(0x2A2D35),
    ),
    secondaryButton: ButtonColors(
      fill: rgb(0x16181D),
      foreground: rgb(0xE8E9ED),
      border: rgb(0x2A2D35),
    ),
    softButton: ButtonColors(fill: clear, foreground: rgb(0x8B8F99)),
  );
}

TokenColors _light() {
  final ink = rgb(0x17181C);
  return TokenColors.build(
    ink: ink,
    background: rgb(0xFAFAFB),
    surface: rgb(0xFFFFFF),
    surfaceMuted: rgb(0xF3F3F6),
    text: ink,
    textSecondary: rgb(0x5E6270),
    textFaint: rgb(0x8A8E9A),
    textGhost: rgb(0xA9ACB6),
    divider: rgb(0xE3E4E9),
    dividerRow: rgb(0xECEDF1),
    controlBorder: rgb(0xD9DBE2),
    checkboxBorder: rgb(0xB6B9C4),
    accentOptions: [rgb(0x5B5FEF), rgb(0x1F9D68), rgb(0xD9822B), rgb(0x3A3D45)],
    tonals: [
      TonalColor(
        background: rgb(0xE9EAFD),
        solid: rgb(0x5B5FEF),
        text: rgb(0x2D31A8),
        muted: rgb(0x4A4EC9),
      ),
      TonalColor(
        background: rgb(0xDDF3E8),
        solid: rgb(0x1F9D68),
        text: rgb(0x0F5C3C),
        muted: rgb(0x1A7A52),
      ),
      TonalColor(
        background: rgb(0xFCEBD6),
        solid: rgb(0xD9822B),
        text: rgb(0x7A4510),
        muted: rgb(0x9A5A1A),
      ),
      TonalColor(
        background: rgb(0xECEDF1),
        solid: rgb(0x3A3D45),
        text: rgb(0x17181C),
        muted: rgb(0x5E6270),
      ),
    ],
    timerCard: rgb(0xFFFFFF),
    onTimerCard: ink,
    onTimerCardMuted: rgb(0x5E6270),
    timerCaption: rgb(0x5E6270),
    timerButton: rgb(0xF3F3F6),
    onTimerButton: ink,
    timerBorder: rgb(0xD9DBE2),
    fab: rgb(0x5B5FEF),
    onFab: rgb(0xFFFFFF),
    fabBorder: null,
    barBackground: rgb(0xFAFAFB),
    barBorder: rgb(0xE3E4E9),
    tabActive: ink,
    tabInactive: rgb(0x5E6270),
    tabIndicator: null,
    budgetFree: rgb(0xE3E4E9),
    danger: rgb(0xC62828),
    onDanger: rgb(0xFFFFFF),
    success: rgb(0x1A7A52),
    scrim: rgba(0x17181C, 0.4),
    primaryButton: (_) => ButtonColors(
      fill: rgb(0xFFFFFF),
      foreground: ink,
      border: rgb(0xD9DBE2),
    ),
    secondaryButton: ButtonColors(
      fill: rgb(0xFFFFFF),
      foreground: ink,
      border: rgb(0xD9DBE2),
    ),
    softButton: ButtonColors(fill: clear, foreground: rgb(0x5E6270)),
  );
}

/// Gece, light variant (derived).
final ThemeTokens geceLight = _gece(Brightness.light, _light());

/// Gece, dark variant (the reference).
final ThemeTokens geceDark = _gece(Brightness.dark, _dark());
