import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/search/presentation/search_screen.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/features/today/presentation/timeline_screen.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// "Çarşamba, 2 Aralık".
String todayDateText(AppLocalizations l10n, LogicalDate date) => l10n
    .todayHeaderDate(l10n.weekdayLong('${date.weekday}'), l10n.shortDate(date));

/// The part of the day a greeting is for, from the wall-clock [hour].
String greetingPart(int hour) => switch (hour) {
  >= 5 && < 12 => 'morning',
  >= 12 && < 18 => 'day',
  >= 18 && < 23 => 'evening',
  _ => 'night',
};

/// The title block of the Today screen (ROADMAP 1.7.7, DESIGN §3.1): the
/// logical date, the screen title, the menu (timeline, search) and "Şimdi ne
/// yapsam?". Its shape
/// follows the theme's reference; the planned time lives in the day budget
/// right under it.
class TodayHeader extends ConsumerWidget {
  const new({required this.date, super.key});

  final LogicalDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final type = tokens.typography;
    final l10n = AppLocalizations.of(context);
    final layout = tokens.structure.todayHeader;
    final dateText = Text(todayDateText(l10n, date), style: type.meta);

    final menu = AppIconButton(
      key: const ValueKey('today-menu'),
      icon: AppIcons.more,
      onPressed: () => unawaited(
        showRowMenu(
          context,
          title: l10n.tabToday,
          items: [
            (
              label: l10n.todayViewTimeline,
              onTap: () => unawaited(context.push(timelineLocation)),
              destructive: false,
            ),
            (
              label: l10n.searchTitle,
              onTap: () => unawaited(context.push(searchLocation)),
              destructive: false,
            ),
          ],
        ),
      ),
      semanticLabel: l10n.todayMenu,
      size: 36,
      style: IconButtonStyle.soft,
    );
    AppButton whatNow({required bool expand}) => AppButton(
      label: l10n.todayWhatNow,
      small: layout == TodayHeaderLayout.inline,
      expand: expand,
      icon: AppIcons.sparkle,
      onPressed: () => unawaited(context.push('/suggest')),
    );

    final Widget title = switch (layout) {
      TodayHeaderLayout.inline => Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: tokens.space.xs,
        children: [
          Text(l10n.tabToday, style: type.display),
          Padding(padding: const EdgeInsets.only(bottom: 3), child: dateText),
        ],
      ),
      TodayHeaderLayout.standard || TodayHeaderLayout.greeting => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          dateText,
          Text(
            layout == TodayHeaderLayout.greeting
                ? l10n.todayGreeting(
                    greetingPart(ref.watch(clockProvider).now().hour),
                  )
                : l10n.tabToday,
            style: type.display,
          ),
        ],
      ),
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        tokens.space.md,
        tokens.space.pageGutter,
        tokens.space.md,
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          // The button gets its own line when the title would be squeezed:
          // big text, a narrow screen or the greeting layout.
          final below =
              layout == TodayHeaderLayout.greeting ||
              MediaQuery.textScalerOf(context).scale(10) > 11.5 ||
              box.maxWidth < 330;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: title),
                  SizedBox(width: tokens.space.xs),
                  menu,
                  if (!below) ...[
                    SizedBox(width: tokens.space.xxs),
                    whatNow(expand: false),
                  ],
                ],
              ),
              if (below) ...[
                SizedBox(height: tokens.space.xs),
                whatNow(expand: true),
              ],
            ],
          );
        },
      ),
    );
  }
}
