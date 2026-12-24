import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/calendar/calendar.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/calendar/domain/day_info.dart';
import 'package:task_flow/features/calendar/presentation/calendar_grid.dart';
import 'package:task_flow/features/calendar/presentation/day_info_provider.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The week view (ROADMAP 2.4.2): one row per day with its deadlines,
/// planned tasks and reminders in short, and the same marks as the month.
class WeekView extends StatelessWidget {
  const new({
    required this.selected,
    required this.today,
    required this.onSelect,
    required this.onLock,
    super.key,
  });

  final LogicalDate selected;
  final LogicalDate today;
  final ValueChanged<LogicalDate> onSelect;
  final ValueChanged<LogicalDate> onLock;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final day in weekDays(selected, context.firstWeekday))
          WeekRow(
            day: day,
            today: today,
            selected: day == selected,
            onTap: () => onSelect(day),
            onLongPress: () => onLock(day),
          ),
      ],
    );
  }
}

/// One day of the week view.
class WeekRow extends ConsumerWidget {
  const new({
    required this.day,
    required this.today,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  final LogicalDate day;
  final LogicalDate today;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final l10n = AppLocalizations.of(context);
    final info = ref.watch(dayInfoProvider(day));
    final items = <String>[
      for (final p in info.projectDeadlines) p.name,
      for (final t in info.taskDeadlines) t.title,
      for (final t in info.planned) t.title,
      for (final r in info.reminders) r.title,
    ];
    return Tappable(
      onTap: onTap,
      onLongPress: onLongPress,
      selected: selected,
      child: Container(
        key: ValueKey('cal-week-${day.toIso()}'),
        margin: EdgeInsets.symmetric(vertical: tokens.space.xxs),
        padding: EdgeInsets.all(tokens.space.xs),
        decoration: BoxDecoration(
          color: selected ? colors.surfaceMuted : null,
          border: Border.all(
            color: selected ? colors.accentStrong : colors.divider,
          ),
          borderRadius: BorderRadius.circular(tokens.radii.block),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(tokens.radii.block),
          child: CustomPaint(
            painter: info.lock == DayLock.none
                ? null
                : HatchPainter(
                    color: colors.textFaint,
                    gap: info.lock == DayLock.full ? 5 : 9,
                  ),
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  child: Column(
                    children: [
                      Text(
                        l10n.weekdayShort('${day.weekday}'),
                        style: tokens.typography.caption,
                      ),
                      Container(
                        padding: EdgeInsets.all(tokens.space.xxs),
                        decoration: day == today
                            ? BoxDecoration(
                                color: colors.accent,
                                shape: BoxShape.circle,
                              )
                            : null,
                        child: Text(
                          '${day.day}',
                          style: tokens.typography.bodyStrong.copyWith(
                            color: day == today ? colors.onAccent : colors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        items.isEmpty ? '' : items.take(3).join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.meta,
                      ),
                      SizedBox(height: tokens.space.xxs),
                      DayMarks(info: info),
                      if (info.budget.remainingWork > 0)
                        Text(
                          formatMinutes(Minutes(info.budget.remainingWork)),
                          style: tokens.typography.caption,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
