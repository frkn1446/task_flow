import 'package:task_flow/core/theme/tokens/theme_tokens.dart';

/// Bottom padding for a scrolling list under the floating "+": the button
/// height, its margin above the tab bar and a gap, so the last row can be
/// scrolled fully clear of it.
double fabClearance(ThemeTokens tokens) =>
    tokens.structure.fabSize + tokens.space.md * 2 + tokens.space.xl;
