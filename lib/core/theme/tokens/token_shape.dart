import 'package:material_ui/material_ui.dart';

/// Spacing on the 4/8 px grid (DESIGN §6 rule 2).
class TokenSpacing {
  const new({
    this.xxs = 4,
    this.xs = 8,
    this.sm = 12,
    this.md = 16,
    this.lg = 20,
    this.xl = 24,
    this.xxl = 32,
    this.pageGutter = 20,
    this.sectionGap = 16,
    this.rowPaddingV = 10,
    this.minTouch = 44,
  });

  final double xxs;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;

  /// Horizontal screen margin (TOKENS: 18–22).
  final double pageGutter;

  /// Gap between screen sections (TOKENS: 14–20).
  final double sectionGap;

  /// Vertical padding of list rows (TOKENS: 9–10).
  final double rowPaddingV;

  /// Smallest tappable size (DESIGN §6 rule 6).
  final double minTouch;
}

/// Corner radii.
class TokenRadii {
  const new({
    required this.card,
    required this.sheet,
    required this.control,
    required this.fab,
    this.pill = 999,
  });

  final double card;
  final double sheet;

  /// Inputs and small controls.
  final double control;

  final double fab;

  /// Chips, pill buttons and check circles.
  final double pill;

  BorderRadius get cardRadius => BorderRadius.circular(card);

  BorderRadius get pillRadius => BorderRadius.circular(pill);
}

/// Line widths.
class TokenBorders {
  const new({this.hairline = 1, this.control = 1.5});

  final double hairline;
  final double control;
}

/// Motion (DESIGN §6 rule 7: 150–400 ms, one curve).
class TokenMotion {
  const new({
    this.fast = const Duration(milliseconds: 150),
    this.base = const Duration(milliseconds: 250),
    this.slow = const Duration(milliseconds: 400),
    this.curve = Curves.easeOutCubic,
  });

  final Duration fast;
  final Duration base;
  final Duration slow;
  final Curve curve;
}

/// How list rows are drawn (DESIGN §6 token "liste stili").
enum ListStyle { flat, card, capsule }
