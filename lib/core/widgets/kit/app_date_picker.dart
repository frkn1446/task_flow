import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/app_bottom_sheet.dart';
import 'package:task_flow/core/widgets/icons/app_icon.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/core/widgets/kit/app_button.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// What the date picker returns: [date] is the chosen day, or `null` when
/// the user cleared the date. Dismissing the sheet returns no result at all.
class DatePick {
  const new(this.date);

  final LogicalDate? date;
}

/// Opens the date picker sheet (a month grid in the component kit's look)
/// and returns the user's choice, or `null` when it was dismissed.
Future<DatePick?> showAppDatePicker(
  BuildContext context, {
  required LogicalDate today,
  LogicalDate? initial,
  bool allowClear = true,
}) {
  final l10n = AppLocalizations.of(context);
  return showAppBottomSheet<DatePick>(
    context,
    title: l10n.datePickerTitle,
    builder: (context) =>
        DatePickerSheet(today: today, initial: initial, allowClear: allowClear),
  );
}

/// The content of the date picker sheet: month header with previous / next,
/// weekday row (Monday first), the day grid, and "Bugün" / "Temizle".
class DatePickerSheet extends StatefulWidget {
  const new({
    required this.today,
    this.initial,
    this.allowClear = true,
    super.key,
  });

  final LogicalDate today;
  final LogicalDate? initial;
  final bool allowClear;

  @override
  State<DatePickerSheet> createState() => _DatePickerSheetState();
}

class _DatePickerSheetState extends State<DatePickerSheet> {
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    final shown = widget.initial ?? widget.today;
    _year = shown.year;
    _month = shown.month;
  }

  void _step(int months) => setState(() {
    final index = _year * 12 + (_month - 1) + months;
    _year = index ~/ 12;
    _month = index % 12 + 1;
  });

  void _pick(LogicalDate? date) => Navigator.of(context).pop(DatePick(date));

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final l10n = AppLocalizations.of(context);

    final first = LogicalDate(_year, _month, 1);
    // Empty cells before the 1st, from the week start of the settings.
    final leading = (first.weekday - context.firstWeekday + 7) % 7;
    final cells = <LogicalDate?>[
      for (var i = 0; i < leading; i++) null,
      for (var day = 1; day <= _lengthOfMonth(_year, _month); day++)
        LogicalDate(_year, _month, day),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Tappable(
              onTap: () => _step(-1),
              semanticLabel: l10n.datePickerPrevMonth,
              child: AppIcon(AppIcons.chevronLeft, color: colors.text),
            ),
            Expanded(
              child: Text(
                '${l10n.monthName('$_month')} $_year',
                textAlign: TextAlign.center,
                style: tokens.typography.heading,
              ),
            ),
            Tappable(
              onTap: () => _step(1),
              semanticLabel: l10n.datePickerNextMonth,
              child: AppIcon(AppIcons.chevronRight, color: colors.text),
            ),
          ],
        ),
        SizedBox(height: tokens.space.xs),
        Row(
          children: [
            for (final weekday in context.weekdayOrder)
              Expanded(
                child: Center(
                  child: Text(
                    l10n.weekdayShort('$weekday'),
                    style: tokens.typography.caption,
                  ),
                ),
              ),
          ],
        ),
        for (var start = 0; start < cells.length; start += 7)
          Row(
            children: [
              for (var i = start; i < start + 7; i++)
                Expanded(
                  child: i < cells.length && cells[i] != null
                      ? _DayCell(
                          date: cells[i]!,
                          selected: cells[i] == widget.initial,
                          isToday: cells[i] == widget.today,
                          onTap: () => _pick(cells[i]),
                        )
                      : SizedBox(height: tokens.space.minTouch),
                ),
            ],
          ),
        SizedBox(height: tokens.space.sm),
        Row(
          children: [
            AppButton(
              label: l10n.datePickerToday,
              kind: ButtonKind.soft,
              small: true,
              onPressed: () => _pick(widget.today),
            ),
            const Spacer(),
            if (widget.allowClear)
              AppButton(
                label: l10n.datePickerClear,
                kind: ButtonKind.soft,
                small: true,
                onPressed: () => _pick(null),
              ),
          ],
        ),
      ],
    );
  }
}

int _lengthOfMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;

class _DayCell extends StatelessWidget {
  const new({
    required this.date,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });

  final LogicalDate date;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    return Tappable(
      onTap: onTap,
      semanticLabel: '${date.day}',
      selected: selected,
      minSize: tokens.space.minTouch,
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.accentStrong : null,
          shape: BoxShape.circle,
          border: isToday && !selected
              ? Border.all(
                  color: colors.accentText,
                  width: tokens.borders.control,
                )
              : null,
        ),
        child: Text(
          '${date.day}',
          style: tokens.typography.body.copyWith(
            color: selected ? colors.onAccentStrong : colors.text,
            fontWeight: isToday || selected ? FontWeight.w700 : null,
          ),
        ),
      ),
    );
  }
}
