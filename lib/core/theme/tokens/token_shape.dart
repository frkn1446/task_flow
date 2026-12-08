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
    this.minTouch = 48,
    this.cardPadding = 12,
  });

  /// The "sıkı" density: less air around rows, sections and cards. Touch
  /// targets keep their size.
  const new compact() : this(rowPaddingV: 5, sectionGap: 8, cardPadding: 8);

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

  /// Inner padding of a card.
  final double cardPadding;
}

/// Corner radii.
class TokenRadii {
  const new({
    required this.card,
    required this.sheet,
    required this.control,
    required this.fab,
    required this.button,
    this.chip = 999,
    this.pill = 999,
  });

  final double card;
  final double sheet;

  /// Inputs and small controls.
  final double control;

  final double fab;

  /// Buttons (999 = fully round).
  final double button;

  /// Chips and tags (999 = fully round).
  final double chip;

  /// Fully round things (check circles, dots).
  final double pill;

  /// Nearly square corners ("keskin").
  TokenRadii get sharp => const TokenRadii(
    card: 4,
    sheet: 8,
    control: 4,
    fab: 8,
    button: 4,
    chip: 4,
  );

  /// Very round corners ("yuvarlak").
  TokenRadii get round =>
      const TokenRadii(card: 22, sheet: 28, control: 16, fab: 28, button: 999);

  /// Rounding of tall blocks (timeline, calendar days): the chip's, but
  /// never a full pill, whose curve would cut what is written inside.
  double get block => chip > 12 ? 12 : chip;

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

/// Shape of check marks.
enum CheckShape { circle, square }

/// How a task row is laid out.
enum RowLayout {
  /// Divider line under each row (Sade).
  hairline,

  /// Divider line above each row, dense (Gece).
  hairlineTop,

  /// No divider, indented under the heading (Belge).
  plain,

  /// White rounded card per row (Pastel).
  card,

  /// Timeline entry: time column and a duration capsule (Akış).
  capsule,
}

/// How project headers look.
enum HeaderLayout {
  /// Colour dot, name, meta on the right (Sade, Akış).
  dot,

  /// Chevron, heading, tags; collapses (Belge).
  collapsible,

  /// Small bold name, quiet meta (Gece).
  compact,

  /// Tinted icon square, name, subtitle and progress bar (Pastel).
  card,
}

/// How section labels look.
enum SectionLayout { uppercase, heading, compact, muted }

/// Tab bar shape.
enum TabLayout {
  /// Full-width bar with a hairline on top.
  flat,

  /// Floating rounded card with a shadow (Akış).
  floating,

  /// Rounded top corners and a pill behind the active icon (Pastel).
  roundedTop,
}

/// How the timer card looks.
enum TimerLayout { darkCard, note, bordered, card, tonal }

/// How the day budget is drawn.
enum BudgetLayout { segmentedBar, properties, strip, barLine, ring }

/// How the title block of the Today screen is laid out.
enum TodayHeaderLayout {
  /// Date above a large title, the main button on the right.
  standard,

  /// Title and date on one line (Gece).
  inline,

  /// A greeting, with the main button over the full width (Pastel).
  greeting,
}

/// Per-theme structural choices that components read (DNT-6, DNT: themes
/// differ by structure, not only colour).
class TokenStructure {
  const new({
    required this.checkShape,
    required this.checkSize,
    required this.checkRadius,
    required this.rowLayout,
    required this.headerLayout,
    required this.sectionLayout,
    required this.tabLayout,
    required this.timerLayout,
    required this.budgetLayout,
    required this.buttonHeight,
    required this.buttonSmallHeight,
    required this.tabBarHeight,
    required this.fabSize,
    this.showTaskIds = false,
    this.showPriorityBars = false,
    this.tabLabelBold = false,
    this.rowIndent = 0,
    this.todayHeader = TodayHeaderLayout.standard,
  });

  /// The same structure with another row layout (the list style setting).
  /// Akış's large capsule check shrinks to an ordinary one with it.
  TokenStructure withRowLayout(RowLayout layout) => TokenStructure(
    checkShape: checkShape,
    checkSize: checkSize > 24 ? 22 : checkSize,
    checkRadius: checkSize > 24 ? 11 : checkRadius,
    rowLayout: layout,
    headerLayout: headerLayout,
    sectionLayout: sectionLayout,
    tabLayout: tabLayout,
    timerLayout: timerLayout,
    budgetLayout: budgetLayout,
    buttonHeight: buttonHeight,
    buttonSmallHeight: buttonSmallHeight,
    tabBarHeight: tabBarHeight,
    fabSize: fabSize,
    showTaskIds: showTaskIds,
    showPriorityBars: showPriorityBars,
    tabLabelBold: tabLabelBold,
    rowIndent: rowIndent,
    todayHeader: todayHeader,
  );

  final CheckShape checkShape;
  final double checkSize;

  /// Corner radius of square checks.
  final double checkRadius;

  final RowLayout rowLayout;
  final HeaderLayout headerLayout;
  final SectionLayout sectionLayout;
  final TabLayout tabLayout;
  final TimerLayout timerLayout;
  final BudgetLayout budgetLayout;

  final double buttonHeight;
  final double buttonSmallHeight;
  final double tabBarHeight;
  final double fabSize;

  /// Gece: task ids (`TEZ-12`) in front of titles.
  final bool showTaskIds;

  /// Gece: priority bars on rows.
  final bool showPriorityBars;

  /// Belge/Gece: the active tab is told apart by weight/colour, not accent.
  final bool tabLabelBold;

  /// Extra left padding of rows under a heading (Belge).
  final double rowIndent;

  final TodayHeaderLayout todayHeader;
}
