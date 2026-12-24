import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/format/duration_format.dart';
import 'package:task_flow/core/format/minutes.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// What was chosen in a sheet whose result may also be "clear it".
class SheetChoice<T> {
  const new(this.value);

  final T? value;
}

/// A tappable line of a sheet.
class SheetRow extends StatelessWidget {
  const new({
    required this.label,
    required this.onTap,
    this.destructive = false,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final bool destructive;
  final AppIconData? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tappable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        constraints: BoxConstraints(minHeight: tokens.space.minTouch),
        padding: EdgeInsets.symmetric(
          horizontal: tokens.space.pageGutter,
          vertical: tokens.space.xs,
        ),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            if (icon != null) ...[
              AppIcon(
                icon!,
                size: 18,
                color: destructive
                    ? tokens.colors.danger
                    : tokens.colors.textSecondary,
              ),
              SizedBox(width: tokens.space.sm),
            ],
            Expanded(
              child: Text(
                label,
                style: tokens.typography.body.copyWith(
                  color: destructive ? tokens.colors.danger : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One line of [showRowMenu].
typedef RowMenuItem = ({String label, VoidCallback onTap, bool destructive});

/// The long-press menu of a row: closes, then does what was chosen.
Future<void> showRowMenu(
  BuildContext context, {
  required String title,
  required List<RowMenuItem> items,
}) => showAppBottomSheet<void>(
  context,
  title: title,
  builder: (sheet) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final item in items)
        SheetRow(
          label: item.label,
          destructive: item.destructive,
          onTap: () {
            Navigator.of(sheet).pop();
            item.onTap();
          },
        ),
      SizedBox(height: sheet.tokens.space.md),
    ],
  ),
);

/// Durations offered as quick choices (DESIGN §5, "Süre çipleri").
const durationChips = [5, 10, 15, 25, 45, 60, 90];

/// Asks for a duration in minutes. The result is a [SheetChoice]: a value,
/// or `null` inside it for "remove the duration"; a dismissed sheet gives
/// no result at all.
Future<SheetChoice<int>?> showDurationSheet(
  BuildContext context, {
  int? current,
  bool allowClear = true,
}) {
  final l10n = AppLocalizations.of(context);
  return showAppBottomSheet<SheetChoice<int>>(
    context,
    title: l10n.durationSheetTitle,
    builder: (context) {
      final tokens = context.tokens;
      return Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.space.pageGutter,
          0,
          tokens.space.pageGutter,
          tokens.space.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: tokens.space.xs,
              runSpacing: tokens.space.xs,
              children: [
                for (final minutes in durationChips)
                  AppChip(
                    formatMinutes(Minutes(minutes)),
                    accent: minutes == current,
                    onTap: () =>
                        Navigator.of(context).pop(SheetChoice(minutes)),
                  ),
              ],
            ),
            if (allowClear && current != null) ...[
              SizedBox(height: tokens.space.md),
              AppButton(
                label: l10n.durationClear,
                kind: ButtonKind.soft,
                small: true,
                onPressed: () =>
                    Navigator.of(context).pop(const SheetChoice<int>(null)),
              ),
            ],
          ],
        ),
      );
    },
  );
}

/// Asks when a task should be done instead ("Ertele"): tomorrow, the
/// weekend, next week or a day of the calendar. `null` when dismissed.
Future<LogicalDate?> showPostponeSheet(
  BuildContext context, {
  required LogicalDate today,
}) {
  final l10n = AppLocalizations.of(context);
  return showAppBottomSheet<LogicalDate>(
    context,
    title: l10n.postponeTitle,
    builder: (context) {
      void pick(LogicalDate date) => Navigator.of(context).pop(date);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetRow(
            label: l10n.postponeTomorrow,
            onTap: () => pick(today.addDays(1)),
          ),
          SheetRow(
            label: l10n.postponeWeekend,
            onTap: () => pick(nextWeekend(today)),
          ),
          SheetRow(
            label: l10n.postponeNextWeek,
            onTap: () => pick(nextMonday(today)),
          ),
          SheetRow(
            label: l10n.postponePick,
            onTap: () async {
              final result = await showAppDatePicker(
                context,
                today: today,
                initial: today.addDays(1),
                allowClear: false,
              );
              if (result?.date != null && context.mounted) {
                pick(result!.date!);
              }
            },
          ),
          SizedBox(height: context.tokens.space.md),
        ],
      );
    },
  );
}

/// The coming Saturday: today when today is one.
LogicalDate nextWeekend(LogicalDate today) =>
    today.addDays((DateTime.saturday - today.weekday) % 7);

/// The coming Monday, never today.
LogicalDate nextMonday(LogicalDate today) => today.addDays(8 - today.weekday);
