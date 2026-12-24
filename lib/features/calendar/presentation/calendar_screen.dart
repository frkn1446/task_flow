import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/calendar/calendar.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/platform/device_class.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/calendar/presentation/calendar_grid.dart';
import 'package:task_flow/features/calendar/presentation/calendar_sheets.dart';
import 'package:task_flow/features/calendar/presentation/day_panel.dart';
import 'package:task_flow/features/calendar/presentation/week_view.dart';
import 'package:task_flow/features/weekly_review/presentation/weekly_screen.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the calendar.
const calendarLocation = '/calendar';

/// The calendar (DESIGN §3.7, ROADMAP 2.4): month and week views with the
/// selected day beside (tablet) or under (phone) them.
class CalendarScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  LogicalDate? _selected;
  LogicalDate? _month;
  bool _week = false;

  void _select(LogicalDate day) => setState(() {
    _selected = day;
    _month = LogicalDate(day.year, day.month, 1);
  });

  void _step(int dir, LogicalDate selected, LogicalDate month) => setState(() {
    if (_week) {
      final day = selected.addDays(7 * dir);
      _selected = day;
      _month = LogicalDate(day.year, day.month, 1);
    } else {
      _month = shiftMonth(month, dir);
    }
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final selected = _selected ?? today;
    final month = _month ?? LogicalDate(selected.year, selected.month, 1);
    final wide = MediaQuery.sizeOf(context).width >= tabletShortestSideDp;

    final days = weekDays(selected, context.firstWeekday);
    final title = _week
        ? l10n.calendarWeekTitle(
            '${days.first.day} ${l10n.monthName('${days.first.month}')}',
            '${days.last.day} ${l10n.monthName('${days.last.month}')}',
          )
        : l10n.calendarMonthTitle(
            l10n.monthName('${month.month}'),
            '${month.year}',
          );
    final header = _Header(
      title: title,
      week: _week,
      onPrev: () => _step(-1, selected, month),
      onNext: () => _step(1, selected, month),
      onToday: () => _select(today),
      onMode: (week) => setState(() {
        _week = week;
        if (!week) _month = LogicalDate(selected.year, selected.month, 1);
      }),
    );
    void lock(LogicalDate day) {
      _select(day);
      unawaited(showLockDaySheet(context, ref, day));
    }

    final body = _week
        ? WeekView(
            selected: selected,
            today: today,
            onSelect: _select,
            onLock: lock,
          )
        : MonthGrid(
            month: month,
            today: today,
            selected: selected,
            onSelect: _select,
            onLock: lock,
          );
    final gutter = tokens.space.pageGutter;
    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(gutter, 0, gutter, gutter),
                      children: [header, body],
                    ),
                  ),
                  Container(width: 1, color: tokens.colors.divider),
                  Expanded(
                    flex: 2,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(gutter, gutter, gutter, 96),
                      children: [DayPanel(day: selected)],
                    ),
                  ),
                ],
              )
            : ListView(
                padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 96),
                children: [
                  header,
                  body,
                  SizedBox(height: tokens.space.md),
                  AppCard(child: DayPanel(day: selected)),
                ],
              ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new({
    required this.title,
    required this.week,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
    required this.onMode,
  });

  final String title;
  final bool week;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final ValueChanged<bool> onMode;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title,
            titleKey: const ValueKey('cal-title'),
            onBack: context.closeScreen,
            gutter: 0,
            actions: [
              AppIconButton(
                icon: AppIcons.chevronLeft,
                onPressed: onPrev,
                semanticLabel: l10n.calendarPrev,
                size: 36,
                style: IconButtonStyle.soft,
              ),
              AppIconButton(
                icon: AppIcons.chevronRight,
                onPressed: onNext,
                semanticLabel: l10n.calendarNext,
                size: 36,
                style: IconButtonStyle.soft,
              ),
            ],
          ),
          SizedBox(height: tokens.space.xs),
          Wrap(
            spacing: tokens.space.xs,
            runSpacing: tokens.space.xs,
            children: [
              AppChip(
                l10n.calendarModeMonth,
                accent: !week,
                onTap: () => onMode(false),
              ),
              AppChip(
                l10n.calendarModeWeek,
                accent: week,
                onTap: () => onMode(true),
              ),
              AppChip(l10n.datePickerToday, onTap: onToday),
              AppChip(
                l10n.weeklyEntry,
                onTap: () => unawaited(context.push(weeklyLocation)),
              ),
            ],
          ),
          SizedBox(height: tokens.space.xs),
        ],
      ),
    );
  }
}
