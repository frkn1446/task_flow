import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/themes/theme_helpers.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_colors.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/theme/tokens/token_typography.dart';

// Belge — Notion feel. Light values from `docs/design/TOKENS.md` (§2) and
// `docs/design/ref/Belge.dc.html`; the dark variant is derived.

const _structure = TokenStructure(
  checkShape: CheckShape.square,
  checkSize: 16,
  checkRadius: 3,
  rowLayout: RowLayout.plain,
  headerLayout: HeaderLayout.collapsible,
  sectionLayout: SectionLayout.heading,
  tabLayout: TabLayout.flat,
  timerLayout: TimerLayout.note,
  budgetLayout: BudgetLayout.properties,
  buttonHeight: 30,
  buttonSmallHeight: 26,
  tabBarHeight: 78,
  fabSize: 52,
  tabLabelBold: true,
  rowIndent: 18,
);

const _radii = TokenRadii(
  card: 6,
  sheet: 12,
  control: 6,
  fab: 10,
  button: 6,
  chip: 4,
);

ThemeTokens _belge(Brightness brightness, TokenColors colors) => ThemeTokens(
  themeId: AppThemeId.belge,
  brightness: brightness,
  colors: colors.copyWith(tabActive: colors.text),
  typography: TokenTypography.build(
    family: 'Inter',
    text: colors.text,
    secondary: colors.textSecondary,
    displaySize: 32,
    displaySpacingEm: -0.01,
    metaSize: 14,
    metaWeight: FontWeight.w400,
    labelSize: 12,
    labelWeight: FontWeight.w500,
    labelSpacingEm: 0,
    timerSize: 15,
  ),
  radii: _radii,
  structure: _structure,
  projectPalette: brightness == Brightness.light
      ? projectPaletteLight
      : projectPaletteDark,
  fabShadow: brightness == Brightness.light
      ? [
          BoxShadow(
            color: rgba(0x0F0F0F, 0.10),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ]
      : const [],
);

TokenColors _light() {
  final ink = rgb(0x37352F);
  return TokenColors.build(
    ink: ink,
    background: rgb(0xFFFFFF),
    surface: rgb(0xFFFFFF),
    surfaceMuted: rgb(0xF7F6F3),
    text: ink,
    textSecondary: rgb(0x6F6E69),
    textFaint: rgb(0x9B9A97),
    textGhost: rgb(0xB4B4B0),
    divider: rgb(0xE9E9E7),
    dividerRow: rgb(0xEDEDEC),
    controlBorder: rgb(0xE9E9E7),
    checkboxBorder: rgb(0xC7C6C3),
    accentOptions: [rgb(0x2383E2), rgb(0x37352F), rgb(0xD9730D), rgb(0x448361)],
    tonals: [
      TonalColor(
        background: rgb(0xDBEDDB),
        solid: rgb(0x448361),
        text: rgb(0x1C3829),
        muted: rgb(0x2F5B45),
      ),
      TonalColor(
        background: rgb(0xFBE4E4),
        solid: rgb(0xD44C47),
        text: rgb(0x5D1715),
        muted: rgb(0x8A3330),
      ),
      TonalColor(
        background: rgb(0xE7F3F8),
        solid: rgb(0x337EA9),
        text: rgb(0x183347),
        muted: rgb(0x2E5A73),
      ),
      TonalColor(
        background: rgb(0xFDECC8),
        solid: rgb(0xCB912F),
        text: rgb(0x402C1B),
        muted: rgb(0x6B4A1E),
      ),
    ],
    timerCard: rgb(0xF7F6F3),
    onTimerCard: ink,
    onTimerCardMuted: rgb(0x6F6E69),
    timerCaption: rgb(0x6F6E69),
    timerButton: rgb(0xFFFFFF),
    onTimerButton: ink,
    timerBorder: rgb(0xE9E9E7),
    fab: rgb(0xFFFFFF),
    onFab: ink,
    fabBorder: rgb(0xE9E9E7),
    barBackground: rgb(0xFBFBFA),
    barBorder: rgb(0xEDEDEC),
    tabActive: ink,
    tabInactive: rgb(0x6F6E69),
    tabIndicator: null,
    budgetFree: rgb(0xE9E9E7),
    danger: rgb(0xC62828),
    onDanger: rgb(0xFFFFFF),
    success: rgb(0x2F7D4F),
    scrim: rgba(0x0F0F0F, 0.4),
    primaryButton: (_) => ButtonColors(
      fill: rgb(0xFFFFFF),
      foreground: ink,
      border: rgb(0xE9E9E7),
    ),
    secondaryButton: ButtonColors(fill: rgb(0xF1F1EF), foreground: ink),
    softButton: ButtonColors(fill: clear, foreground: rgb(0x6F6E69)),
  );
}

TokenColors _dark() {
  final ink = rgb(0x191919);
  return TokenColors.build(
    ink: ink,
    background: ink,
    surface: rgb(0x202020),
    surfaceMuted: rgb(0x2B2B2B),
    text: rgb(0xEBEBEA),
    textSecondary: rgb(0x9B9B98),
    textFaint: rgb(0x6F6E69),
    textGhost: rgb(0x5A5A57),
    divider: rgb(0x2F2F2F),
    dividerRow: rgb(0x2A2A2A),
    controlBorder: rgb(0x3A3A3A),
    checkboxBorder: rgb(0x5A5A57),
    accentOptions: [rgb(0x529CCA), rgb(0xEBEBEA), rgb(0xE19A4A), rgb(0x5CA880)],
    tonals: [
      TonalColor(
        background: rgb(0x1F3A2B),
        solid: rgb(0x5CA880),
        text: rgb(0x9BDBB5),
        muted: rgb(0x7FC59B),
      ),
      TonalColor(
        background: rgb(0x4A2326),
        solid: rgb(0xE5736E),
        text: rgb(0xF7B0AC),
        muted: rgb(0xE59995),
      ),
      TonalColor(
        background: rgb(0x1E3A4D),
        solid: rgb(0x529CCA),
        text: rgb(0x9CCDEA),
        muted: rgb(0x7FB6DA),
      ),
      TonalColor(
        background: rgb(0x4A3A1C),
        solid: rgb(0xE0B04A),
        text: rgb(0xF0D08A),
        muted: rgb(0xD9BB6A),
      ),
    ],
    timerCard: rgb(0x2B2B2B),
    onTimerCard: rgb(0xEBEBEA),
    onTimerCardMuted: rgb(0x9B9B98),
    timerCaption: rgb(0x9B9B98),
    timerButton: rgb(0x202020),
    onTimerButton: rgb(0xEBEBEA),
    timerBorder: rgb(0x3A3A3A),
    fab: rgb(0x252525),
    onFab: rgb(0xEBEBEA),
    fabBorder: rgb(0x3A3A3A),
    barBackground: rgb(0x1F1F1F),
    barBorder: rgb(0x2A2A2A),
    tabActive: rgb(0xEBEBEA),
    tabInactive: rgb(0x9B9B98),
    tabIndicator: null,
    budgetFree: rgb(0x3A3A3A),
    danger: rgb(0xF28B82),
    onDanger: rgb(0x1A0705),
    success: rgb(0x7FC59B),
    scrim: rgba(0x000000, 0.6),
    primaryButton: (_) => ButtonColors(
      fill: rgb(0x202020),
      foreground: rgb(0xEBEBEA),
      border: rgb(0x3A3A3A),
    ),
    secondaryButton: ButtonColors(
      fill: rgb(0x2B2B2B),
      foreground: rgb(0xEBEBEA),
    ),
    softButton: ButtonColors(fill: clear, foreground: rgb(0x9B9B98)),
  );
}

/// Belge, light variant.
final ThemeTokens belgeLight = _belge(Brightness.light, _light());

/// Belge, dark variant.
final ThemeTokens belgeDark = _belge(Brightness.dark, _dark());
