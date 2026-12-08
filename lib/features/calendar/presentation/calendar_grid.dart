import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/calendar/calendar.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/calendar/domain/day_info.dart';
import 'package:task_flow/features/calendar/presentation/day_info_provider.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The colour of project palette entry [index].
Color paletteColor(BuildContext context, int? index) {
  final palette = context.tokens.projectPalette;
  return palette[(index ?? 0) % palette.length];
}

/// The weekday names row of the month grid.
class WeekdayHeader extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        for (final d in context.weekdayOrder)
          Expanded(
            child: Center(
              child: Text(
                l10n.weekdayShort('$d'),
                style: tokens.typography.caption,
              ),
            ),
          ),
      ],
    );
  }
}

/// The month grid: weeks of [DayCell]s (ROADMAP 2.4.1).
class MonthGrid extends StatelessWidget {
  const new({
    required this.month,
    required this.today,
    required this.selected,
    required this.onSelect,
    required this.onLock,
    super.key,
  });

  final LogicalDate month;
  final LogicalDate today;
  final LogicalDate selected;
  final ValueChanged<LogicalDate> onSelect;
  final ValueChanged<LogicalDate> onLock;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const WeekdayHeader(),
        for (final week in monthGrid(month, context.firstWeekday))
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final day in week)
                  Expanded(
                    child: DayCell(
                      day: day,
                      today: today,
                      selected: day == selected,
                      inMonth: day.month == month.month,
                      onTap: () => onSelect(day),
                      onLongPress: () => onLock(day),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Rounded, never a circle: the load bar sits at the bottom of the cell.
double _cellRadius(ThemeTokens tokens) =>
    tokens.radii.chip.clamp(0, 10).toDouble();

/// One day of the month grid: number, deadline and reminder marks, the lock
/// hatch and the budget fill bar (DESIGN §3.7).
class DayCell extends ConsumerWidget {
  const new({
    required this.day,
    required this.today,
    required this.selected,
    required this.inMonth,
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  final LogicalDate day;
  final LogicalDate today;
  final bool selected;
  final bool inMonth;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final l10n = AppLocalizations.of(context);
    final info = ref.watch(dayInfoProvider(day));
    final isToday = day == today;
    final numberColor = !inMonth ? colors.textGhost : colors.text;
    final badge = isToday
        ? BoxDecoration(color: colors.accent, shape: BoxShape.circle)
        : null;
    return Tappable(
      onTap: onTap,
      onLongPress: onLongPress,
      selected: selected,
      semanticLabel: l10n.calendarDaySemantic(
        '${day.day} ${l10n.monthName('${day.month}')}',
      ),
      child: Container(
        key: ValueKey('cal-cell-${day.toIso()}'),
        margin: const EdgeInsets.all(1),
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          color: selected ? colors.surfaceMuted : null,
          border: Border.all(
            color: selected ? colors.accentStrong : Colors.transparent,
          ),
          borderRadius: BorderRadius.circular(_cellRadius(tokens)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_cellRadius(tokens)),
          child: CustomPaint(
            painter: info.lock == DayLock.none
                ? null
                : HatchPainter(
                    color: colors.textFaint,
                    gap: info.lock == DayLock.full ? 5 : 9,
                  ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.space.xxs,
                vertical: tokens.space.xxs,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: badge,
                    child: Text(
                      '${day.day}',
                      style: tokens.typography.caption.copyWith(
                        color: isToday ? colors.onAccent : numberColor,
                        fontWeight: isToday || selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                  DayMarks(info: info),
                  FillBar(ratio: info.fill),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Deadline dots (project colours), a flag for task deadlines and a ring for
/// reminders.
class DayMarks extends StatelessWidget {
  const new({required this.info, super.key});

  final DayInfo info;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    final children = <Widget>[
      for (final p in info.projectDeadlines.take(3))
        Container(
          key: ValueKey('cal-deadline-${p.id}'),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: paletteColor(context, p.color),
            shape: BoxShape.circle,
          ),
        ),
      if (info.taskDeadlines.isNotEmpty)
        AppIcon(AppIcons.flag, size: 9, color: colors.textSecondary),
      if (info.reminders.isNotEmpty)
        Container(
          key: const ValueKey('cal-reminder-mark'),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.accentStrong, width: 1.5),
          ),
        ),
    ];
    return SizedBox(
      height: 10,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 2,
        children: children,
      ),
    );
  }
}

/// The mini bar of the day's load: planned over available time.
class FillBar extends StatelessWidget {
  const new({required this.ratio, super.key});

  final double ratio;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    final level = fillLevel(ratio);
    final color = switch (level) {
      FillLevel.empty || FillLevel.ok => colors.accent,
      FillLevel.tight => colors.accentStrong,
      FillLevel.over => colors.danger,
    };
    return Container(
      key: ValueKey('cal-fill-${level.name}'),
      height: 3,
      decoration: BoxDecoration(
        color: ratio > 0 ? colors.divider : null,
        borderRadius: BorderRadius.circular(2),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        // A light day still shows a bar, not a speck.
        widthFactor: ratio <= 0 ? 0 : ratio.clamp(0.15, 1).toDouble(),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
          child: const SizedBox(height: 3),
        ),
      ),
    );
  }
}

/// Diagonal lines over a locked day.
class HatchPainter extends CustomPainter {
  const new({required this.color, required this.gap});

  final Color color;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (var x = -size.height; x < size.width; x += gap) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(HatchPainter old) => old.color != color || old.gap != gap;
}
