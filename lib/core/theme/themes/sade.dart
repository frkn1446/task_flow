import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/app_theme_id.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_colors.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/theme/tokens/token_typography.dart';

/// Sade — Things feel, the default theme. Light values are taken one to one
/// from `docs/design/TOKENS.md` (§1) and `docs/design/ref/Sade.dc.html`;
/// the dark variant is derived with its own surface tones (DESIGN §6 rule 5)
/// and is subject to auditor review in ROADMAP 0.4.1.
const _projectPalette = [
  Color(0xFF3B6FF5),
  Color(0xFF0F766E),
  Color(0xFF7C3AED),
  Color(0xFFC2410C),
  Color(0xFFD946A8),
  Color(0xFF4D7C0F),
  Color(0xFF0E7490),
  Color(0xFFB45309),
];

const _sadeLightColors = TokenColors(
  background: Color(0xFFFFFFFF),
  surface: Color(0xFFFFFFFF),
  surfaceMuted: Color(0xFFF3F4F6),
  text: Color(0xFF111318),
  textSecondary: Color(0xFF6B7280),
  textFaint: Color(0xFF9AA0A9),
  textGhost: Color(0xFFB3B8C0),
  divider: Color(0xFFECEDF0),
  dividerRow: Color(0xFFF1F2F4),
  controlBorder: Color(0xFFE3E5E8),
  checkboxBorder: Color(0xFFC9CDD3),
  accent: Color(0xFF3B6FF5),
  onAccent: Color(0xFFFFFFFF),
  accentOptions: [
    Color(0xFF3B6FF5),
    Color(0xFF0F766E),
    Color(0xFF7C3AED),
    Color(0xFFC2410C),
  ],
  timerCard: Color(0xFF111318),
  onTimerCard: Color(0xFFFFFFFF),
  onTimerCardMuted: Color(0xFFA7ABB4),
  fab: Color(0xFF111318),
  onFab: Color(0xFFFFFFFF),
  budgetFree: Color(0xFFECEDF0),
  danger: Color(0xFFD92D20),
  onDanger: Color(0xFFFFFFFF),
  success: Color(0xFF16803C),
  scrim: Color(0x66111318),
);

const _sadeDarkColors = TokenColors(
  background: Color(0xFF0E0F12),
  surface: Color(0xFF16181D),
  surfaceMuted: Color(0xFF1F2227),
  text: Color(0xFFF2F3F5),
  textSecondary: Color(0xFF9AA0A9),
  textFaint: Color(0xFF6B717B),
  textGhost: Color(0xFF4F545D),
  divider: Color(0xFF23262C),
  dividerRow: Color(0xFF1B1D22),
  controlBorder: Color(0xFF2E3238),
  checkboxBorder: Color(0xFF4F545D),
  accent: Color(0xFF6B93FF),
  onAccent: Color(0xFF0B1020),
  accentOptions: [
    Color(0xFF6B93FF),
    Color(0xFF2DD4BF),
    Color(0xFFA78BFA),
    Color(0xFFFB923C),
  ],
  timerCard: Color(0xFF23262D),
  onTimerCard: Color(0xFFFFFFFF),
  onTimerCardMuted: Color(0xFFA7ABB4),
  fab: Color(0xFFF2F3F5),
  onFab: Color(0xFF0E0F12),
  budgetFree: Color(0xFF23262C),
  danger: Color(0xFFF97066),
  onDanger: Color(0xFF1A0705),
  success: Color(0xFF4ADE80),
  scrim: Color(0x99000000),
);

const _sadeRadii = TokenRadii(card: 16, sheet: 20, control: 12, fab: 18);

const _sadeFabShadow = [
  BoxShadow(
    color: Color(0x2E111318), // rgba(17,19,24,.18)
    blurRadius: 24,
    offset: Offset(0, 8),
  ),
];

ThemeTokens _sade(Brightness brightness, TokenColors colors) => ThemeTokens(
  themeId: AppThemeId.sade,
  brightness: brightness,
  colors: colors,
  typography: TokenTypography.standard(
    family: 'Inter',
    text: colors.text,
    secondary: colors.textSecondary,
  ),
  radii: _sadeRadii,
  projectPalette: _projectPalette,
  // Only the add button casts a shadow (TOKENS §1).
  fabShadow: brightness == Brightness.light ? _sadeFabShadow : const [],
);

/// Sade, light variant.
final ThemeTokens sadeLight = _sade(Brightness.light, _sadeLightColors);

/// Sade, dark variant.
final ThemeTokens sadeDark = _sade(Brightness.dark, _sadeDarkColors);
